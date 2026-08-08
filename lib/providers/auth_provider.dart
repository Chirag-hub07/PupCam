import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _error;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> initialize() async {
    _isLoggedIn = FirebaseAuth.instance.currentUser != null;
    _authService.authStateChanges.listen((user) {
      final nextState = user != null;
      if (nextState != _isLoggedIn) {
        _isLoggedIn = nextState;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      _error = 'Please fill in all fields.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithEmail(email, password);
      if (userCredential.user != null) {
        await _authService.updateLastLogin(userCredential.user!.uid);
        _isLoggedIn = true;
      }
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e);
    } catch (_) {
      _error = 'Unable to sign in. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    required String vehicleName,
    required String vehicleNumber,
  }) async {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        password.isEmpty ||
        vehicleName.trim().isEmpty ||
        vehicleNumber.trim().isEmpty) {
      _error = 'Please complete all fields.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.createUserWithEmail(email, password);
      final uid = credential.user?.uid;

      if (uid == null) {
        throw FirebaseAuthException(
          code: 'user-not-created',
          message: 'The account could not be created.',
        );
      }

      await _authService.saveUserProfile(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        vehicleName: vehicleName.trim(),
        vehicleNumber: vehicleNumber.trim(),
      );
      _isLoggedIn = true;
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e);
    } catch (_) {
      _error = 'Unable to create your account right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loginWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithGoogle();
      final user = credential.user;

      if (user != null) {
        await _authService.saveUserProfile(
          uid: user.uid,
          name: user.displayName ?? 'AeroFleet Driver',
          email: user.email ?? '',
        );
        await _authService.updateLastLogin(user.uid);
      }
      _isLoggedIn = true;
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e);
    } catch (_) {
      _error = 'Google sign-in was cancelled or unavailable.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    if (email.trim().isEmpty) {
      _error = 'Please enter your email address.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.resetPassword(email);
      _error = 'Password reset link sent!';
    } on FirebaseAuthException catch (e) {
      _error = _mapAuthError(e);
    } catch (_) {
      _error = 'Unable to send reset email.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signOut();
      _isLoggedIn = false;
    } catch (_) {
      _error = 'Unable to sign out at the moment.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'sign_in_cancelled':
        return 'Google sign-in was cancelled.';
      case 'network-request-failed':
        return 'Network error. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
