import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'dashboard_screen.dart'; // Will be created next
import 'product_list_screen.dart'; // Will be created next
import 'placeholder_screens.dart'; // Contains Transaction, User Mgmt, Settings

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ProductListScreen(),
    const TransactionsScreen(),
    const UserManagementScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = ChangeNotifierProvider.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    final userRole = appState.userProfile?.role ?? 'user';
    final userFullName = appState.userProfile?.fullName ?? 'Inventory Staff';
    final userUid = appState.currentUser?.uid ?? 'ID_UNKNOWN';

    final List<Map<String, dynamic>> navConfigs = [
      {'icon': Icons.dashboard, 'label': 'Dashboard', 'index': 0},
      {'icon': Icons.inventory, 'label': 'Products', 'index': 1},
      {'icon': Icons.qr_code_scanner, 'label': 'Transactions', 'index': 2},
      if (userRole == 'admin')
        {'icon': Icons.people, 'label': 'User Management', 'index': 3},
      {'icon': Icons.settings, 'label': 'Settings', 'index': userRole == 'admin' ? 4 : 3},
    ];

    Widget currentScreen = _screens[_selectedIndex];

    final themeToggle = IconButton(
      icon: Icon(appState.themeMode == ThemeMode.dark ? Icons.wb_sunny : Icons.nightlight_round),
      onPressed: () {
        appState.toggleTheme(appState.themeMode != ThemeMode.dark);
      },
    );

    final sideBar = ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'IMS NAVIGATION',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...navConfigs.map((config) {
          final index = config['index'] as int;
          return ListTile(
            leading: Icon(config['icon'] as IconData),
            title: Text(config['label'] as String),
            selected: _selectedIndex == index,
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
            },
          );
        }).toList(),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('User: $userFullName (${userRole.toUpperCase()})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('ID: ${appState.currentUserId}', style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall!.color)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            onPressed: () {
              appState.simulateLogout();
            },
          ),
        ),
      ],
    );

    final currentTitle = navConfigs.firstWhere((c) => c['index'] == _selectedIndex)['label'] as String;

    return Scaffold(
      appBar: AppBar(
        title: Text('IMS: $currentTitle'),
        actions: [
          if (isMobile) themeToggle,
          if (!isMobile) const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: isMobile
          ? BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: navConfigs.indexWhere((config) => config['index'] == _selectedIndex),
        onTap: (index) {
          setState(() {
            _selectedIndex = navConfigs[index]['index'] as int;
          });
        },
        items: navConfigs.map((config) {
          return BottomNavigationBarItem(
            icon: Icon(config['icon'] as IconData),
            label: config['label'] as String,
          );
        }).toList(),
      )
          : null,

      body: isMobile
          ? currentScreen
          : Row(
        children: [
          Container(
            width: 250,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                right: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: themeToggle,
                ),
                Expanded(
                  child: sideBar,
                ),
              ],
            ),
          ),
          Expanded(
            child: currentScreen,
          ),
        ],
      ),
      // Floating Action Button (Admin only) for adding products
      floatingActionButton: (_selectedIndex == 1 && userRole == 'admin')
          ? FloatingActionButton.extended(
        onPressed: () {
          // To be implemented next: Show Add Product Form Modal
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Open Add Product Form (Next Step)')),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      )
          : null,
    );
  }
}