import 'dart:io';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:prak_camera_api/main.dart';

class CameraScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? controller;
  int selectedCamera = 0;
  XFile? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera({int cameraIndex = 0}) {
    controller = CameraController(cameras[cameraIndex], ResolutionPreset.max);

    controller?.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
    });
  }

  void _switchCamera() {
    if (cameras.length < 2) return;
    selectedCamera = (selectedCamera + 1) % cameras.length;
    controller?.dispose();
    _initCamera(cameraIndex: selectedCamera);
  }

  void _showPreviewModal() {
    if (_capturedImage == null) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.all(17),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(20),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.file(File(_capturedImage!.path), fit: BoxFit.contain),

              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text("Close"),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    XFile? img = await controller?.takePicture();

    if (!mounted) return;
    return setState(() {
      _capturedImage = img;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(controller!),
          Positioned(
            top: 24,
            right: 20,
            child: GestureDetector(
              onTap: () => _showPreviewModal(),
              child: Container(
                width: 64,
                height: 64,
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(6),
                  child: Image.file(
                    File(_capturedImage?.path ?? " "),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    _switchCamera();
                  },
                  icon: Icon(
                    Icons.flip_camera_android,
                    color: Colors.white,
                    size: 20,
                  ),
                ),

                IconButton(
                  onPressed: () {
                    _takePicture();
                  },
                  icon: Icon(Icons.camera, color: Colors.white, size: 60),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
