import 'package:flutter/material.dart';
import 'state/app_state.dart';
import 'screens/login_screen.dart'; // Currently bypassed
import 'screens/main_scaffold.dart';

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key});

  // Helper widget for showing a loading or error state outside the main app
  static Widget buildSplashScreen({String message = 'Loading...', bool showError = false}) {
    // This is called by main.dart's FirebaseInitializer before the main MaterialApp is built.
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!showError) const CircularProgressIndicator(),
              if (showError) Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 20),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: showError ? Colors.red : Colors.teal,
                  fontWeight: showError ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ChangeNotifierProvider.of(context);
    // NEW THEME: Red Accent (Firebrick Red)
    const Color primaryColor = Color.fromARGB(255, 178, 34, 34);

    // **TEMPORARY LOGIN BYPASS:** Force a mock login immediately if not logged in.
    if (appState.isAuthReady && !appState.isLoggedIn) {
      // Simulate admin login instantly to access the app
      appState.simulateLogin('temp-admin-bypass', 'admin', 'TEMP ADMIN ACCESS', 'T-000');
    }

    return MaterialApp(
      title: 'IMS: Inventory Manager',
      debugShowCheckedModeBanner: false,
      themeMode: appState.themeMode,

      // --- Light Theme Configuration ---
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.light(
          primary: primaryColor,
          secondary: Colors.redAccent,
          tertiary: primaryColor.withOpacity(0.1), // Used for backgrounds/selections
          error: const Color.fromARGB(255, 178, 34, 34),
          errorContainer: Colors.red.withOpacity(0.1), // For low stock alerts
        ),
        brightness: Brightness.light,
        cardTheme: CardTheme(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
      ),

      // --- Dark Theme Configuration ---
      darkTheme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.dark(
          primary: primaryColor,
          secondary: Colors.redAccent,
          background: const Color(0xFF121212),
          surface: const Color(0xFF1E1E1E),
          tertiary: primaryColor.withOpacity(0.2),
          error: Colors.redAccent,
          errorContainer: Colors.red.withOpacity(0.1),
        ),
        brightness: Brightness.dark,
        cardTheme: CardTheme(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
      ),

      // --- Home Routing ---
      home: appState.isAuthReady
          ? (appState.isLoggedIn ? const MainScaffold() : buildSplashScreen())
          : buildSplashScreen(),
    );
  }
}