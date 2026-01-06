import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/session.dart';

class CitizensListPage extends StatefulWidget {
  const CitizensListPage({super.key});

  @override
  State<CitizensListPage> createState() => _CitizensListPageState();
}

class _CitizensListPageState extends State<CitizensListPage> {
  static const String country = 'Lebanon';

  final List<String> cities = const [
    'All',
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

  final List<String> bloodGroups = const [
    'All',
    'A+','A-','B+','B-','AB+','AB-','O+','O-',
  ];

  String selectedCity = 'All';
  String selectedBlood = 'All';

  Query<Map<String, dynamic>> _query() {
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('citizens')
        .where('country', isEqualTo: country);

    if (selectedCity != 'All') {
      q = q.where('city', isEqualTo: selectedCity);
    }
    if (selectedBlood != 'All') {
      q = q.where('bloodGroup', isEqualTo: selectedBlood);
    }

    return q;
  }

  bool get _isAdmin => Session.role == 'admin';

  Future<void> _deleteCitizen(String docId) async {
    await FirebaseFirestore.instance.collection('citizens').doc(docId).delete();
  }

  Future<void> _clearAllCitizens() async {
    final q = await FirebaseFirestore.instance
        .collection('citizens')
        .where('country', isEqualTo: country)
        .get();

    if (q.docs.isEmpty) return;

    final batch = FirebaseFirestore.instance.batch();
    for (final d in q.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();
  }

  Future<bool> _confirmDialog({
    required String title,
    required String message,
  }) async {
    return (await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    )) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citizens (Lebanon)'),
        actions: [
          if (_isAdmin)
            IconButton(
              tooltip: "Clear all citizens",
              icon: const Icon(Icons.delete_sweep),
              onPressed: () async {
                final ok = await _confirmDialog(
                  title: "Clear ALL citizens?",
                  message:
                  "This will delete all citizens saved for Lebanon. This cannot be undone.",
                );
                if (!ok) return;

                try {
                  await _clearAllCitizens();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("✅ All citizens deleted")),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("❌ Failed: $e")),
                  );
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCity,
                    items: cities
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedCity = v ?? 'All'),
                    decoration: const InputDecoration(
                      labelText: 'City',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedBlood,
                    items: bloodGroups
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedBlood = v ?? 'All'),
                    decoration: const InputDecoration(
                      labelText: 'Blood group',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _query().snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No citizens found.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final d = doc.data();

                    final name = (d['name'] ?? '').toString();
                    final city = (d['city'] ?? '').toString();
                    final bg = (d['bloodGroup'] ?? '').toString();
                    final phone = (d['phone'] ?? '').toString();

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(bg.isNotEmpty ? bg : '?'),
                        ),
                        title: Text(name.isEmpty ? 'No name' : name),
                        subtitle: Text('City: $city\nPhone: $phone'),
                        trailing: _isAdmin
                            ? IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await _confirmDialog(
                              title: "Delete this citizen?",
                              message:
                              "Are you sure you want to delete ${name.isEmpty ? 'this citizen' : name}?",
                            );
                            if (!ok) return;

                            try {
                              await _deleteCitizen(doc.id);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("✅ Citizen deleted")),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("❌ Failed: $e")),
                              );
                            }
                          },
                        )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
