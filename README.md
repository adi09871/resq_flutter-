# ResQ

ResQ provides public medical QR profiles and an approval-gated responder portal.

## Firestore data model

- `users/{uid}`: public account name, phone, email, and `role: patient`.
- `medicalProfiles/{uid}`: patient ID, blood group, allergies, insurance, emergency contacts, and notes.
- `responders/{uid}`: responder ID, contact details, license/employee ID, facility, and approval status.

Passwords are managed by Firebase Authentication and are never written to Firestore. A patient QR contains only `RESQ:patient:<uid>`; approved responders use that ID to request the protected medical profile.

## Responder approval

Responder applications are created with `status: pending`. The displayed ID is `RSP-<Firebase Auth UID>`; the matching Firestore document is `responders/{uid}` (without the `RSP-` prefix). To approve an application, an administrator must verify the credentials and change that document's `status` field to `approved` in the Firebase console. Set it to `rejected` to deny access. Applicants cannot change their own status. The app allows patient lookup and scanning only after approval.

## Deploy Firestore rules

The rules in `firestore.rules` restrict medical-profile reads to the patient and approved responders. Before using real patient data, deploy the rules to the Firebase project:

```shell
firebase deploy --only firestore:rules --project <firebase-project-id>
```

Select the Firebase project that matches the app's native Firebase configuration. The rules must be deployed before testing account creation, profile saving, or responder approval.
