import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/patient/data/patient_repository.dart';
import '../shared/widgets.dart';

class MedicalDetailsScreen extends StatefulWidget {
  const MedicalDetailsScreen({super.key});

  @override
  State<MedicalDetailsScreen> createState() => _MedicalDetailsScreenState();
}

class _MedicalDetailsScreenState extends State<MedicalDetailsScreen> {
  final _nameController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _insuranceController = TextEditingController();
  final _policyController = TextEditingController();
  final _contact1Controller = TextEditingController();
  final _contact2Controller = TextEditingController();
  final _notesController = TextEditingController();
  bool _isSaving = false;
  bool _isLoadingProfile = false;
  bool _hasExistingProfile = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthController>().user;
    _nameController.text = user?.displayName ?? '';
    if (user != null) {
      _isLoadingProfile = true;
      unawaited(_loadExistingProfile(user.uid));
    }
  }

  Future<void> _loadExistingProfile(String uid) async {
    try {
      final profile =
          await context.read<PatientRepository>().findByPatientId(uid);
      if (!mounted || profile == null) return;
      _nameController.text = profile.fullName;
      _bloodGroupController.text = profile.bloodGroup;
      _allergiesController.text = profile.allergies;
      _insuranceController.text = profile.insuranceProvider;
      _policyController.text = profile.policyNumber;
      _contact1Controller.text = profile.emergencyContact1;
      _contact2Controller.text = profile.emergencyContact2;
      _notesController.text = profile.medicalNotes;
      setState(() => _hasExistingProfile = true);
    } on FirebaseException catch (error) {
      if (mounted) {
        setState(
          () => _loadError =
              error.message ?? 'Could not load your saved medical profile.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingProfile = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bloodGroupController.dispose();
    _allergiesController.dispose();
    _insuranceController.dispose();
    _policyController.dispose();
    _contact1Controller.dispose();
    _contact2Controller.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty ||
        _bloodGroupController.text.trim().isEmpty ||
        _contact1Controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all required fields.')),
      );
      return;
    }

    final user = context.read<AuthController>().user;
    if (user == null || user.role != AppRole.patient) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to save your medical profile.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<PatientRepository>().saveMedicalProfile(
            uid: user.uid,
            fullName: _nameController.text,
            bloodGroup: _bloodGroupController.text,
            allergies: _allergiesController.text,
            insuranceProvider: _insuranceController.text,
            policyNumber: _policyController.text,
            emergencyContact1: _contact1Controller.text,
            emergencyContact2: _contact2Controller.text,
            medicalNotes: _notesController.text,
          );
      if (mounted) context.go(RouteNames.qrHome);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(error.message ?? 'Could not save your medical profile.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please complete your medical profile first.'),
            ),
          );
        }
      },
      child: PatientScaffold(
        title: 'Your medical profile',
        child: FormCard(
          title:
              _hasExistingProfile ? 'Update your details' : 'Emergency details',
          subtitle: _hasExistingProfile
              ? 'Keep your emergency information up to date.'
              : 'Add the information responders may need in an emergency.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingProfile) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 14),
              ],
              if (_loadError != null) ...[
                Text(
                  _loadError!,
                  style: const TextStyle(color: AppColors.primaryRed),
                ),
                const SizedBox(height: 14),
              ],
              const SectionLabel('Basic information'),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Full name *',
                hint: 'Required',
                controller: _nameController,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Blood group *',
                hint: 'e.g. O+, A-',
                controller: _bloodGroupController,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Allergies',
                hint: 'List known allergies',
                maxLines: 2,
                controller: _allergiesController,
              ),
              const SizedBox(height: 22),
              const SectionLabel('Insurance (optional)'),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Insurance provider',
                hint: 'Provider name',
                controller: _insuranceController,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Policy number',
                hint: 'Policy number',
                controller: _policyController,
              ),
              const SizedBox(height: 22),
              const SectionLabel('Emergency contacts'),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Emergency contact 1 *',
                hint: 'Phone number',
                keyboardType: TextInputType.phone,
                controller: _contact1Controller,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Emergency contact 2',
                hint: 'Phone number',
                keyboardType: TextInputType.phone,
                controller: _contact2Controller,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Medical notes',
                hint: 'Other important information',
                maxLines: 3,
                controller: _notesController,
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: _isSaving
                    ? 'Saving profile...'
                    : _hasExistingProfile
                        ? 'Update medical profile'
                        : 'Save & generate QR',
                onPressed: _isSaving || _isLoadingProfile ? null : _saveProfile,
              ),
              const SizedBox(height: 9),
              const Text(
                'Only verified responders can view emergency details.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
