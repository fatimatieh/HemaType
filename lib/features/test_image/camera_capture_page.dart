// import 'dart:io';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:permission_handler/permission_handler.dart';
//
// // REMOVE THIS — no longer needed:
// // import '../../core/widgets/hema_app_bar.dart';
//
// import 'package:bloodgroup/core/widgets/hema_scaffold.dart';
//
// class CameraCapturePage extends StatefulWidget {
//   const CameraCapturePage({super.key});
//
//   @override
//   State<CameraCapturePage> createState() => _CameraCapturePageState();
// }
//
// class _CameraCapturePageState extends State<CameraCapturePage>
//     with WidgetsBindingObserver {
//   CameraController? _controller;
//   Future<void>? _initFuture;
//
//   List<CameraDescription> _cameras = const [];
//   int _camIndex = 0;
//
//   bool _busy = false;
//   bool _flashOn = false;
//   bool _hasFlash = true;
//
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initFuture = _init();
//   }
//
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _controller?.dispose();
//     super.dispose();
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final controller = _controller;
//     if (controller == null) return;
//
//     if (state == AppLifecycleState.inactive ||
//         state == AppLifecycleState.paused) {
//       controller.dispose();
//     } else if (state == AppLifecycleState.resumed) {
//       _controller = null;
//       _initFuture = _init(index: _camIndex);
//       setState(() {});
//     }
//   }
//
//   Future<void> _ensureCameraPermission() async {
//     final status = await Permission.camera.request();
//     if (!status.isGranted) {
//       throw 'Camera permission denied';
//     }
//   }
//
//   Future<void> _init({int index = 0}) async {
//     try {
//       _error = null;
//       await _ensureCameraPermission();
//
//       _cameras = await availableCameras();
//       if (_cameras.isEmpty) {
//         setState(() => _error = 'No cameras available on this device.');
//         return;
//       }
//
//       _camIndex = index.clamp(0, _cameras.length - 1);
//
//       final controller = CameraController(
//         _cameras[_camIndex],
//         ResolutionPreset.medium,
//         enableAudio: false,
//         imageFormatGroup: ImageFormatGroup.jpeg,
//       );
//
//       _controller = controller;
//       await controller.initialize();
//
//       try {
//         await controller.setFlashMode(FlashMode.off);
//       } catch (_) {}
//
//       if (mounted) setState(() {});
//     } catch (e) {
//       if (mounted) setState(() => _error = e.toString());
//     }
//   }
//
//   Future<void> _toggleCamera() async {
//     if (_cameras.length < 2) return;
//     _controller?.dispose();
//     _controller = null;
//     _initFuture = _init(index: _camIndex == 0 ? 1 : 0);
//     setState(() {});
//   }
//
//   Future<void> _toggleFlash() async {
//     final c = _controller;
//     if (c == null) return;
//
//     try {
//       _flashOn = !_flashOn;
//       await c.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
//       setState(() {});
//     } catch (_) {
//       _flashOn = false;
//       setState(() {});
//     }
//   }
//
//   Future<void> _takePicture() async {
//     final c = _controller;
//     if (c == null || !c.value.isInitialized || _busy) return;
//
//     setState(() => _busy = true);
//     try {
//       final shot = await c.takePicture();
//       final dir = await getTemporaryDirectory();
//       final file =
//       File('${dir.path}/hematype_${DateTime.now().millisecondsSinceEpoch}.jpg');
//       await File(shot.path).copy(file.path);
//
//       if (!mounted) return;
//       Navigator.of(context).pop<File>(file);
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Capture failed: $e')));
//     } finally {
//       if (mounted) setState(() => _busy = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final canSwitch = _cameras.length > 1;
//
//     return HemaScaffold(
//       title: 'Capture',
//       actions: [
//         IconButton(
//           onPressed: canSwitch ? _toggleCamera : null,
//           icon: const Icon(Icons.cameraswitch),
//           tooltip: 'Switch camera',
//         ),
//         IconButton(
//           onPressed: _toggleFlash,
//           icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
//           tooltip: 'Flash',
//         ),
//       ],
//       body: FutureBuilder(
//         future: _initFuture,
//         builder: (context, snap) {
//           if (_error != null) {
//             return Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: Text(
//                   _error!,
//                   style: const TextStyle(color: Colors.white),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             );
//           }
//
//           if (snap.connectionState != ConnectionState.done ||
//               _controller == null ||
//               !_controller!.value.isInitialized) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           return Stack(
//             children: [
//               Center(child: CameraPreview(_controller!)),
//               Positioned(
//                 bottom: 24,
//                 left: 0,
//                 right: 0,
//                 child: Center(
//                   child: FloatingActionButton.large(
//                     onPressed: _busy ? null : _takePicture,
//                     child: const Icon(Icons.camera_alt),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

// REMOVE THIS — no longer needed:
// import '../../core/widgets/hema_app_bar.dart';

import 'package:bloodgroup/core/widgets/hema_scaffold.dart';

class CameraCapturePage extends StatefulWidget {
  const CameraCapturePage({super.key});

  @override
  State<CameraCapturePage> createState() => _CameraCapturePageState();
}

class _CameraCapturePageState extends State<CameraCapturePage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  Future<void>? _initFuture;

  List<CameraDescription> _cameras = const [];
  int _camIndex = 0;

  bool _busy = false;
  bool _flashOn = false;
  bool _hasFlash = true;

  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initFuture = _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _controller = null;
      _initFuture = _init(index: _camIndex);
      setState(() {});
    }
  }

  Future<void> _ensureCameraPermission() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      throw 'Camera permission denied';
    }
  }

  Future<void> _init({int index = 0}) async {
    try {
      _error = null;
      await _ensureCameraPermission();

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() => _error = 'No cameras available on this device.');
        return;
      }

      _camIndex = index.clamp(0, _cameras.length - 1);

      final controller = CameraController(
        _cameras[_camIndex],
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      _controller = controller;
      await controller.initialize();

      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {}

      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _toggleCamera() async {
    if (_cameras.length < 2) return;
    _controller?.dispose();
    _controller = null;
    _initFuture = _init(index: _camIndex == 0 ? 1 : 0);
    setState(() {});
  }

  Future<void> _toggleFlash() async {
    final c = _controller;
    if (c == null) return;

    try {
      _flashOn = !_flashOn;
      await c.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      setState(() {});
    } catch (_) {
      _flashOn = false;
      setState(() {});
    }
  }

  Future<void> _takePicture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || _busy) return;

    setState(() => _busy = true);
    try {
      final shot = await c.takePicture();
      final dir = await getTemporaryDirectory();
      final file =
      File('${dir.path}/hematype_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(shot.path).copy(file.path);

      if (!mounted) return;
      Navigator.of(context).pop<File>(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Capture failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSwitch = _cameras.length > 1;

    return HemaScaffold(
      title: 'Capture',
      actions: [
        IconButton(
          onPressed: canSwitch ? _toggleCamera : null,
          icon: const Icon(Icons.cameraswitch),
          tooltip: 'Switch camera',
        ),
        IconButton(
          onPressed: _toggleFlash,
          icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off),
          tooltip: 'Flash',
        ),
      ],
      body: FutureBuilder(
        future: _initFuture,
        builder: (context, snap) {
          if (_error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snap.connectionState != ConnectionState.done ||
              _controller == null ||
              !_controller!.value.isInitialized) {
            return const Center(child: CircularProgressIndicator());
          }

          return Stack(
            children: [
              Center(child: CameraPreview(_controller!)),
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: FloatingActionButton.large(
                    onPressed: _busy ? null : _takePicture,
                    child: const Icon(Icons.camera_alt),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

