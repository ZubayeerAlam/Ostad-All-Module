import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authService) {
    _initUser();
  }

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _initUser() {
    _user = _authService.currentUser;
    _authService.authStateChanges.listen((u) {
      _user = u;
      notifyListeners();
    });
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll(RegExp(r'\[.*?\]'), '').trim());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> registerWithEmail(String email, String password, String name) async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: name,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll(RegExp(r'\[.*?\]'), '').trim());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInAsGuest() async {
    _setLoading(true);
    _setError(null);
    try {
      _user = await _authService.signInAnonymously();
      _setLoading(false);
      return true;
    } catch (e) {
      // If Firebase Auth isn't active or fails, fall back to offline guest session
      _user = AppUser(
        uid: 'guest_${DateTime.now().millisecondsSinceEpoch}',
        email: 'guest@travelplanner.app',
        displayName: 'Guest Traveler',
        isAnonymous: true,
      );
      _setLoading(false);
      return true;
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
    } catch (_) {}
    _user = null;
    _setLoading(false);
  }
}
