// import 'dart:io';
// import 'package:flutter/material.dart';
//
// import 'package:bloodgroup/app_router.dart';
// import 'package:bloodgroup/core/image_service.dart';
// import 'package:bloodgroup/core/widgets/hema_scaffold.dart';
//
// import 'camera_capture_page.dart';
//
// class TestImagePage extends StatefulWidget {
//   const TestImagePage({super.key});
//
//   @override
//   State<TestImagePage> createState() => _TestImagePageState();
// }
//
// class _TestImagePageState extends State<TestImagePage> {
//   File? preview;
//
//   Future<void> _goAnalyzeFromGallery() async {
//     final file = await ImageService.instance.pickFromGallery();
//     if (!mounted) return;
//
//     if (file != null) {
//       setState(() => preview = file);
//       Navigator.pushNamed(
//         context,
//         AppRoutes.analyzing,
//         arguments: file,
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('No image selected.')),
//       );
//     }
//   }
//
//   Future<void> _goAnalyzeFromCamera() async {
//     // we now open the real CameraCapturePage and wait for the File it returns
//     final file = await Navigator.push<File?>(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const CameraCapturePage(),
//       ),
//     );
//
//     if (!mounted) return;
//
//     if (file != null) {
//       setState(() => preview = file);
//       Navigator.pushNamed(
//         context,
//         AppRoutes.analyzing,
//         arguments: file,
//       );
//     } else {
//       // user cancelled camera, do nothing (optional: show a SnackBar)
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   const SnackBar(content: Text('Camera cancelled.')),
//       // );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return HemaScaffold(
//       title: 'Select Test Image',
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const SizedBox(height: 8),
//             Expanded(
//               child: Center(
//                 child: preview == null
//                     ? const Icon(
//                   Icons.bloodtype_outlined,
//                   size: 96,
//                   color: Colors.grey,
//                 )
//                     : Image.file(
//                   preview!,
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton.icon(
//               icon: const Icon(Icons.photo_library_outlined),
//               label: const Text('Upload from Gallery'),
//               onPressed: _goAnalyzeFromGallery,
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//             const SizedBox(height: 12),
//             ElevatedButton.icon(
//               icon: const Icon(Icons.photo_camera_outlined),
//               label: const Text('Take a Picture'),
//               onPressed: _goAnalyzeFromCamera,
//               style: ElevatedButton.styleFrom(
//                 minimumSize: const Size(double.infinity, 50),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// lib/features/test_image/test_image_page.dart
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app_router.dart';

class TestImagePage extends StatefulWidget {
  const TestImagePage({super.key});

  @override
  State<TestImagePage> createState() => _TestImagePageState();
}

class _TestImagePageState extends State<TestImagePage> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isPicking = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking) return; // avoid double taps
    setState(() => _isPicking = true);

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 90,
      );

      if (!mounted) return;

      if (picked == null) {
        // user cancelled
        return;
      }

      setState(() {
        _selectedImage = File(picked.path);
      });
    } catch (e, st) {
      // This is where any camera/gallery exception will go
      debugPrint('❌ Image pick error: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  void _startAnalysis() {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or capture an image first')),
      );
      return;
    }

    Navigator.pushNamed(
      context,
      AppRoutes.analyzing,
      arguments: {'imagePath': _selectedImage!.path},
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture / Upload Sample'),
        backgroundColor: colorScheme.primary,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.95),
                  Colors.black.withOpacity(0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Please capture a clear image of the agglutination card or tube.\n'
                        'Ensure good lighting and focus for more accurate results.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Glass preview card
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                            ),
                          ),
                          child: _selectedImage == null
                              ? _buildEmptyPreview(context)
                              : _buildImagePreview(context),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.8),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _isPicking
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Gallery'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.8),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _isPicking
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Camera'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _startAnalysis,
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text(
                        'Analyze sample',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPreview(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, size: 64, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            'No image selected yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Use the buttons below to capture or pick a sample image.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.file(
        _selectedImage!,
        fit: BoxFit.cover,
        width: double.infinity,
      ),
    );
  }
}
