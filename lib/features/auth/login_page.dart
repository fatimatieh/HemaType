// // lib/features/auth/login_page.dart
// import 'package:flutter/material.dart';
//
// import '../../app_router.dart';
//
// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _hospitalIdController =
//   TextEditingController(text: 'HOS-001');
//   final TextEditingController _staffIdController =
//   TextEditingController(text: 'TECH-123');
//
//   bool _isLoading = false;
//
//   @override
//   void dispose() {
//     _hospitalIdController.dispose();
//     _staffIdController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//
//     // 🧪 Here you could call a real backend later.
//     // For now we just simulate a delay:
//     await Future.delayed(const Duration(seconds: 1));
//
//     setState(() => _isLoading = false);
//
//     // If ok → go to main app (welcome page)
//     Navigator.pushReplacementNamed(context, AppRoutes.welcome);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Scaffold(
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.bloodtype, size: 64, color: theme.colorScheme.primary),
//               const SizedBox(height: 16),
//               Text(
//                 'HemaType – Hospital Login',
//                 style: theme.textTheme.headlineSmall
//                     ?.copyWith(fontWeight: FontWeight.bold),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'This application is intended for hospitals and\n'
//                     'government laboratories to manage blood group testing\n'
//                     'and donor alerts.',
//                 style: theme.textTheme.bodySmall,
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24),
//
//               // FORM
//               Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     TextFormField(
//                       controller: _hospitalIdController,
//                       decoration: const InputDecoration(
//                         labelText: 'Hospital ID / Code',
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.trim().isEmpty) {
//                           return 'Please enter hospital ID';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     TextFormField(
//                       controller: _staffIdController,
//                       decoration: const InputDecoration(
//                         labelText: 'Staff ID / Username',
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.trim().isEmpty) {
//                           return 'Please enter staff ID / username';
//                         }
//                         return null;
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 24),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _isLoading ? null : _login,
//                   child: _isLoading
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Text('Login'),
//                 ),
//               ),
//
//               const SizedBox(height: 12),
//               Text(
//                 'Demo only – credentials are not verified.\n'
//                     'In the future, this could be connected to a secure\n'
//                     'Ministry of Health authentication system.',
//                 style: theme.textTheme.bodySmall,
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// lib/features/auth/login_page.dart
import '../../core/fcm/fcm_token_service.dart';

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../app_router.dart';
import '../../core/session.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _hospitalIdController =
  TextEditingController(text: 'HOS-001');
  final TextEditingController _staffIdController =
  TextEditingController(text: 'TECH-123');

  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scaleAnimation =
        CurvedAnimation(parent: _animController, curve: Curves.easeOutBack);

    _animController.forward();
  }

  @override
  void dispose() {
    _hospitalIdController.dispose();
    _staffIdController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final hospitalId = _hospitalIdController.text.trim().toUpperCase();
      final staffId = _staffIdController.text.trim();

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(hospitalId)
          .get();

      if (!doc.exists) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Hospital ID not found in users database')),
        );
        return;
      }

      final data = doc.data()!;

      // ✅ 1) check ACTIVE
      final bool active = (data['active'] ?? true) == true;
      if (!active) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This account is disabled.')),
        );
        return;
      }

      // verify STAFF ID (basic check)
      final savedStaffId = (data['staffId'] ?? '').toString();
      if (savedStaffId.isNotEmpty && savedStaffId != staffId) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wrong Staff ID.')),
        );
        return;
      }

      // role
      final role = (data['role'] ?? 'user').toString(); // admin / user

      //Save into Session (used by WelcomePage)
      Session.hospitalId = hospitalId;
      Session.staffId = staffId;
      Session.role = role;
      Session.isAdmin = (role == 'admin');


      //Optional fields
      Session.city = (data['city'] ?? '').toString();
      Session.country = (data['country'] ?? 'Lebanon').toString();

      await FcmTokenService.saveTokenToFirestore();
      FcmTokenService.listenForTokenRefresh();


      if (!mounted) return;
      setState(() => _isLoading = false);

      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/login_bg.jpg', fit: BoxFit.cover),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary.withOpacity(0.75),
                  Colors.black.withOpacity(0.65),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.2,
                        ),
                      ),
                      child: _buildCardContent(context),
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

  Widget _buildCardContent(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.16),
          ),
          child: const Icon(Icons.bloodtype_rounded,
              size: 40, color: Colors.white),
        ),
        const SizedBox(height: 12),

        Text(
          'HemaType',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),

        Text(
          'Hospital & Government Portal',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withOpacity(0.85),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),

        Text(
          'Sign in with your hospital credentials to manage\n'
              'blood group testing and donor coordination.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),

        Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                controller: _hospitalIdController,
                label: 'Hospital ID / Code',
                icon: Icons.local_hospital_outlined,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _staffIdController,
                label: 'Staff ID / Username',
                icon: Icons.badge_outlined,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: Colors.white,
              foregroundColor: Colors.red,
              elevation: 3,
            ),
            onPressed: _isLoading ? null : _login,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _isLoading
                  ? const SizedBox(
                key: ValueKey('loading'),
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text(
                key: ValueKey('text'),
                'Login',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // ✅ Register button (Option B)
        TextButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
          child: Text(
            'Create new ID (Register)',
            style: TextStyle(color: Colors.white.withOpacity(0.9)),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          'Demo only – authentication is simulated.\n'
              'Future work: secure MoH integration (OAuth / SSO).',
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.7),
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.85)),
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.85)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) return 'Required field';
        return null;
      },
    );
  }
}
