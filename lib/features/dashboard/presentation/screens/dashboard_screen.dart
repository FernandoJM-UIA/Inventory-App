import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inventory_ibero/features/assets/presentation/screens/asset_list_screen.dart';
import 'package:inventory_ibero/features/user_management/presentation/screens/user_list_screen.dart';
import '../../../../features/auth/presentation/screens/login_screen.dart';
import '../../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../features/auth/domain/entities/user.dart';

import 'package:inventory_ibero/features/assets/presentation/screens/asset_assignment_screen.dart';
import 'package:inventory_ibero/features/assets/presentation/screens/asset_form_screen.dart';
import 'package:inventory_ibero/features/assets/presentation/controllers/asset_controller.dart';
import 'package:inventory_ibero/features/assets/presentation/providers/asset_providers.dart';
import 'package:inventory_ibero/core/services/scanner_service.dart';
import 'dashboard_home_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;
  String? _scannedQuery;

  List<Widget> get _allScreens => [
    const DashboardHomeScreen(),
    AssetListScreen(key: ValueKey(_scannedQuery), initialSearchQuery: _scannedQuery),
    const _PlaceholderScreen(title: "Scan Asset"), // Placeholder for Scan
    const UserListScreen(),
    const AssetAssignmentScreen(),
  ];

  Future<void> _onItemTapped(int index, bool isGuest) async {
    // Scan button logic
    if (index == 2) {
      final code = await ScannerService().scanBarcode(context);
      if (code != null) {
        final assetState = ref.read(assetControllerProvider);
        bool assetExists = false;
        
        if (assetState is AssetLoaded) {
          assetExists = assetState.assets.any((a) => a.uiaNumber == code || a.serialNumber == code || a.id == code);
        }

        if (assetExists) {
          setState(() {
            _scannedQuery = code;
            _selectedIndex = 1; // Go to Assets tab
          });
        } else {
          if (mounted) {
            _showAssetNotFoundDialog(code);
          }
        }
      }
      return;
    }

    setState(() {
      _selectedIndex = index;
      // Clear scan query if navigating away from assets or just resetting
      if (index != 1) {
        _scannedQuery = null;
      }
    });
  }

  Future<void> _showAssetNotFoundDialog(String code) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Asset Not Found'),
          content: Text('No asset found with code "$code".\n\nWould you like to add a new asset with this UIA Number?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE53935)),
              child: const Text('Add Asset'),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AssetFormScreen(initialUiaNumber: code),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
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
                label: 'Assign',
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
