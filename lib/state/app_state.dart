import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import '../models/product.dart';
import '../models/user.dart';

// --- GLOBAL CONSTANTS
const String appId = 'inventory-manager-app';
const String __firebase_config = '{}';
const String __initial_auth_token = '';

// Global instances for Firebase services
late FirebaseFirestore db;
late FirebaseAuth auth;

// --- MOCK USER IMPLEMENTATION (STABLE) ---
class MockUser implements User {
  @override
  final String uid;

  MockUser({required this.uid});

  // --- MINIMAL IMPLEMENTATIONS NEEDED FOR APP STATE ---
  @override
  String get displayName => 'Mock User';
  @override
  String get email => '$uid@mock.com';
  @override
  bool get isAnonymous => true;
  @override
  Future<String> getIdToken([bool forceRefresh = false]) async => 'mock_token';
  @override
  UserMetadata get metadata => MockUserMetadata();

  // --- FULL STUBBING FOR COMPILER SATISFACTION ---
  @override
  bool get emailVerified => false;
  @override
  String? get phoneNumber => null;
  @override
  String? get photoURL => null;
  @override
  String get providerId => 'mock_provider';
  @override
  List<UserInfo> get providerData => [];
  @override
  MultiFactor get multiFactor => throw UnimplementedError();
  @override
  String? get tenantId => null;
  @override
  String? get refreshToken => null;
  @override
  Future<void> delete() async => {};
  @override
  Future<IdTokenResult> getIdTokenResult([bool forceRefresh = false]) async => throw UnimplementedError();
  @override
  Future<void> reload() async => {};
  @override
  Future<void> sendEmailVerification([ActionCodeSettings? settings]) async => {};
  @override
  Future<UserCredential> linkWithCredential(AuthCredential credential) async => throw UnimplementedError();
  @override
  Future<ConfirmationResult> linkWithPhoneNumber(String phoneNumber, [RecaptchaVerifier? verifier]) async => throw UnimplementedError();
  @override
  Future<UserCredential> linkWithProvider(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<UserCredential> linkWithPopup(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<UserCredential> reauthenticateWithCredential(AuthCredential credential) async => throw UnimplementedError();
  @override
  Future<UserCredential> reauthenticateWithProvider(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<UserCredential> reauthenticateWithPopup(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<void> updateDisplayName(String? displayName) async => {};
  @override
  Future<void> updateEmail(String email, [ActionCodeSettings? actionCodeSettings]) async => {};
  @override
  Future<void> updatePassword(String password) async => {};
  @override
  Future<void> updatePhoneNumber(PhoneAuthCredential credential) async => throw UnimplementedError();
  @override
  Future<void> updatePhotoURL(String? photoURL) async => {};
  @override
  Future<void> updateProfile({String? displayName, String? photoURL}) async => {};
  @override
  Future<User> unlink(String providerId) async => this;
  @override
  Future<void> linkWithRedirect(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<void> reauthenticateWithRedirect(AuthProvider provider) async => throw UnimplementedError();
  @override
  Future<void> verifyBeforeUpdateEmail(String email, [ActionCodeSettings? actionCodeSettings]) async => {};
  @override
  Future<void> updateProfileProvider({String? displayName, String? photoURL}) async => {};
}

// Minimal stub for UserMetadata
class MockUserMetadata implements UserMetadata {
  @override
  DateTime? get creationTime => DateTime.now();
  @override
  DateTime? get lastSignInTime => DateTime.now();
}

// --- APP STATE CLASS ---
class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  User? _currentUser;
  UserProfile? _userProfile;
  bool _isAuthReady = false;
  String _errorMessage = '';

  ThemeMode get themeMode => _themeMode;
  User? get currentUser => _currentUser;
  UserProfile? get userProfile => _userProfile;
  bool get isAuthReady => _isAuthReady;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  String get currentUserId => _currentUser?.uid ?? 'ID_UNKNOWN';

  void toggleTheme(bool isDarkMode) {
    _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setError(String message) {
    if (_errorMessage != message) {
      _errorMessage = message;
      notifyListeners();
    }
  }

  // MOCK LOGIN IMPLEMENTATION (Simulated Bypass)
  void simulateLogin(String uid, String role, String fullName, String employeeId) {
    _currentUser = MockUser(uid: uid);
    _userProfile = UserProfile(
      uid: uid,
      role: role,
      fullName: fullName,
      department: role == 'admin' ? 'Management' : 'Logistics',
      employeeId: employeeId,
    );
    _isAuthReady = true;
    notifyListeners();
    _seedInitialProducts(db);
  }

  void simulateLogout() {
    _currentUser = null;
    _userProfile = null;
    _isAuthReady = true;
    notifyListeners();
  }

  // --- FIREBASE INITIALIZATION ---
  Future<void> initializeFirebase() async {
    try {
      final firebaseConfigMap = jsonDecode(__firebase_config) as Map<String, dynamic>;

      // Mock Firebase Options for sandbox environment
      final FirebaseOptions firebaseOptions = FirebaseOptions(
        appId: firebaseConfigMap['appId'] ?? '1:1:web:1',
        apiKey: firebaseConfigMap['apiKey'] ?? 'mock-api-key',
        projectId: firebaseConfigMap['projectId'] ?? 'mock-project-id',
        storageBucket: firebaseConfigMap['storageBucket'] ?? 'mock-project-id.appspot.com',
        messagingSenderId: firebaseConfigMap['messagingSenderId'] ?? '1',
        authDomain: firebaseConfigMap['authDomain'] ?? 'mock-project-id.firebaseapp.com',
        databaseURL: firebaseConfigMap['databaseURL'] ?? 'https://mock-project-id.firebaseio.com',
      );

      await Firebase.initializeApp(options: firebaseOptions);
      db = FirebaseFirestore.instance;
      auth = FirebaseAuth.instance;

      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );

      _isAuthReady = true;
      notifyListeners();

    } catch (e) {
      setError('Firebase Init Error: $e');
      _isAuthReady = true;
      notifyListeners();
    }
  }

  // --- PRODUCT DATA SEEDING (FIXED SCOPE) ---
  Future<void> _seedInitialProducts(FirebaseFirestore dbInstance) async {
    if (dbInstance == null) return;

    final productsRef = dbInstance.collection('artifacts').doc(appId).collection('public').doc('data').collection('products');
    final docCount = await productsRef.limit(1).get().then((snap) => snap.docs.length);

    if (docCount == 0) {
      // Adding 3 initial products
      await productsRef.add(Product(
        id: '', productId: 'PRD-723', name: 'Ergonomic Office Chair', serialNumber: 'SN-723-2025-A',
        uiaNumber: 'UIA-45601', unitOfMeasure: 'unit', section: 'Stationary', currentStock: 15,
        minStockAlert: 5, location: 'W-A/S-2/L-1',
        customNotes: {'color': 'black', 'model': 'ErgoMax Pro'},
      ).toFirestore());

      await productsRef.add(Product(
        id: '', productId: 'PRD-911', name: 'Wireless Microphone System', serialNumber: 'SN-911-2025-X',
        uiaNumber: 'UIA-78902', unitOfMeasure: 'set', section: 'Audio/Video Equipment', currentStock: 2,
        minStockAlert: 5, location: 'W-B/S-3/L-2',
        customNotes: {'brand': 'AudioLink', 'channel': 'A'},
      ).toFirestore());

      await productsRef.add(Product(
        id: '', productId: 'PRD-105', name: 'A4 Printer Paper', serialNumber: 'SN-105-2025-Z',
        uiaNumber: 'UIA-10113', unitOfMeasure: 'ream', section: 'Stationary', currentStock: 250,
        minStockAlert: 50, location: 'Storage Closet',
        customNotes: {'weight': '80gsm', 'color': 'white'},
      ).toFirestore());
    }
  }
}

// Custom Provider for AppState
class ChangeNotifierProvider extends InheritedWidget {
  final AppState appState;

  const ChangeNotifierProvider({
    required this.appState,
    required super.child,
    super.key,
  });

  static AppState of(BuildContext context, {bool listen = true}) {
    final provider = listen
        ? context.dependOnInheritedWidgetOfExactType<ChangeNotifierProvider>()
        : context.findAncestorWidgetOfExactType<ChangeNotifierProvider>();
    return provider!.appState;
  }

  @override
  bool updateShouldNotify(ChangeNotifierProvider oldWidget) => appState != oldWidget.appState;
}