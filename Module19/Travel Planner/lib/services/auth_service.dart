import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/user_model.dart';

class AuthService {
  final fb.FirebaseAuth _firebaseAuth = fb.FirebaseAuth.instance;

  // Stream of auth changes
  Stream<AppUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((fbUser) {
      if (fbUser == null) return null;
      return AppUser(
        uid: fbUser.uid,
        email: fbUser.email ?? 'guest@travelplanner.app',
        displayName: fbUser.displayName ?? (fbUser.isAnonymous ? 'Guest Traveler' : 'Traveler'),
        photoUrl: fbUser.photoURL,
        isAnonymous: fbUser.isAnonymous,
      );
    });
  }

  // Get current user synchronously
  AppUser? get currentUser {
    final fbUser = _firebaseAuth.currentUser;
    if (fbUser == null) return null;
    return AppUser(
      uid: fbUser.uid,
      email: fbUser.email ?? 'guest@travelplanner.app',
      displayName: fbUser.displayName ?? (fbUser.isAnonymous ? 'Guest Traveler' : 'Traveler'),
      photoUrl: fbUser.photoURL,
      isAnonymous: fbUser.isAnonymous,
    );
  }

  // Sign in with Email and Password
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    return AppUser(
      uid: user.uid,
      email: user.email ?? email,
      displayName: user.displayName ?? 'Traveler',
      photoUrl: user.photoURL,
      isAnonymous: false,
    );
  }

  // Register with Email and Password
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(displayName);
    return AppUser(
      uid: user.uid,
      email: user.email ?? email,
      displayName: displayName,
      photoUrl: user.photoURL,
      isAnonymous: false,
    );
  }

  // Guest / Anonymous Sign In
  Future<AppUser> signInAnonymously() async {
    final credential = await _firebaseAuth.signInAnonymously();
    final user = credential.user!;
    return AppUser(
      uid: user.uid,
      email: 'guest_${user.uid.substring(0, 6)}@travelplanner.app',
      displayName: 'Guest Traveler',
      isAnonymous: true,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
