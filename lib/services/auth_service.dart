import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/data_models.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _isFirebaseAvailable = false;
  FirebaseAuth? _firebaseAuth;
  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  // --- Initialise ---
  Future<void> init() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firebaseAuth = FirebaseAuth.instance;
        _isFirebaseAvailable = true;
        // Restore session from Firebase
        final fbUser = _firebaseAuth!.currentUser;
        if (fbUser != null) {
          _currentUser = UserProfile(
            uid: fbUser.uid,
            displayName: fbUser.displayName ?? 'Pilgrim',
            email: fbUser.email ?? '',
          );
        }
      }
    } catch (_) {
      _isFirebaseAvailable = false;
    }

    if (!_isFirebaseAvailable) {
      // Restore session from SharedPreferences (mock mode)
      await _restoreMockSession();
    }
  }

  // --- Sign Up ---
  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
    String pilgrimage = 'Umrah',
    String nationality = '',
    String groupCode = '',
  }) async {
    if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
      return AuthResult.error('Please fill in all required fields.');
    }
    if (password.length < 6) {
      return AuthResult.error('Password must be at least 6 characters.');
    }
    if (!email.contains('@')) {
      return AuthResult.error('Please enter a valid email address.');
    }

    try {
      if (_isFirebaseAvailable) {
        // Firebase sign up
        final credential = await _firebaseAuth!.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await credential.user?.updateDisplayName(displayName);
        _currentUser = UserProfile(
          uid: credential.user!.uid,
          displayName: displayName,
          email: email,
          pilgrimage: pilgrimage,
          nationality: nationality,
          groupCode: groupCode,
        );
        await _saveMockSession(_currentUser!);
        notifyListeners();
        return AuthResult.success(_currentUser!);
      } else {
        // Mock sign up
        final prefs = await SharedPreferences.getInstance();
        final usersJson = prefs.getString('mock_users') ?? '{}';
        final users = Map<String, dynamic>.from(jsonDecode(usersJson));

        if (users.containsKey(email)) {
          return AuthResult.error('An account with this email already exists.');
        }

        final uid = 'mock_${DateTime.now().millisecondsSinceEpoch}';
        final hashedPassword = _hashPassword(password);

        users[email] = {
          'password': hashedPassword,
          'profile': UserProfile(
            uid: uid,
            displayName: displayName,
            email: email,
            pilgrimage: pilgrimage,
            nationality: nationality,
            groupCode: groupCode,
          ).toMap(),
        };

        await prefs.setString('mock_users', jsonEncode(users));
        _currentUser = UserProfile.fromMap(users[email]['profile']);
        await _saveMockSession(_currentUser!);
        notifyListeners();
        return AuthResult.success(_currentUser!);
      }
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_firebaseErrorMessage(e.code));
    } catch (e) {
      return AuthResult.error('Something went wrong. Please try again.');
    }
  }

  // --- Sign In ---
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return AuthResult.error('Please enter your email and password.');
    }

    try {
      if (_isFirebaseAvailable) {
        final credential = await _firebaseAuth!.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        _currentUser = UserProfile(
          uid: credential.user!.uid,
          displayName: credential.user!.displayName ?? 'Pilgrim',
          email: email,
        );
        await _saveMockSession(_currentUser!);
        notifyListeners();
        return AuthResult.success(_currentUser!);
      } else {
        // Mock sign in
        final prefs = await SharedPreferences.getInstance();
        final usersJson = prefs.getString('mock_users') ?? '{}';
        final users = Map<String, dynamic>.from(jsonDecode(usersJson));

        if (!users.containsKey(email)) {
          return AuthResult.error('No account found with this email.');
        }

        final stored = users[email] as Map<String, dynamic>;
        final hashedInput = _hashPassword(password);

        if (stored['password'] != hashedInput) {
          return AuthResult.error('Incorrect password. Please try again.');
        }

        _currentUser = UserProfile.fromMap(stored['profile'] as Map<String, dynamic>);
        await _saveMockSession(_currentUser!);
        notifyListeners();
        return AuthResult.success(_currentUser!);
      }
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_firebaseErrorMessage(e.code));
    } catch (e) {
      return AuthResult.error('Something went wrong. Please try again.');
    }
  }

  // --- Sign Out ---
  Future<void> signOut() async {
    try {
      if (_isFirebaseAvailable) {
        await _firebaseAuth!.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('mock_session');
      _currentUser = null;
      notifyListeners();
    } catch (_) {
      _currentUser = null;
      notifyListeners();
    }
  }

  // --- Update Profile ---
  Future<void> updateProfile(UserProfile updated) async {
    _currentUser = updated;
    await _saveMockSession(updated);
    notifyListeners();

    if (_isFirebaseAvailable) {
      try {
        await _firebaseAuth!.currentUser?.updateDisplayName(updated.displayName);
      } catch (_) {}
    }

    // Persist updated profile in mock_users store too
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('mock_users') ?? '{}';
      final users = Map<String, dynamic>.from(jsonDecode(usersJson));
      if (users.containsKey(updated.email)) {
        users[updated.email]['profile'] = updated.toMap();
        await prefs.setString('mock_users', jsonEncode(users));
      }
    } catch (_) {}
  }

  // --- Reset Password ---
  Future<AuthResult> sendPasswordReset(String email) async {
    if (email.isEmpty || !email.contains('@')) {
      return AuthResult.error('Please enter a valid email address.');
    }
    try {
      if (_isFirebaseAvailable) {
        await _firebaseAuth!.sendPasswordResetEmail(email: email);
        return AuthResult.success(null);
      } else {
        // Mock: just confirm
        return AuthResult.success(null);
      }
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_firebaseErrorMessage(e.code));
    } catch (_) {
      return AuthResult.error('Could not send reset email. Try again.');
    }
  }

  // --- Private helpers ---
  String _hashPassword(String password) {
    final bytes = utf8.encode(password + 'rafiq_salt_2024');
    return sha256.convert(bytes).toString();
  }

  Future<void> _saveMockSession(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_session', jsonEncode(profile.toMap()));
    } catch (_) {}
  }

  Future<void> _restoreMockSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionJson = prefs.getString('mock_session');
      if (sessionJson != null) {
        _currentUser = UserProfile.fromMap(jsonDecode(sessionJson));
      }
    } catch (_) {}
  }

  String _firebaseErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

class AuthResult {
  final bool success;
  final String? errorMessage;
  final UserProfile? user;

  AuthResult._({required this.success, this.errorMessage, this.user});

  factory AuthResult.success(UserProfile? user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.error(String message) =>
      AuthResult._(success: false, errorMessage: message);
}
