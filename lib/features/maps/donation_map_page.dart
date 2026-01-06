// lib/features/maps/donation_map_page.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DonationMapPage extends StatelessWidget {
  const DonationMapPage({super.key});

  Future<void> _openGoogleMapsSearch(String query) async {
    // This opens the REAL Google Maps app (or browser if not installed)
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not open Google Maps');
    }
  }

  Future<void> _openDirectionsTo(double lat, double lng) async {
    // Opens Google Maps directions to a specific place
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not open directions');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation Centers'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Open Google Maps to search for nearby blood banks and hospitals, '
                  'or get directions to a specific center.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.search),
                label: const Text('Search Blood Banks Near Me'),
                onPressed: () => _openGoogleMapsSearch('blood bank near me'),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.local_hospital_outlined),
                label: const Text('Search Hospitals Near Me'),
                onPressed: () => _openGoogleMapsSearch('hospital near me'),
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.directions),
                label: const Text('Directions to Example Center'),
                onPressed: () => _openDirectionsTo(33.8938, 35.5018), // Beirut example
              ),
            ),

            const Spacer(),

            Text(
              'Tip: This uses the real Google Maps app, so you get search bar, '
                  'street names, directions, and live traffic.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
