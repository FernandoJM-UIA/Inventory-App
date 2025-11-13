import 'package:flutter/material.dart';
import '../state/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Keeping the controllers here for when you re-enable login
  final TextEditingController _emailController = TextEditingController(text: 'admin@ims.com');
  final TextEditingController _passwordController = TextEditingController(text: '123456');

  void _signInMock(BuildContext context, String email) {
    final appState = ChangeNotifierProvider.of(context, listen: false);
    appState.setError('');

    if (!email.contains('@ims.com')) {
      appState.setError('Please use a mock email like admin@ims.com or user@ims.com.');
      return;
    }

    String mockUid = email.contains('admin') ? 'mock-admin-uid' : 'mock-user-uid';
    String mockRole = email.contains('admin') ? 'admin' : 'user';
    String fullName = email.contains('admin') ? 'Administrator Account' : 'Staff Member';
    String employeeId = mockUid.contains('admin') ? 'ADM-001' : 'STA-001';

    appState.simulateLogin(mockUid, mockRole, fullName, employeeId);
  }

  @override
  Widget build(BuildContext context) {
    // NOTE: This screen is currently bypassed in app.dart for prototyping.
    final appState = ChangeNotifierProvider.of(context);
    final isDark = appState.themeMode == ThemeMode.dark;

    return Scaffold(
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width > 600 ? 400 : double.infinity,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(isDark ? Icons.wb_sunny : Icons.nightlight_round, color: Theme.of(context).colorScheme.primary),
                  onPressed: () {
                    appState.toggleTheme(!isDark);
                  },
                ),
              ),
              Text(
                'IMS Login (Bypassed)',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => _signInMock(context, 'admin@ims.com'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: const Text('Simulate Admin Login', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 16),
              const Text('Login is currently bypassed for faster development.', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}