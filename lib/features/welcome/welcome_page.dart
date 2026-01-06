import 'dart:ui';
import 'package:flutter/material.dart';

import '../citizens/citizen_token_link_page.dart';
import '../alerts/send_alert_page.dart';

import '../../app_router.dart';
import '../../core/session.dart';
import '../citizens/add_citizen_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _goTo(BuildContext context, String route) {
    Navigator.pushNamed(context, route);
  }

  void _goToAddCitizen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddCitizenPage()),
    );
  }

  void _goToSendAlert(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SendAlertPage()),
    );
  }

  void _goToCitizenAlerts(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CitizenTokenLinkPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isAdmin = Session.role == 'admin';

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.95),
                  Colors.red.shade900.withOpacity(0.95),
                  Colors.black.withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // top row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'HemaType',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _goTo(context, AppRoutes.settings),
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white),
                        tooltip: 'System settings',
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'AI-assisted blood group\nmanagement system',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Capture agglutination images, analyze blood groups, and\n'
                          'coordinate donors through hospital & government workflows.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ✅ Scroll area
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          _GlassCard(
                            title: 'Start a new test',
                            subtitle:
                            'Capture or upload an agglutination card / tube sample.',
                            icon: Icons.camera_alt_outlined,
                            onTap: () => _goTo(context, AppRoutes.testImage),
                          ),
                          const SizedBox(height: 16),

                          if (isAdmin) ...[
                            _GlassCard(
                              title: 'Add citizen',
                              subtitle:
                              'Register citizens by city and blood group (admin only).',
                              icon: Icons.group_add_outlined,
                              onTap: () => _goToAddCitizen(context),
                            ),
                            const SizedBox(height: 16),

                            _GlassCard(
                              title: 'Send blood alert',
                              subtitle:
                              'Notify matching citizens by blood group and city.',
                              icon: Icons.notifications_active_outlined,
                              onTap: () => _goToSendAlert(context),
                            ),
                            const SizedBox(height: 16),
                          ],

                          _GlassCard(
                            title: 'View citizens',
                            subtitle:
                            'Show saved citizens from Firebase (Lebanon).',
                            icon: Icons.people_outline,
                            onTap: () => _goTo(context, AppRoutes.citizensList),
                          ),
                          const SizedBox(height: 16),

                          _GlassCard(
                            title: 'View donation centers',
                            subtitle: 'Locate hospitals and blood banks for donors.',
                            icon: Icons.location_on_outlined,
                            onTap: () => _goTo(context, AppRoutes.donationMap),
                          ),
                          const SizedBox(height: 16),

                          _GlassCard(
                            title: 'Learn more',
                            subtitle:
                            'Educational info about blood groups & transfusion safety.',
                            icon: Icons.menu_book_outlined,
                            onTap: () => _goTo(context, AppRoutes.learnMore),
                          ),

                          const SizedBox(height: 16),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _goToCitizenAlerts(context),
                              child: const Text('Enable Blood Alerts (Citizen)'),
                            ),
                          ),
                        ],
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
}

class _GlassCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _GlassCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.white.withOpacity(0.15),
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 18, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
