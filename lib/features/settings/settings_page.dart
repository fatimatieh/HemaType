// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../core/theme/theme_provider.dart';
//
// class SettingsPage extends StatefulWidget {
//   const SettingsPage({super.key});
//
//   @override
//   State<SettingsPage> createState() => _SettingsPageState();
// }
//
// class _SettingsPageState extends State<SettingsPage> {
//   // Hospital / admin info
//   final TextEditingController _hospitalNameController =
//   TextEditingController(text: 'Central Hospital');
//   final TextEditingController _hospitalIdController =
//   TextEditingController(text: 'HOS-001');
//   final TextEditingController _staffNameController =
//   TextEditingController(text: 'Lab Technician');
//   String _staffRole = 'Lab Technician';
//
//   // System / AI preferences
//   double _confidenceThreshold = 0.85; // 85%
//   String _defaultTestType = 'Gel card';
//   bool _autoSaveToHospitalDb = true;
//   bool _autoForwardToMoh = false;
//
//   // Emergency alerts
//   String _notificationChannel = 'SMS';
//   bool _emergencyBroadcastMode = false;
//
//   // Fake MoH integration state (prototype only)
//   bool _connectedToMoh = false;
//
//   @override
//   void dispose() {
//     _hospitalNameController.dispose();
//     _hospitalIdController.dispose();
//     _staffNameController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final themeController = Provider.of<ThemeProvider>(context);
//     final isDark = themeController.themeMode == ThemeMode.dark;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('System Settings (Hospital / MoH)'),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16),
//         children: [
//           // HOSPITAL INFORMATION
//           Text(
//             'Hospital Information',
//             style: theme.textTheme.titleMedium
//                 ?.copyWith(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 8),
//           TextField(
//             controller: _hospitalNameController,
//             decoration: const InputDecoration(
//               labelText: 'Hospital name',
//               border: OutlineInputBorder(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           TextField(
//             controller: _hospitalIdController,
//             decoration: const InputDecoration(
//               labelText: 'Hospital ID / Code',
//               border: OutlineInputBorder(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           TextField(
//             controller: _staffNameController,
//             decoration: const InputDecoration(
//               labelText: 'Staff name',
//               border: OutlineInputBorder(),
//             ),
//           ),
//           const SizedBox(height: 12),
//           DropdownButtonFormField<String>(
//             value: _staffRole,
//             decoration: const InputDecoration(
//               labelText: 'Staff role',
//               border: OutlineInputBorder(),
//             ),
//             items: const [
//               DropdownMenuItem(
//                   value: 'Lab Technician', child: Text('Lab Technician')),
//               DropdownMenuItem(
//                   value: 'Blood Bank Officer', child: Text('Blood Bank Officer')),
//               DropdownMenuItem(
//                   value: 'Emergency Doctor', child: Text('Emergency Doctor')),
//               DropdownMenuItem(
//                   value: 'Administrator', child: Text('Administrator')),
//             ],
//             onChanged: (value) {
//               if (value == null) return;
//               setState(() => _staffRole = value);
//             },
//           ),
//
//           const SizedBox(height: 24),
//
//           // SYSTEM / AI PREFERENCES
//           Text(
//             'AI & System Preferences',
//             style: theme.textTheme.titleMedium
//                 ?.copyWith(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Minimum confidence threshold: '
//                 '${(_confidenceThreshold * 100).toStringAsFixed(0)}%',
//             style: theme.textTheme.bodyMedium,
//           ),
//           Slider(
//             value: _confidenceThreshold,
//             min: 0.5,
//             max: 0.99,
//             divisions: 49,
//             label: '${(_confidenceThreshold * 100).toStringAsFixed(0)}%',
//             onChanged: (value) {
//               setState(() => _confidenceThreshold = value);
//             },
//           ),
//           const SizedBox(height: 8),
//           DropdownButtonFormField<String>(
//             value: _defaultTestType,
//             decoration: const InputDecoration(
//               labelText: 'Default blood test method',
//               border: OutlineInputBorder(),
//             ),
//             items: const [
//               DropdownMenuItem(value: 'Slide', child: Text('Slide')),
//               DropdownMenuItem(value: 'Tube', child: Text('Tube')),
//               DropdownMenuItem(value: 'Gel card', child: Text('Gel card')),
//             ],
//             onChanged: (value) {
//               if (value == null) return;
//               setState(() => _defaultTestType = value);
//             },
//           ),
//           const SizedBox(height: 8),
//           SwitchListTile(
//             title: const Text('Auto-save results to hospital database'),
//             subtitle: const Text(
//                 'Store each blood group result automatically in the local hospital system'),
//             value: _autoSaveToHospitalDb,
//             onChanged: (value) {
//               setState(() => _autoSaveToHospitalDb = value);
//             },
//           ),
//           SwitchListTile(
//             title: const Text('Auto-forward results to Ministry of Health'),
//             subtitle: const Text(
//                 'In a full deployment, this would send anonymized results to the national platform'),
//             value: _autoForwardToMoh,
//             onChanged: (value) {
//               setState(() => _autoForwardToMoh = value);
//             },
//           ),
//
//           const SizedBox(height: 24),
//
//           // EMERGENCY ALERT SETTINGS
//           Text(
//             'Emergency Donor Alerts',
//             style: theme.textTheme.titleMedium
//                 ?.copyWith(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Choose the default channel used to contact donors:',
//             style: theme.textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 8),
//           Wrap(
//             spacing: 8,
//             children: [
//               _buildChannelChip('SMS'),
//               _buildChannelChip('WhatsApp'),
//               _buildChannelChip('Email'),
//             ],
//           ),
//           const SizedBox(height: 8),
//           SwitchListTile(
//             title: const Text('Emergency broadcast mode'),
//             subtitle: const Text(
//                 'If enabled, alerts can be sent to a larger list of donors'),
//             value: _emergencyBroadcastMode,
//             onChanged: (value) {
//               setState(() => _emergencyBroadcastMode = value);
//             },
//           ),
//           const SizedBox(height: 8),
//           SizedBox(
//             width: double.infinity,
//             child: OutlinedButton.icon(
//               onPressed: () {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text(
//                       'Test alert sent (simulation).\n'
//                           'Channel: $_notificationChannel, '
//                           'Emergency mode: ${_emergencyBroadcastMode ? 'On' : 'Off'}',
//                     ),
//                   ),
//                 );
//               },
//               icon: const Icon(Icons.notification_important_outlined),
//               label: const Text('Send test alert (simulation)'),
//             ),
//           ),
//
//           const SizedBox(height: 24),
//
//           // GOVERNMENT / MoH INTEGRATION
//           Text(
//             'Ministry of Health Integration',
//             style: theme.textTheme.titleMedium
//                 ?.copyWith(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 8),
//           ListTile(
//             contentPadding: EdgeInsets.zero,
//             leading: Icon(
//               _connectedToMoh ? Icons.check_circle : Icons.cloud_off_outlined,
//               color: _connectedToMoh ? Colors.green : theme.colorScheme.error,
//             ),
//             title: Text(
//               _connectedToMoh
//                   ? 'Connected to national donor platform'
//                   : 'Not connected to national donor platform',
//             ),
//             subtitle: const Text(
//               'In the real system, this app would connect securely to a central '
//                   'government database of registered donors and their blood groups.',
//             ),
//           ),
//           const SizedBox(height: 8),
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 setState(() => _connectedToMoh = !_connectedToMoh);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text(
//                       _connectedToMoh
//                           ? 'Simulated: connected to Ministry of Health platform.'
//                           : 'Simulated: disconnected from Ministry platform.',
//                     ),
//                   ),
//                 );
//               },
//               icon: const Icon(Icons.cloud_sync_outlined),
//               label: Text(
//                 _connectedToMoh ? 'Disconnect (simulation)' : 'Connect (simulation)',
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 24),
//
//           // APPEARANCE (DARK MODE)
//           Text(
//             'Appearance',
//             style: theme.textTheme.titleMedium
//                 ?.copyWith(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 8),
//           SwitchListTile(
//             title: const Text('Dark mode'),
//             subtitle: const Text('Switch between light and dark theme'),
//             value: isDark,
//             onChanged: (value) {
//               themeController.toggleTheme(value);
//             },
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton(
//             onPressed: () {
//               themeController.setSystemTheme();
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text('Now following system theme')),
//               );
//             },
//             child: const Text('Use system theme'),
//           ),
//
//           const SizedBox(height: 24),
//
//           // SAVE BUTTON (local only)
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               onPressed: _saveAllSettings,
//               icon: const Icon(Icons.save_outlined),
//               label: const Text('Save all settings (local prototype)'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildChannelChip(String label) {
//     final selected = _notificationChannel == label;
//     return ChoiceChip(
//       label: Text(label),
//       selected: selected,
//       onSelected: (_) {
//         setState(() => _notificationChannel = label);
//       },
//     );
//   }
//
//   void _saveAllSettings() {
//     final summary = StringBuffer()
//       ..writeln('Hospital: ${_hospitalNameController.text} (${_hospitalIdController.text})')
//       ..writeln('Staff: ${_staffNameController.text} ($_staffRole)')
//       ..writeln(
//           'AI threshold: ${(_confidenceThreshold * 100).toStringAsFixed(0)}% | '
//               'Test type: $_defaultTestType')
//       ..writeln(
//           'Auto-save DB: $_autoSaveToHospitalDb | Auto-forward MoH: $_autoForwardToMoh')
//       ..writeln(
//           'Alerts via: $_notificationChannel | Emergency mode: $_emergencyBroadcastMode')
//       ..writeln('Connected to MoH: $_connectedToMoh');
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Settings saved locally (prototype):\n$summary',
//           maxLines: 6,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/session.dart';
import '../../core/theme/theme_provider.dart';
import '../../app_router.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeController = Provider.of<ThemeProvider>(context);

    // ✅ Your existing logic
    final isDark = themeController.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle('Account'),
          _InfoCard(
            children: [
              _InfoTile(
                icon: Icons.badge_outlined,
                title: 'Hospital / Gov ID',
                value: Session.hospitalId.isEmpty ? 'Not set' : Session.hospitalId,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.verified_user_outlined,
                title: 'Role',
                value: Session.role,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.location_city_outlined,
                title: 'City',
                value: Session.city.isEmpty ? 'Not set' : Session.city,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.public_outlined,
                title: 'Country',
                value: Session.country,
              ),
            ],
          ),

          const SizedBox(height: 20),

          const _SectionTitle('Appearance'),
          _InfoCard(
            children: [
              SwitchListTile(
                value: isDark,
                onChanged: (value) {
                  // ✅ Your ThemeProvider expects a bool
                  themeController.toggleTheme(value);
                },
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark mode'),
                subtitle: Text(isDark ? 'Enabled' : 'Disabled'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings_brightness_outlined),
                title: const Text('Use system theme'),
                subtitle: const Text('Follow your phone system appearance'),
                onTap: () {
                  themeController.setSystemTheme();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Now following system theme')),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          const _SectionTitle('Session'),
          _InfoCard(
            children: [
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red),
                ),
                subtitle: const Text('Sign out of this account'),
                onTap: () => _confirmLogout(context),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            'HemaType • v1.0',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);

              // ✅ clear your custom session
              Session.clear();

              // ✅ go to login and clear back stack
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.login,
                    (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

/// ---------- UI HELPERS ----------

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Column(children: children),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
    );
  }
}
