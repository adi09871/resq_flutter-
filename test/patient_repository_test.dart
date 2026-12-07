import 'package:flutter_test/flutter_test.dart';
import 'package:resq_flutter/features/patient/data/patient_repository.dart';

void main() {
  test('patient QR contains only a patient ID and parses back to its UID', () {
    const uid = 'patient-Ab_123';

    final payload = PatientRepository.qrPayloadForUid(uid);

    expect(payload, 'RESQ:patient:$uid');
    expect(PatientRepository.uidFromQrPayload(payload), uid);
  });

  test('patient lookup accepts either the display ID or QR payload', () {
    const uid = 'patient-Ab_123';

    expect(PatientRepository.uidFromLookup(' PT-$uid '), uid);
    expect(
      PatientRepository.uidFromLookup('RESQ:patient:$uid'),
      uid,
    );
    expect(
      PatientRepository.uidFromLookup(' resq:patient:PT-$uid '),
      uid,
    );
    expect(PatientRepository.uidFromLookup('not a patient id'), isNull);
  });
}
