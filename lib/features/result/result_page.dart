// lib/features/result/result_page.dart
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bloodgroup/app_router.dart';
import 'package:bloodgroup/core/pdf_service.dart';
import 'package:bloodgroup/core/widgets/hema_scaffold.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({super.key});

  // ABO/RhD compatibility map (simple, static rules)
  Map<String, Map<String, List<String>>> get _compat => {
    'O-': {
      'donateTo': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
      'receiveFrom': ['O-']
    },
    'O+': {
      'donateTo': ['O+', 'A+', 'B+', 'AB+'],
      'receiveFrom': ['O-', 'O+']
    },
    'A-': {
      'donateTo': ['A-', 'A+', 'AB-', 'AB+'],
      'receiveFrom': ['O-', 'A-']
    },
    'A+': {
      'donateTo': ['A+', 'AB+'],
      'receiveFrom': ['O-', 'O+', 'A-', 'A+']
    },
    'B-': {
      'donateTo': ['B-', 'B+', 'AB-', 'AB+'],
      'receiveFrom': ['O-', 'B-']
    },
    'B+': {
      'donateTo': ['B+', 'AB+'],
      'receiveFrom': ['O-', 'O+', 'B-', 'B+']
    },
    'AB-': {
      'donateTo': ['AB-', 'AB+'],
      'receiveFrom': ['O-', 'A-', 'B-', 'AB-']
    },
    'AB+': {
      'donateTo': ['AB+'],
      'receiveFrom': [
        'O-',
        'O+',
        'A-',
        'A+',
        'B-',
        'B+',
        'AB-',
        'AB+',
      ]
    },
  };

  @override
  Widget build(BuildContext context) {
    // ✅ Safely read arguments from AnalyzingPage
    final args =
    ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    final String bloodType = (args?['bloodType'] as String?) ?? 'A+';
    final double confidence = (args?['confidence'] as double?) ?? 0.92;

    final theme = Theme.of(context);
    final comp = _compat[bloodType] ??
        {
          'donateTo': <String>[],
          'receiveFrom': <String>[],
        };

    return HemaScaffold(
      title: 'Your Result',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Card with big result
            Card(
              elevation: 0,
              color: theme.colorScheme.primaryContainer.withOpacity(.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    Text(
                      'Blood Type',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bloodType,
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Short explanation
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'What this means',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _explain(bloodType),
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 16),

            // Compatibility lists
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _compatCard(
                    title: 'You can receive from',
                    values: comp['receiveFrom']!,
                    theme: theme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _compatCard(
                    title: 'You can donate to',
                    values: comp['donateTo']!,
                    theme: theme,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Actions: PDF + Share
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _savePdf(context, bloodType, confidence),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: const Text('Save as PDF'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () =>
                        _sharePdf(context, bloodType, confidence),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Button to open donation map
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.location_on_outlined),
                label: const Text('Find nearby donation centers'),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.donationMap);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compatCard({
    required String title,
    required List<String> values,
    required ThemeData theme,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (values.isEmpty)
              Text('—', style: theme.textTheme.bodyMedium)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: values
                    .map(
                      (b) => Chip(
                    label: Text(b),
                    side: BorderSide(
                      color: theme.colorScheme.outlineVariant,
                    ),
                  ),
                )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  String _explain(String bt) {
    final abo = bt.replaceAll('+', '').replaceAll('-', '').toUpperCase();
    final rh = bt.endsWith('+') ? 'RhD positive' : 'RhD negative';
    return 'Your result suggests you are type $abo ($rh). This is based on the pattern of agglutination reactions in the uploaded image. '
        'Accuracy is an estimate from the model and should be interpreted with clinical context.';
  }

  // === PDF + SHARE HELPERS ===

  Future<void> _savePdf(
      BuildContext context, String bloodType, double confidence) async {
    try {
      final file = await PdfService.instance
          .generateResultPdf(bloodType: bloodType, confidence: confidence);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved: ${file.path.split('/').last}'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save PDF: $e')),
        );
      }
    }
  }

  Future<void> _sharePdf(
      BuildContext context, String bloodType, double confidence) async {
    try {
      final file = await PdfService.instance
          .generateResultPdf(bloodType: bloodType, confidence: confidence);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'My blood type result from HemaType',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share PDF: $e')),
        );
      }
    }
  }
}
