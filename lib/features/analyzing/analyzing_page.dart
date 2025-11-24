// lib/features/analyzing/analyzing_page.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../app_router.dart';
import '../../core/widgets/hema_app_bar.dart';

class AnalyzingPage extends StatefulWidget {
  const AnalyzingPage({super.key});

  @override
  State<AnalyzingPage> createState() => _AnalyzingPageState();
}

class _AnalyzingPageState extends State<AnalyzingPage> {
  @override
  void initState() {
    super.initState();
    _runFakeAnalysis();
  }

  Future<void> _runFakeAnalysis() async {
    // ⏱ simulate model inference time
    await Future.delayed(const Duration(seconds: 6));

    if (!mounted) return;

    // For now: dummy result. Later we will plug the real ML output here.
    const bloodType = 'A+';      // temporary
    const confidence = 0.93;     // temporary

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.result,
      arguments: {
        'bloodType': bloodType,
        'confidence': confidence,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      appBar: buildHemaAppBar(
        context,
        title: 'Analyzing',
      ),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ your Lottie animation instead of the circular loader
              SizedBox(
                height: 160,
                width: 160,
                child: Lottie.asset(
                  'assets/lottie/loading.json', // or 'assets/images/loading.json' if that's the one you designed
                  repeat: true,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Analyzing your sample...',
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Please keep the app open while we\ninterpret the agglutination pattern.',
                style: t.bodyMedium?.copyWith(color: subtleTextColor),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
