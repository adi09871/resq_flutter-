import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalProfile {
  const MedicalProfile({
    required this.patientUid,
    required this.patientId,
    required this.fullName,
    required this.bloodGroup,
    required this.allergies,
    required this.insuranceProvider,
    required this.policyNumber,
    required this.emergencyContact1,
    required this.emergencyContact2,
    required this.medicalNotes,
  });

  final String patientUid;
  final String patientId;
  final String fullName;
  final String bloodGroup;
  final String allergies;
  final String insuranceProvider;
  final String policyNumber;
  final String emergencyContact1;
  final String emergencyContact2;
  final String medicalNotes;

  factory MedicalProfile.fromFirestore(
    String uid,
    Map<String, dynamic> data,
  ) {
    String value(String key) => data[key] as String? ?? '';

    return MedicalProfile(
      patientUid: uid,
      patientId: PatientRepository.patientIdForUid(uid),
      fullName: value('fullName'),
      bloodGroup: value('bloodGroup'),
      allergies: value('allergies'),
      insuranceProvider: value('insuranceProvider'),
      policyNumber: value('policyNumber'),
      emergencyContact1: value('emergencyContact1'),
      emergencyContact2: value('emergencyContact2'),
      medicalNotes: value('medicalNotes'),
    );
  }
}

class PatientRepository {
  PatientRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static String patientIdForUid(String uid) => 'PT-$uid';

  static String qrPayloadForUid(String uid) => 'RESQ:patient:$uid';

  static String? uidFromQrPayload(String payload) {
    const prefix = 'RESQ:PATIENT:';
    if (!payload.toUpperCase().startsWith(prefix)) return null;
    return uidFromPatientId(payload.substring(prefix.length));
  }

  static String? uidFromLookup(String input) {
    final value = input.trim();
    if (value.toUpperCase().startsWith('RESQ:PATIENT:')) {
      return uidFromQrPayload(value);
    }
    return uidFromPatientId(value);
  }

  Future<void> saveMedicalProfile({
    required String uid,
    required String fullName,
    required String bloodGroup,
    required String allergies,
    required String insuranceProvider,
    required String policyNumber,
    required String emergencyContact1,
    required String emergencyContact2,
    required String medicalNotes,
  }) async {
    await _firestore.collection('medicalProfiles').doc(uid).set({
      'patientId': uid,
      'fullName': fullName.trim(),
      'bloodGroup': bloodGroup.trim(),
      'allergies': allergies.trim(),
      'insuranceProvider': insuranceProvider.trim(),
      'policyNumber': policyNumber.trim(),
      'emergencyContact1': emergencyContact1.trim(),
      'emergencyContact2': emergencyContact2.trim(),
      'medicalNotes': medicalNotes.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<bool> hasMedicalProfile(String uid) async {
    final document =
        await _firestore.collection('medicalProfiles').doc(uid).get();
    return document.exists;
  }

  Future<MedicalProfile?> findByPatientId(String patientId) async {
    final uid = uidFromLookup(patientId);
    if (uid == null) {
      throw const FormatException('Enter a valid ResQ patient ID or QR value.');
    }

    final document =
        await _firestore.collection('medicalProfiles').doc(uid).get();
    final data = document.data();
    if (data == null) return null;
    return MedicalProfile.fromFirestore(uid, data);
  }

  static String? uidFromPatientId(String patientId) {
    final value = patientId.trim();
    final uid =
        value.toUpperCase().startsWith('PT-') ? value.substring(3) : value;
    if (!RegExp(r'^[A-Za-z0-9_-]{1,128}$').hasMatch(uid)) return null;
    return uid;
  }
}
