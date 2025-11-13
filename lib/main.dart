import 'package:flutter/material.dart';
import 'state/app_state.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FirebaseInitializer());
}

// Widget to handle asynchronous Firebase initialization
class FirebaseInitializer extends StatefulWidget {
  const FirebaseInitializer({super.key});

  @override
  State<FirebaseInitializer> createState() => _FirebaseInitializerState();
}

class _FirebaseInitializerState extends State<FirebaseInitializer> {
  late AppState _appState;
  late Future<void> _initialization;

  @override
  void initState() {
    super.initState();
    _appState = AppState();
    _initialization = _appState.initializeFirebase();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialization,
      builder: (context, snapshot) {

        // Handle loading/error states by showing the SplashScreen wrapper
        if (snapshot.connectionState == ConnectionState.waiting || _appState.errorMessage.isNotEmpty) {
          final isWaiting = snapshot.connectionState == ConnectionState.waiting;
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            // Use the static helper method from InventoryApp (in app.dart)
            home: InventoryApp.buildSplashScreen(
              message: isWaiting
                  ? 'Initializing Inventory Manager...'
                  : 'Initialization Failed: ${_appState.errorMessage}',
              showError: snapshot.hasError || _appState.errorMessage.isNotEmpty,
            ),
          );
        }

        // Once initialized, provide the AppState to the rest of the app
        return ChangeNotifierProvider(
          appState: _appState,
          child: const InventoryApp(),
        );
      },
    );
  }
}