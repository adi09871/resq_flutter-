import 'package:go_router/go_router.dart';

import '../core/constants/route_names.dart';
import '../views/auth/create_account_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/role_selection_screen.dart';
import '../views/patient/medical_details_screen.dart';
import '../views/patient/qr_page_screen.dart';
import '../views/patient/upload_report_screen.dart';
import '../views/patient/vitals_tracker_screen.dart';
import '../views/responder/qr_scanner_screen.dart';
import '../views/responder/responder_home_screen.dart';
import '../views/responder/responder_login_screen.dart';
import '../views/responder/responder_pending_screen.dart';
import '../views/responder/responder_signup_screen.dart';
import '../views/responder/patient_profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: RouteNames.roleSelection,
  routes: [
    GoRoute(
      path: RouteNames.roleSelection,
      builder: (context, state) => const RoleSelectionScreen(),
    ),
    GoRoute(
      path: RouteNames.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: RouteNames.signup,
      builder: (context, state) => const CreateAccountScreen(),
    ),
    GoRoute(
      path: RouteNames.medicalDetails,
      builder: (context, state) => const MedicalDetailsScreen(),
    ),
    GoRoute(
      path: RouteNames.qrHome,
      builder: (context, state) => const QrPageScreen(),
    ),
    GoRoute(
      path: RouteNames.uploadReport,
      builder: (context, state) => const UploadReportScreen(),
    ),
    GoRoute(
      path: RouteNames.vitalsTracker,
      builder: (context, state) => const VitalsTrackerScreen(),
    ),
    GoRoute(
      path: RouteNames.responderLogin,
      builder: (context, state) => const ResponderLoginScreen(),
    ),
    GoRoute(
      path: RouteNames.responderSignup,
      builder: (context, state) => const ResponderSignupScreen(),
    ),
    GoRoute(
      path: RouteNames.responderPending,
      builder: (context, state) => const ResponderPendingScreen(),
    ),
    GoRoute(
      path: RouteNames.responderHome,
      builder: (context, state) => const ResponderHomeScreen(),
    ),
    GoRoute(
      path: '${RouteNames.patientLookup}/:patientId',
      builder: (context, state) => PatientProfileScreen(
        patientId: state.pathParameters['patientId']!,
      ),
    ),
    GoRoute(
      path: RouteNames.qrScanner,
      builder: (context, state) => const QrScannerScreen(),
    ),
  ],
);
