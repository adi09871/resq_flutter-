import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;
  AppUser? user;
  bool isLoading = false;
  String? errorMessage;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(() => _repository.signIn(email: email, password: password));
  }

  Future<bool> createAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    return _run(
      () => _repository.createAccount(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> createResponderAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required String licenseNumber,
    required String facilityName,
  }) {
    return _run(
      () => _repository.createResponderAccount(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
        licenseNumber: licenseNumber,
        facilityName: facilityName,
      ),
    );
  }

  Future<bool> refreshCurrentUser() {
    return _run(_repository.currentUserProfile);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    user = null;
    notifyListeners();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await _repository.sendPasswordResetEmail(email);
    } catch (error) {
      errorMessage = _message(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _run(Future<AppUser> Function() operation) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      user = await operation();
      return true;
    } catch (error) {
      errorMessage = _message(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _message(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'user-not-found':
        case 'invalid-credential':
          return 'Email or password is incorrect.';
        case 'wrong-password':
          return 'Password is incorrect.';
        case 'email-already-in-use':
          return 'An account already exists for this email.';
        case 'weak-password':
          return 'Password must contain at least 6 characters.';
        case 'network-request-failed':
          return 'Check your internet connection.';
        case 'account-profile-missing':
        case 'invalid-account-profile':
          return 'This account profile is incomplete. Contact support.';
        case 'no-current-user':
          return 'Please sign in again.';
        case 'account-setup-failed':
          return error.message ?? 'Account setup failed. Contact support.';
        default:
          return 'Authentication failed. Please try again.';
      }
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Your account does not have permission to access this data.';
        case 'unavailable':
          return 'The service is temporarily unavailable. Try again shortly.';
        default:
          return error.message ?? 'A Firebase service error occurred.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
