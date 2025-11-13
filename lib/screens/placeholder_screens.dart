import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import 'transaction_screen_content.dart';

// --- Placeholder for Transactions Screen ---
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // This is the main content for the Transactions screen (Step IV)
    return const TransactionScreenContent();
  }
}

// --- Placeholder for Settings Screen ---
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = ChangeNotifierProvider.of(context);
    final userProfile = appState.userProfile;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Application Settings & Profile',
            style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
          ),
          const Divider(height: 30),

          _buildProfileCard(context, userProfile),

          const SizedBox(height: 30),
          Text(
            'Theme Settings',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
          ),
          const Divider(height: 10),
          ListTile(
            title: const Text('Dark Mode'),
            trailing: Switch(
              value: appState.themeMode == ThemeMode.dark,
              onChanged: (isDark) {
                appState.toggleTheme(isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserProfile? profile) {
    if (profile == null) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.fullName, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold)),
                    Text('Role: ${profile.role.toUpperCase()}', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                  ],
                ),
              ],
            ),
            const Divider(height: 20),
            _buildDetailRow(context, Icons.badge, 'Employee ID', profile.employeeId),
            _buildDetailRow(context, Icons.business, 'Department', profile.department),
            // Mock data from blueprint (not in UserProfile model yet, but placeholder values are set in app_state)
            _buildDetailRow(context, Icons.verified_user, 'Director Authorizes', 'N/A (Mock)'),
            _buildDetailRow(context, Icons.phone, 'Extension', 'N/A (Mock)'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// --- User Management Screen (Admin Only) ---
class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = ChangeNotifierProvider.of(context);

    // Check for mock user roles to display access denied if needed (only admin should see this)
    if (appState.userProfile?.role != 'admin') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 60, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 20),
              Text('Access Denied', style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Theme.of(context).colorScheme.error)),
              const Text('You must have administrative privileges to view user management.'),
            ],
          ),
        ),
      );
    }

    // Fetch all user profiles from Firestore (Public path for simplicity)
    final usersStream = db
        .collection('artifacts')
        .doc(appId)
        .collection('users')
        .snapshots();

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'User Management',
            style: Theme.of(context).textTheme.headlineMedium!.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            'View and manage system user access and roles.',
            style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Theme.of(context).textTheme.bodySmall!.color),
          ),
          const Divider(height: 30),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: usersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Theme.of(context).colorScheme.error)));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No user profiles found.'));
                }

                // Process documents into UserProfile objects
                final userProfiles = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>?; // Null check on data

                  return UserProfile(
                    uid: doc.id,
                    // FIX: Null-safe access on map data
                    role: data?['role'] ?? 'user',
                    fullName: data?['full_name'] ?? 'N/A',
                    department: data?['department'] ?? 'N/A',
                    employeeId: data?['employee_id'] ?? 'N/A',
                  );
                }).toList();

                return ListView.builder(
                  itemCount: userProfiles.length,
                  itemBuilder: (context, index) {
                    final profile = userProfiles[index];
                    final isAdmin = profile.role == 'admin';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: isAdmin ? Theme.of(context).colorScheme.primary.withOpacity(0.1) : Theme.of(context).colorScheme.surface,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAdmin ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary,
                          child: Icon(isAdmin ? Icons.admin_panel_settings : Icons.person, color: Theme.of(context).colorScheme.onPrimary),
                        ),
                        title: Text(profile.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Employee ID: ${profile.employeeId} | Dept: ${profile.department}'),
                            Text('UID: ${profile.uid}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(profile.role.toUpperCase()),
                          backgroundColor: isAdmin ? Theme.of(context).colorScheme.primary : Colors.grey,
                          labelStyle: TextStyle(color: isAdmin ? Theme.of(context).colorScheme.onPrimary : Colors.black),
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('TODO: Edit details for ${profile.fullName}')),
                          );
                        },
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