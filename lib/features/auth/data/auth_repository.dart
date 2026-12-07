import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/app_user.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _resolveUser(user);
    });
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'no-user');
    return _resolveUser(user);
  }

  Future<AppUser> createAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'no-user');

    try {
      await user.updateDisplayName(fullName.trim());
      await _firestore.collection('users').doc(user.uid).set({
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'email': email.trim(),
        'role': 'patient',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error, stackTrace) {
      await _removeAccountAfterProfileFailure(user);
      Error.throwWithStackTrace(error, stackTrace);
    }

    return AppUser(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
    );
  }

  Future<AppUser> createResponderAccount({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required String licenseNumber,
    required String facilityName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'no-user');

    final responderId = 'RSP-${user.uid}';
    try {
      await user.updateDisplayName(fullName.trim());
      await _firestore.collection('responders').doc(user.uid).set({
        'responderId': responderId,
        'fullName': fullName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'email': email.trim(),
        'licenseNumber': licenseNumber.trim(),
        'facilityName': facilityName.trim(),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error, stackTrace) {
      await _removeAccountAfterProfileFailure(user);
      Error.throwWithStackTrace(error, stackTrace);
    }

    return AppUser(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: fullName.trim(),
      phoneNumber: phoneNumber.trim(),
      role: AppRole.responder,
      responderId: responderId,
      responderStatus: ResponderStatus.pending,
    );
  }

  Future<AppUser> currentUserProfile() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    return _resolveUser(user);
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _firebaseAuth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  Future<void> _removeAccountAfterProfileFailure(User user) async {
    try {
      await user.delete();
    } on FirebaseException catch (error) {
      throw FirebaseAuthException(
        code: 'account-setup-failed',
        message:
            'Account setup failed and cleanup did not complete. Contact support. ${error.message ?? ''}',
      );
    }
  }

  Future<AppUser> _resolveUser(User user) async {
    final patientDocument =
        await _firestore.collection('users').doc(user.uid).get();
    if (patientDocument.exists) {
      final data = patientDocument.data();
      if (data?['role'] != 'patient') {
        throw FirebaseAuthException(code: 'invalid-account-profile');
      }
      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        displayName: data?['fullName'] as String? ?? user.displayName,
        phoneNumber: data?['phoneNumber'] as String?,
      );
    }

    final responderDocument =
        await _firestore.collection('responders').doc(user.uid).get();
    final data = responderDocument.data();
    if (data == null) {
      await _firebaseAuth.signOut();
      throw FirebaseAuthException(code: 'account-profile-missing');
    }

    final status = switch (data['status']) {
      'approved' => ResponderStatus.approved,
      'rejected' => ResponderStatus.rejected,
      'pending' => ResponderStatus.pending,
      _ => throw FirebaseAuthException(code: 'invalid-account-profile'),
    };

    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: data['fullName'] as String? ?? user.displayName,
      phoneNumber: data['phoneNumber'] as String?,
      role: AppRole.responder,
      responderId: data['responderId'] as String?,
      responderStatus: status,
    );
  }
}
