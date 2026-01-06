// import 'package:flutter/material.dart';
//
// import 'package:bloodgroup/core/widgets/hema_scaffold.dart';
//
// class LearnMorePage extends StatelessWidget {
//   const LearnMorePage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return HemaScaffold(
//       title: 'Learn More',
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'About ABO & RhD Blood Groups',
//               style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Human blood is classified mainly using two systems:\n'
//                   '• The ABO system (A, B, AB, O)\n'
//                   '• The Rh system (RhD positive “+” or negative “–”)\n\n'
//                   'Together, they form your blood group, for example: A+, O-, AB+.',
//               style: t.bodyMedium,
//             ),
//
//             const SizedBox(height: 24),
//             _LearnSection(
//               title: 'How our app estimates your blood group',
//               body:
//               'This app analyzes images of agglutination cards or test strips.\n\n'
//                   'In a standard lab test, anti-A, anti-B and anti-D reagents are mixed with a drop of your blood. '
//                   'If your red blood cells clump (agglutinate) in a specific well, it indicates the presence of that antigen.\n\n'
//                   'Our AI model is trained on many labeled images to recognize patterns of clumping vs. non-clumping and infer the most likely ABO/Rh group.',
//             ),
//
//             const SizedBox(height: 16),
//             _LearnSection(
//               title: 'Important limitations',
//               body:
//               '• This app is a **support tool**, not a medical device.\n'
//                   '• It can make mistakes, especially with poor lighting, low image quality, or unusual samples.\n'
//                   '• It must **never** replace a certified lab test for:\n'
//                   '  – Blood transfusions\n'
//                   '  – Surgery preparation\n'
//                   '  – Pregnancy care\n'
//                   '  – Any medical decision.\n\n'
//                   'Always confirm your blood group in a licensed medical laboratory.',
//             ),
//
//             const SizedBox(height: 16),
//             _LearnSection(
//               title: 'Image quality tips',
//               body:
//               'To help the AI model provide better estimates:\n'
//                   '• Place the card on a plain, non-reflective background.\n'
//                   '• Use good lighting (avoid strong shadows and glare).\n'
//                   '• Keep the camera steady and focused.\n'
//                   '• Capture the entire test card inside the frame.\n'
//                   '• Avoid filters, zoom, or heavy editing.',
//             ),
//
//             const SizedBox(height: 16),
//             _LearnSection(
//               title: 'Blood donation basics',
//               body:
//               '• Healthy adults can usually donate blood every 8–12 weeks (depending on local guidelines).\n'
//                   '• You should feel well on the day of donation and meet the screening criteria.\n'
//                   '• After donating, you may feel tired; rest and drink fluids.\n\n'
//                   'Your ABO/Rh group matters because donors and recipients must be compatible. '
//                   'Some groups, like O- (universal donor) or AB+ (universal recipient), are especially important in emergencies.',
//             ),
//
//             const SizedBox(height: 16),
//             _LearnSection(
//               title: 'Privacy & data',
//               body:
//               'In this prototype, images are processed locally on the device and are not automatically uploaded to a server.\n\n'
//                   'For real national deployment, any connection to hospital or government systems must follow strict privacy, security, and consent rules.\n'
//                   'Citizens should always know:\n'
//                   '• What data is stored\n'
//                   '• Who can access it\n'
//                   '• How to opt out or delete their data.',
//             ),
//
//             const SizedBox(height: 24),
//             Text(
//               'Disclaimer',
//               style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'This app is designed for educational and research purposes. '
//                   'It does **not** replace professional medical testing, diagnosis, or treatment. '
//                   'Always consult qualified healthcare professionals for any medical decisions.',
//               style: t.bodySmall?.copyWith(color: Colors.black54),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _LearnSection extends StatelessWidget {
//   final String title;
//   final String body;
//
//   const _LearnSection({
//     required this.title,
//     required this.body,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style:
//           t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           body,
//           style: t.bodyMedium,
//         ),
//       ],
//     );
//   }
// }

import 'dart:ui';

import 'package:flutter/material.dart';

class LearnMorePage extends StatelessWidget {
  const LearnMorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learn about blood groups'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.red.shade900.withOpacity(0.95),
                  Colors.black.withOpacity(0.96),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _GlassSection(
                  title: 'ABO blood group system',
                  icon: Icons.bloodtype_outlined,
                  child: Text(
                    'The ABO system classifies blood into four main groups:\n'
                        '• Group A: has A antigens on red cells and anti-B antibodies in plasma.\n'
                        '• Group B: has B antigens on red cells and anti-A antibodies in plasma.\n'
                        '• Group AB: has both A and B antigens, and no anti-A or anti-B antibodies.\n'
                        '• Group O: has no A/B antigens, but has both anti-A and anti-B antibodies.\n\n'
                        'In agglutination tests, mixing patient red cells with anti-A or anti-B reagents '
                        'causes clumping (agglutination) when the corresponding antigen is present.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _GlassSection(
                  title: 'RhD factor (positive / negative)',
                  icon: Icons.add_reaction_outlined,
                  child: Text(
                    'The Rh system is mainly determined by the presence of the D antigen on '
                        'red blood cells:\n'
                        '• RhD positive (e.g. A+, O+): D antigen is present.\n'
                        '• RhD negative (e.g. A−, O−): D antigen is absent.\n\n'
                        'In the lab, anti-D reagent is added to the patient cells. '
                        'If agglutination occurs, the sample is considered RhD positive.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _GlassSection(
                  title: 'Agglutination tests and AI',
                  icon: Icons.science_outlined,
                  child: Text(
                    'Traditional testing can be performed using slide, tube, or gel-card methods. '
                        'In each method, laboratory staff visually inspect agglutination patterns to '
                        'determine the blood group.\n\n'
                        'In this project, we prototype how an AI model could assist by analyzing a photo '
                        'of the sample. The goal is not to replace the lab technician, but to:\n'
                        '• Support decision making in emergency situations.\n'
                        '• Reduce human error in routine testing.\n'
                        '• Help standardize documentation of results.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _GlassSection(
                  title: 'Government & donor workflow',
                  icon: Icons.account_tree_outlined,
                  child: Text(
                    'This application is designed mainly for hospitals and the Ministry of Health. '
                        'A possible national workflow is:\n\n'
                        '1. A hospital performs a blood group test and confirms the result.\n'
                        '2. The result is stored in the hospital information system and, when allowed, '
                        'shared with the Ministry of Health.\n'
                        '3. When a hospital has a shortage of a certain blood type, it sends an urgent '
                        'request to the Ministry platform.\n'
                        '4. The platform matches registered donors with that blood type and location.\n'
                        '5. Donors receive SMS / WhatsApp / Email notifications and are guided to the '
                        'nearest donation center (as shown in the map screen).\n\n'
                        'In this prototype, we simulate some parts of this workflow and focus on the '
                        'mobile interface and AI analysis concept.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _GlassSection(
                  title: 'Important disclaimer',
                  icon: Icons.warning_amber_rounded,
                  child: Text(
                    'This prototype is for academic and demonstration purposes only. It is NOT a '
                        'certified medical device. Any real deployment would require:\n'
                        '• Clinical validation of the AI model.\n'
                        '• Approval by health authorities.\n'
                        '• Integration with secure hospital and government systems.\n'
                        '• Strict patient data protection and privacy policies.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _GlassSection({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.15),
                    ),
                    child: Icon(icon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

