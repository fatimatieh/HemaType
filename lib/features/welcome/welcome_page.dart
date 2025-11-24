import 'package:flutter/material.dart';
import 'package:bloodgroup/app_router.dart';
import 'package:bloodgroup/core/widgets/hema_scaffold.dart';
import 'package:bloodgroup/core/constants.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return HemaScaffold(
      title: 'HemaType',
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 12),

              /// Logo + subtitle
              Column(
                children: [
                  Image.asset(Assets.hero, height: 220, fit: BoxFit.contain),
                  const SizedBox(height: 24),
                  Text(
                    'HemaType',
                    style: t.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Smart Blood Group Scanner (ABO / Rh)',
                    textAlign: TextAlign.center,
                    style: t.titleMedium?.copyWith(color: Colors.black54),
                  ),
                ],
              ),

              /// Get Started Button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.testImage),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Get Started'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
