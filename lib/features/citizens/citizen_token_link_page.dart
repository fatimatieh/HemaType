import 'package:flutter/material.dart';
import '../../core/fcm/fcm_token_service.dart';

class CitizenTokenLinkPage extends StatefulWidget {
  const CitizenTokenLinkPage({super.key});

  @override
  State<CitizenTokenLinkPage> createState() => _CitizenTokenLinkPageState();
}

class _CitizenTokenLinkPageState extends State<CitizenTokenLinkPage> {
  final _phoneController = TextEditingController();
  bool _loading = false;
  String _msg = '';

  Future<void> _link() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      setState(() => _msg = 'Please enter your phone number.');
      return;
    }

    setState(() {
      _loading = true;
      _msg = '';
    });

    try {
      await FcmTokenService.saveTokenToCitizenByPhone(phone);

      setState(() {
        _msg =
        'Done ✅ If your phone exists in Firestore citizens, the token is saved.';
      });
    } catch (e) {
      setState(() => _msg = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enable Blood Alerts')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Enter your phone number to link this device for blood request alerts.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _link,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Enable Alerts'),
              ),
            ),
            const SizedBox(height: 12),
            if (_msg.isNotEmpty)
              Text(
                _msg,
                style: TextStyle(
                  color: _msg.startsWith('Error') ? Colors.red : Colors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
