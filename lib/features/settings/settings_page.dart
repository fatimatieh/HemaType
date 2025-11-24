// lib/features/settings/settings_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bloodgroup/core/theme/theme_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool donationAlerts = true;
  String notificationChannel = 'SMS';
  String language = 'English';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Blood Donation Alerts',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Receive urgent blood donation alerts'),
            subtitle: const Text(
                'You can be notified when someone nearby needs your blood type.'),
            value: donationAlerts,
            onChanged: (value) {
              setState(() => donationAlerts = value);
            },
          ),
          const SizedBox(height: 12),

          Text(
            'Notification channel',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildChannelChip('SMS'),
              _buildChannelChip('WhatsApp'),
              _buildChannelChip('Both'),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            'App Appearance',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          // ✅ Dark mode now really changes the app theme
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Toggle between light and dark theme.'),
            value: themeProvider.themeMode == ThemeMode.dark,
            onChanged: (value) {
              themeProvider.toggleTheme(value);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    value
                        ? 'Dark mode enabled.'
                        : 'Light mode enabled.',
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          Text(
            'Language',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: language,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'English',
                child: Text('English'),
              ),
              DropdownMenuItem(
                value: 'Arabic',
                child: Text('Arabic'),
              ),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() => language = value);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Language preference saved: $value'),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          Text(
            'About donor network (future feature)',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Later we will connect this app with a secure government system. '
                'Hospitals will be able to request specific blood types, and '
                'citizens who opted in for alerts can be contacted by SMS or '
                'WhatsApp.\n\n'
                'Right now these settings are only saved inside the app session, '
                'without any real server or database.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildChannelChip(String label) {
    final selected = notificationChannel == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setState(() => notificationChannel = label);
      },
    );
  }
}
