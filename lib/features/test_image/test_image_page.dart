import 'dart:io';
import 'package:flutter/material.dart';

import 'package:bloodgroup/app_router.dart';
import 'package:bloodgroup/core/image_service.dart';
import 'package:bloodgroup/core/widgets/hema_scaffold.dart';

import 'camera_capture_page.dart';

class TestImagePage extends StatefulWidget {
  const TestImagePage({super.key});

  @override
  State<TestImagePage> createState() => _TestImagePageState();
}

class _TestImagePageState extends State<TestImagePage> {
  File? preview;

  Future<void> _goAnalyzeFromGallery() async {
    final file = await ImageService.instance.pickFromGallery();
    if (!mounted) return;

    if (file != null) {
      setState(() => preview = file);
      Navigator.pushNamed(
        context,
        AppRoutes.analyzing,
        arguments: file,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No image selected.')),
      );
    }
  }

  Future<void> _goAnalyzeFromCamera() async {
    // we now open the real CameraCapturePage and wait for the File it returns
    final file = await Navigator.push<File?>(
      context,
      MaterialPageRoute(
        builder: (_) => const CameraCapturePage(),
      ),
    );

    if (!mounted) return;

    if (file != null) {
      setState(() => preview = file);
      Navigator.pushNamed(
        context,
        AppRoutes.analyzing,
        arguments: file,
      );
    } else {
      // user cancelled camera, do nothing (optional: show a SnackBar)
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Camera cancelled.')),
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return HemaScaffold(
      title: 'Select Test Image',
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: preview == null
                    ? const Icon(
                  Icons.bloodtype_outlined,
                  size: 96,
                  color: Colors.grey,
                )
                    : Image.file(
                  preview!,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Upload from Gallery'),
              onPressed: _goAnalyzeFromGallery,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Take a Picture'),
              onPressed: _goAnalyzeFromCamera,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
