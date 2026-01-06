import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../app_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _hospitalIdController = TextEditingController();
  final _staffIdController = TextEditingController();
  final _cityController = TextEditingController(text: 'Tripoli');

  String _role = 'user'; // user / admin
  bool _active = true;
  bool _saving = false;

  static const String _country = 'Lebanon';

  @override
  void dispose() {
    _hospitalIdController.dispose();
    _staffIdController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final hospitalId = _hospitalIdController.text.trim().toUpperCase();
      final staffId = _staffIdController.text.trim();
      final city = _cityController.text.trim();

      // Save user as document ID = hospitalId
      await FirebaseFirestore.instance.collection('users').doc(hospitalId).set({
        'hospitalId': hospitalId,
        'staffId': staffId,
        'role': _role, // 'admin' or 'user'
        'active': _active,
        'city': city,
        'country': _country,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registered successfully ✅')),
      );

      // Go back to login
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Register failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register User')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _hospitalIdController,
                decoration: const InputDecoration(
                  labelText: 'Hospital ID (example: HOS-001 or ABC-001)',
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _staffIdController,
                decoration: const InputDecoration(
                  labelText: 'Staff ID (example: TECH-123)',
                ),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(labelText: 'City'),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'user', child: Text('User')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (v) => setState(() => _role = v ?? 'user'),
              ),
              const SizedBox(height: 12),

              SwitchListTile(
                title: const Text('Active'),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saving ? null : _register,
                child: _saving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
