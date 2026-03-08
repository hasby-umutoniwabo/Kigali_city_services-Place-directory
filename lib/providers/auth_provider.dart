import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, emailUnverified }

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  User? _firebaseUser;
  UserModel? _userModel;
  String? _error;
  bool _loading = false;

  AuthStatus get status => _status;
  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  String? get error => _error;
  bool get loading => _loading;

  AuthProvider() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user != null) {
      await user.reload();
      _firebaseUser = _authService.currentUser;
    } else {
      _firebaseUser = null;
    }

    if (_firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
    } else if (!_firebaseUser!.emailVerified) {
      _status = AuthStatus.emailUnverified;
    } else {
      _status = AuthStatus.authenticated;
      _userModel = await _authService.getUserProfile(_firebaseUser!.uid);
    }
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.signUp(
          email: email, password: password, displayName: displayName);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      await _authService.signIn(email: email, password: password);
      // Let the authStateChanges stream handle navigation
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _mapError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _status = AuthStatus.unauthenticated;
    _firebaseUser = null;
    _userModel = null;
    notifyListeners();
  }

  Future<void> resendVerification() async {
    await _authService.resendVerificationEmail();
  }

  Future<void> refreshUser() async {
    try {
      await _firebaseUser?.reload();
      _firebaseUser = _authService.currentUser;
      if (_firebaseUser?.emailVerified == true) {
        _status = AuthStatus.authenticated;
        _userModel = await _authService.getUserProfile(_firebaseUser!.uid);
        notifyListeners();
      }
    } catch (e) {
      await _authService.signOut();
      _status = AuthStatus.unauthenticated;
      _firebaseUser = null;
      _userModel = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String _mapError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email already registered.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}