import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  double? _swipeStartX;
  double _swipeDistance = 0;

  void _onHorizontalDragStart(DragStartDetails details) {
    _swipeStartX = details.localPosition.dx;
    _swipeDistance = 0;
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    _swipeDistance += details.primaryDelta ?? 0;
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final startedAtLeftEdge = (_swipeStartX ?? double.infinity) <= 32;
    final swipedRight =
        _swipeDistance >= 72 || (details.primaryVelocity ?? 0) >= 600;
    _swipeStartX = null;
    _swipeDistance = 0;

    if (startedAtLeftEdge && swipedRight) {
      context.go(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _onHorizontalDragStart,
      onHorizontalDragUpdate: _onHorizontalDragUpdate,
      onHorizontalDragEnd: _onHorizontalDragEnd,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8F8),
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF0F0), Color(0xFFFFFCFC)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: const _RoleSelectionBar(),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Column(
                          children: [
                            const _RoleSelectionHeading(),
                            const SizedBox(height: 22),
                            _RoleCard(
                              title: 'Public User',
                              label: 'CITIZEN / PATIENT',
                              description:
                                  'Add blood type, critical allergies, and '
                                  'emergency contacts to create a scannable '
                                  'Medical QR pass.',
                              icon: Icons.person_outline,
                              trailingIcon: Icons.qr_code_2,
                              accent: const Color(0xFF2463EB),
                              tint: const Color(0xFFF0F6FF),
                              tags: const [
                                'Blood Group',
                                'Allergy Alerts',
                                'SOS Contacts',
                                'Wallet QR',
                              ],
                              buttonLabel: 'Continue as Public User',
                              onPressed: () => context.go(RouteNames.login),
                            ),
                            const SizedBox(height: 14),
                            _RoleCard(
                              title: 'Authorized Responder',
                              label: 'VERIFIED EMS / MD',
                              description:
                                  'Sign in with your Responder ID to scan '
                                  'patient QR codes and assist during '
                                  'emergencies.',
                              icon: Icons.shield_outlined,
                              trailingIcon: Icons.center_focus_weak,
                              accent: AppColors.responderGreen,
                              tint: const Color(0xFFF0FFF6),
                              tags: const [
                                'License Verified',
                                'Instant Triage',
                                '1-Tap Family Call',
                              ],
                              buttonLabel: 'Continue as Responder',
                              onPressed: () =>
                                  context.go(RouteNames.responderLogin),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSelectionBar extends StatelessWidget {
  const _RoleSelectionBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton.icon(
          onPressed: () => context.go(RouteNames.login),
          icon: const Icon(Icons.arrow_back, size: 16),
          label: const Text('Back to Login'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            backgroundColor: Colors.white.withValues(alpha: .9),
            side: const BorderSide(color: Color(0xFFE9E9ED)),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            visualDensity: VisualDensity.compact,
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Text(
          '2 PORTALS',
          style: TextStyle(
            color: AppColors.mutedText,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _RoleSelectionHeading extends StatelessWidget {
  const _RoleSelectionHeading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF6469), AppColors.primaryRed],
            ),
            borderRadius: BorderRadius.circular(19),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryRed.withValues(alpha: .2),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(
            Icons.health_and_safety_outlined,
            color: Colors.white,
            size: 36,
          ),
        ),
        const SizedBox(height: 9),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'ResQ',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(width: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD1D1)),
              ),
              child: const Text(
                'CHOOSE ROLE',
                style: TextStyle(
                  color: AppColors.primaryRed,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .6,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'Choose the experience that fits you',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.mutedText,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.label,
    required this.description,
    required this.icon,
    required this.trailingIcon,
    required this.accent,
    required this.tint,
    required this.tags,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String label;
  final String description;
  final IconData icon;
  final IconData trailingIcon;
  final Color accent;
  final Color tint;
  final List<String> tags;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: .24), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF252A35).withValues(alpha: .045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: accent,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(trailingIcon, color: accent, size: 19),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            description,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 12.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onPressed,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(buttonLabel),
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
