import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/assets/presentation/screens/asset_list_screen.dart';
import 'package:inventory_ibero/features/user_management/presentation/screens/user_list_screen.dart';
import '../../../../features/auth/presentation/screens/login_screen.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/auth/domain/entities/user.dart';

import 'package:inventory_ibero/features/assets/presentation/screens/batch_assignment_screen.dart';
import 'dashboard_home_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _allScreens = [
    const DashboardHomeScreen(),
    const AssetListScreen(),
    const _PlaceholderScreen(title: "Scan Asset"), // Placeholder for Scan
    const UserListScreen(),
    const BatchAssignmentScreen(),
  ];

  void _onItemTapped(int index, bool isGuest) {
    // Adjust index for scan button if guest (Scan is index 2 in full list, but guest list is shorter)
    // Full list: [Home, Assets, Scan, Users, Batch]
    // Guest list: [Home, Assets, Scan]
    
    // If guest, index maps directly to 0, 1, 2.
    // If not guest, index maps directly to 0, 1, 2, 3, 4.
    
    // Scan button logic
    if (index == 2) {
      // Mock Scan Action
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scanner Mock: Camera would open here')),
      );
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }



  @override
  Widget build(BuildContext context) {
    // Listen for logout
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next is AuthInitial) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    });

    final authState = ref.watch(authControllerProvider);
    final isGuest = authState is AuthAuthenticated && authState.user.role == UserRole.guest;

    final currentScreens = isGuest 
        ? _allScreens.sublist(0, 3) // Home, Assets, Scan
        : _allScreens;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: currentScreens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => _onItemTapped(index, isGuest),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFE53935), // Red accent
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              label: 'Assets',
            ),
            const BottomNavigationBarItem(
              icon: _ScanButtonIcon(),
              label: '', // Empty label for the center button
            ),
            if (!isGuest) ...[
              const BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                label: 'Users',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.playlist_add_check),
                label: 'Batch Assign',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScanButtonIcon extends StatelessWidget {
  const _ScanButtonIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE53935),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 24),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text("$title Screen Placeholder")),
    );
  }
}
