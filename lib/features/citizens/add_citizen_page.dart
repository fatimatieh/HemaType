import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddCitizenPage extends StatefulWidget {
  const AddCitizenPage({super.key});

  @override
  State<AddCitizenPage> createState() => _AddCitizenPageState();
}

class _AddCitizenPageState extends State<AddCitizenPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedCity = 'Beirut';
  String _selectedBloodGroup = 'A+';
  bool _isSaving = false;

  //  Fixed capitalization: keep city names consistent
  final List<String> cities = [
    'Beirut',
    'Tripoli',
    'Sidon',
    'Tyre',
    'Byblos',
    'Jounieh',
    'Zahle',
    'Baalbek',
    'Nabatieh',
    'Harouf',
    'Doueir',
    'Jebchit',
    'Habboush',
    'Ebba',
    'Zefta',
    'Charqiyeh',
    'Kfarsir',
    'Sarafand',
    'Choukine',
    'Toul',
    'Zebdine',
    'Kfarromen',
    'Kfarjoz',
    'kora',
    'Kosba',
    'Chekka',
    'Tripoli',
    'Akkar',
    'Batroun',
    'Anfeh',
  ];

  final List<String> bloodGroups = [
    'A+','A-','B+','B-','AB+','AB-','O+','O-'
  ];

  // ✅ Lebanon only (as you said)
  static const String _country = 'Lebanon';

  String _normalizePhone(String input) {
    // Keep only digits (simple normalization)
    return input.replaceAll(RegExp(r'[^0-9]'), '');
  }

  Future<void> _saveCitizen() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final name = _nameController.text.trim();
      final phone = _normalizePhone(_phoneController.text.trim());

      // ✅ Optional: prevent duplicates by phone (simple check)
      final existing = await FirebaseFirestore.instance
          .collection('citizens')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This phone is already registered.')),
        );
        return;
      }

      // ✅ Save with country field so it appears in "Citizens (Lebanon)"
      await FirebaseFirestore.instance.collection('citizens').add({
        'name': name,
        'phone': phone,
        'city': _selectedCity,
        'bloodGroup': _selectedBloodGroup,
        'country': _country, // ✅ THIS IS THE IMPORTANT FIX
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Citizen added successfully')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save citizen: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Citizen')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone number'),
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedCity,
                items: cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCity = v!),
                decoration: const InputDecoration(labelText: 'City'),
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                items: bloodGroups.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setState(() => _selectedBloodGroup = v!),
                decoration: const InputDecoration(labelText: 'Blood group'),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _saveCitizen,
                child: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Save citizen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
