import 'package:flutter/material.dart';
import '../../core/session.dart';
import '../../core/services/alert_api.dart';

class SendAlertPage extends StatefulWidget {
  const SendAlertPage({super.key});

  @override
  State<SendAlertPage> createState() => _SendAlertPageState();
}

class _SendAlertPageState extends State<SendAlertPage> {
  final _bloodCtrl = TextEditingController(text: "A+");
  final _cityCtrl = TextEditingController();

  bool _loading = false;
  String _msg = "";

  @override
  void initState() {
    super.initState();
    // default city from session if available
    _cityCtrl.text = Session.city ?? "Beirut";
  }

  Future<void> _send() async {
    setState(() {
      _loading = true;
      _msg = "";
    });

    try {
      // final res = await AlertApi.sendBloodAlert(
      //   bloodGroup: _bloodCtrl.text.trim(),
      //   city: _cityCtrl.text.trim(),
      // );

      final res = await AlertApi.sendBloodAlert(
        bloodGroup: _bloodCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        forceEmulator: true,
      );


      setState(() {
        _msg = "✅ Sent: ${res["sent"]} | Failed: ${res["failed"]}";
      });
    } catch (e) {
      setState(() {
        _msg = "❌ $e";
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Extra safety: only admin can open
    final isAdmin = (Session.role == "admin");

    return Scaffold(
      appBar: AppBar(title: const Text("Send Blood Alert")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (!isAdmin)
              const Text("You are not allowed to send alerts.",
                  style: TextStyle(color: Colors.red)),

            TextField(
              controller: _bloodCtrl,
              decoration: const InputDecoration(
                labelText: "Blood Group (example: A+)",
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(
                labelText: "City (example: Beirut)",
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (!isAdmin || _loading) ? null : _send,
                child: _loading
                    ? const SizedBox(
                    height: 18, width: 18, child: CircularProgressIndicator())
                    : const Text("Send Alert"),
              ),
            ),
            const SizedBox(height: 12),
            Text(_msg, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
