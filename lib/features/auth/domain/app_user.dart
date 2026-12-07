enum AppRole { patient, responder }

enum ResponderStatus { pending, approved, rejected }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.phoneNumber,
    this.role = AppRole.patient,
    this.responderId,
    this.responderStatus,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? phoneNumber;
  final AppRole role;
  final String? responderId;
  final ResponderStatus? responderStatus;

  bool get isApprovedResponder =>
      role == AppRole.responder && responderStatus == ResponderStatus.approved;
}
