import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:resq_flutter/views/auth/role_selection_screen.dart';

void main() {
  testWidgets('public user choice opens public login', (tester) async {
    final router = _testRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Continue as Public User'));
    await tester.pumpAndSettle();

    expect(find.text('Public login destination'), findsOneWidget);
  });

  testWidgets('responder choice opens responder login', (tester) async {
    final router = _testRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.ensureVisible(find.text('Continue as Responder'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Responder'));
    await tester.pumpAndSettle();

    expect(find.text('Responder login destination'), findsOneWidget);
  });

  testWidgets('right-edge swipe opens public login', (tester) async {
    final router = _testRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.dragFrom(const Offset(8, 320), const Offset(120, 0));
    await tester.pumpAndSettle();

    expect(find.text('Public login destination'), findsOneWidget);
  });
}

GoRouter _testRouter() {
  return GoRouter(
    initialLocation: '/choose-role',
    routes: [
      GoRoute(
        path: '/choose-role',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) =>
            const Scaffold(body: Text('Public login destination')),
      ),
      GoRoute(
        path: '/responder-login',
        builder: (context, state) =>
            const Scaffold(body: Text('Responder login destination')),
      ),
    ],
  );
}
