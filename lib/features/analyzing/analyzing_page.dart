import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../app_router.dart';
import '../../core/widgets/hema_app_bar.dart';
import '../../core/services/ml_api.dart';

class AnalyzingPage extends StatefulWidget {
  const AnalyzingPage({super.key});

  @override
  State<AnalyzingPage> createState() => _AnalyzingPageState();
}

class _AnalyzingPageState extends State<AnalyzingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotsController;
  bool _started = false;

  @override
  void initState() {
    super.initState();

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ ensure we run only once (because didChangeDependencies can run multiple times)
    if (_started) return;
    _started = true;

    _runRealAnalysis();
  }

  Future<void> _runRealAnalysis() async {
    final args = (ModalRoute.of(context)?.settings.arguments as Map?) ?? {};

    // you pass: arguments: {'imagePath': path}  OR  {'imagePath': ..., ...}
    final String? imagePath = (args['imagePath'] as String?) ??
        (args['imagePath']?['imagePath'] as String?);

    if (imagePath == null || imagePath.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No image received for analysis.')),
      );
      Navigator.pop(context);
      return;
    }

    try {
      // ✅ call your backend
      final res = await MlApi.predict(imagePath: imagePath, conf: 0.25);

      if (!mounted) return;

      final String bloodType = (res["bloodType"] as String?) ?? "Unknown";
      final double confidence = (res["confidence"] as double?) ?? 0.0;
      final List<String> wells =
          (res["agglutinatedWells"] as List<String>?) ?? <String>[];

      Navigator.pushReplacementNamed(
        context,
        AppRoutes.result,
        arguments: {
          'imagePath': imagePath,
          'bloodType': bloodType,
          'confidence': confidence,
          'agglutinatedWells': wells,
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Prediction failed: $e')),
      );

      // go back to let user try again
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final subtleTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: buildHemaAppBar(
        context,
        title: 'Analyzing',
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.95),
                  Colors.red.shade900.withOpacity(0.95),
                  Colors.black.withOpacity(0.96),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 160,
                            width: 160,
                            child: Lottie.asset(
                              'assets/lottie/loading.json',
                              repeat: true,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Analyzing your sample',
                            style: t.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          AnimatedBuilder(
                            animation: _dotsController,
                            builder: (context, child) {
                              final value = _dotsController.value;
                              final dotCount = (value * 3).floor() + 1;
                              final dots = '.' * dotCount;
                              return Text(
                                'Running AI model$dots',
                                style: t.bodyMedium?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                textAlign: TextAlign.center,
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Please keep the app open while we\n'
                                'interpret the agglutination pattern and\n'
                                'estimate the blood group and confidence.',
                            style: t.bodyMedium?.copyWith(
                              color: subtleTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
