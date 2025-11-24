import 'package:flutter/material.dart';

import 'package:bloodgroup/core/widgets/hema_scaffold.dart';

class LearnMorePage extends StatelessWidget {
  const LearnMorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return HemaScaffold(
      title: 'Learn More',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'About ABO & RhD Blood Groups',
              style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Human blood is classified mainly using two systems:\n'
                  '• The ABO system (A, B, AB, O)\n'
                  '• The Rh system (RhD positive “+” or negative “–”)\n\n'
                  'Together, they form your blood group, for example: A+, O-, AB+.',
              style: t.bodyMedium,
            ),

            const SizedBox(height: 24),
            _LearnSection(
              title: 'How our app estimates your blood group',
              body:
              'This app analyzes images of agglutination cards or test strips.\n\n'
                  'In a standard lab test, anti-A, anti-B and anti-D reagents are mixed with a drop of your blood. '
                  'If your red blood cells clump (agglutinate) in a specific well, it indicates the presence of that antigen.\n\n'
                  'Our AI model is trained on many labeled images to recognize patterns of clumping vs. non-clumping and infer the most likely ABO/Rh group.',
            ),

            const SizedBox(height: 16),
            _LearnSection(
              title: 'Important limitations',
              body:
              '• This app is a **support tool**, not a medical device.\n'
                  '• It can make mistakes, especially with poor lighting, low image quality, or unusual samples.\n'
                  '• It must **never** replace a certified lab test for:\n'
                  '  – Blood transfusions\n'
                  '  – Surgery preparation\n'
                  '  – Pregnancy care\n'
                  '  – Any medical decision.\n\n'
                  'Always confirm your blood group in a licensed medical laboratory.',
            ),

            const SizedBox(height: 16),
            _LearnSection(
              title: 'Image quality tips',
              body:
              'To help the AI model provide better estimates:\n'
                  '• Place the card on a plain, non-reflective background.\n'
                  '• Use good lighting (avoid strong shadows and glare).\n'
                  '• Keep the camera steady and focused.\n'
                  '• Capture the entire test card inside the frame.\n'
                  '• Avoid filters, zoom, or heavy editing.',
            ),

            const SizedBox(height: 16),
            _LearnSection(
              title: 'Blood donation basics',
              body:
              '• Healthy adults can usually donate blood every 8–12 weeks (depending on local guidelines).\n'
                  '• You should feel well on the day of donation and meet the screening criteria.\n'
                  '• After donating, you may feel tired; rest and drink fluids.\n\n'
                  'Your ABO/Rh group matters because donors and recipients must be compatible. '
                  'Some groups, like O- (universal donor) or AB+ (universal recipient), are especially important in emergencies.',
            ),

            const SizedBox(height: 16),
            _LearnSection(
              title: 'Privacy & data',
              body:
              'In this prototype, images are processed locally on the device and are not automatically uploaded to a server.\n\n'
                  'For real national deployment, any connection to hospital or government systems must follow strict privacy, security, and consent rules.\n'
                  'Citizens should always know:\n'
                  '• What data is stored\n'
                  '• Who can access it\n'
                  '• How to opt out or delete their data.',
            ),

            const SizedBox(height: 24),
            Text(
              'Disclaimer',
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'This app is designed for educational and research purposes. '
                  'It does **not** replace professional medical testing, diagnosis, or treatment. '
                  'Always consult qualified healthcare professionals for any medical decisions.',
              style: t.bodySmall?.copyWith(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearnSection extends StatelessWidget {
  final String title;
  final String body;

  const _LearnSection({
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
          t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          body,
          style: t.bodyMedium,
        ),
      ],
    );
  }
}
