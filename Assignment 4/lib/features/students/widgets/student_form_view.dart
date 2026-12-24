import 'package:flutter/material.dart';

import '../../../core/constants/academic_constants.dart';
import '../../../core/theme/veritas_theme.dart';
import '../../../core/widgets/veritas_card.dart';
import '../../../data/models/student_record.dart';
import '../../../data/repositories/student_repository.dart';

class StudentFormData {
  const StudentFormData({
    required this.name,
    required this.rollNumber,
    required this.registrationNumber,
    required this.email,
    required this.phone,
    required this.department,
    required this.semester,
    this.gender,
    this.address,
    this.notes,
  });

  final String name;
  final String rollNumber;
  final String registrationNumber;
  final String email;
  final String phone;
  final String department;
  final int semester;
  final String? gender;
  final String? address;
  final String? notes;
}

class StudentFormView extends StatefulWidget {
  const StudentFormView({
    super.key,
    this.initialStudent,
    required this.submitLabel,
    required this.onSubmit,
  });

  final StudentRecord? initialStudent;
  final String submitLabel;
  final Future<void> Function(StudentFormData data) onSubmit;

  @override
  State<StudentFormView> createState() => _StudentFormViewState();
}

class _StudentFormViewState extends State<StudentFormView> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _rollController;
  late final TextEditingController _regController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;

  late String _selectedDepartment;
  late int _selectedSemester;
  String? _selectedGender;

  bool _submitting = false;
  String? _rollDuplicateError;
  String? _regDuplicateError;
  String? _formErrorBanner;

  @override
  void initState() {
    super.initState();
    final s = widget.initialStudent;
    _nameController = TextEditingController(text: s?.name ?? '');
    _rollController = TextEditingController(text: s?.rollNumber ?? '');
    _regController = TextEditingController(text: s?.registrationNumber ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _addressController = TextEditingController(text: s?.address ?? '');
    _notesController = TextEditingController(text: s?.notes ?? '');

    _selectedDepartment = s != null &&
            AcademicConstants.departments.contains(s.department)
        ? s.department
        : AcademicConstants.departments.first;
    _selectedSemester = s?.semester ?? 1;
    _selectedGender = s?.gender != null &&
            AcademicConstants.genderOptions.contains(s!.gender)
        ? s.gender
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _regController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() {
      _rollDuplicateError = null;
      _regDuplicateError = null;
      _formErrorBanner = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _submitting = true);
    try {
      await widget.onSubmit(
        StudentFormData(
          name: _nameController.text.trim(),
          rollNumber: _rollController.text.trim(),
          registrationNumber: _regController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          department: _selectedDepartment,
          semester: _selectedSemester,
          gender: _selectedGender,
          address: _addressController.text.trim(),
          notes: _notesController.text.trim(),
        ),
      );
    } on DuplicateStudentException catch (e) {
      if (!mounted) return;
      setState(() {
        _formErrorBanner = e.message;
        if (e.field == DuplicateField.rollNumber) {
          _rollDuplicateError = e.message;
        } else {
          _regDuplicateError = e.message;
        }
      });
    } on StudentValidationException catch (e) {
      if (!mounted) return;
      setState(() => _formErrorBanner = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _formErrorBanner = 'Unable to save student record: $e');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: <Widget>[
          if (_formErrorBanner != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: VeritasPalette.statusFailedBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: VeritasPalette.statusFailed.withOpacity(0.45),
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: VeritasPalette.statusFailed,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _formErrorBanner!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: VeritasPalette.statusFailed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Section 1: Academic Identity
          VeritasCard(
            accentBarColor: VeritasPalette.forestDeep,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Academic Identity',
                  subtitle: 'Official registrar identification fields',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('field_student_name'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    hintText: 'e.g., Ayesha Siddiqui',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    if (v.length < 2) {
                      return 'Enter full name (at least 2 characters)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('field_roll_number'),
                  controller: _rollController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) {
                    if (_rollDuplicateError != null) {
                      setState(() => _rollDuplicateError = null);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Roll Number *',
                    hintText: 'e.g., FA24-BCS-114',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    errorText: _rollDuplicateError,
                  ),
                  validator: (value) {
                    if ((value?.trim() ?? '').isEmpty) {
                      return 'Roll Number is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('field_registration_number'),
                  controller: _regController,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) {
                    if (_regDuplicateError != null) {
                      setState(() => _regDuplicateError = null);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Registration Number *',
                    hintText: 'e.g., CIIT/FA24-BCS-114/LHR',
                    prefixIcon: const Icon(Icons.confirmation_number_outlined),
                    errorText: _regDuplicateError,
                  ),
                  validator: (value) {
                    if ((value?.trim() ?? '').isEmpty) {
                      return 'Registration Number is required';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 2: Contact Details
          VeritasCard(
            accentBarColor: VeritasPalette.emeraldRich,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Contact Information',
                  subtitle: 'Verified institutional email and phone',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('field_email'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address *',
                    hintText: 'student@university.edu.pk',
                    prefixIcon: Icon(Icons.mail_outline_rounded),
                  ),
                  validator: (value) {
                    final v = value?.trim() ?? '';
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(v)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('field_phone'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number *',
                    hintText: '+92 300 1234567',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final digits =
                        (value ?? '').replaceAll(RegExp(r'[^0-9+]'), '');
                    if (digits.length < 7) {
                      return 'Enter a valid phone number (min 7 digits)';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 3: Program Placement
          VeritasCard(
            accentBarColor: VeritasPalette.goldBurnished,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Program Placement',
                  subtitle: 'Academic department and current semester',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: const Key('field_department'),
                  value: _selectedDepartment,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    prefixIcon: Icon(Icons.account_balance_outlined),
                  ),
                  items: AcademicConstants.departments
                      .map(
                        (dept) => DropdownMenuItem<String>(
                          value: dept,
                          child: Text(dept),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedDepartment = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Semester *',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AcademicConstants.semesters.map((sem) {
                    final selected = _selectedSemester == sem;
                    return ChoiceChip(
                      key: Key('chip_semester_$sem'),
                      label: Text('Sem $sem'),
                      selected: selected,
                      selectedColor: VeritasPalette.forestDeep,
                      backgroundColor: VeritasPalette.ivoryWarm,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: selected
                            ? Colors.white
                            : VeritasPalette.inkPrimary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: VeritasTheme.tabularFigures,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedSemester = sem);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 4: Optional Profile Details
          VeritasCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const VeritasSectionHeader(
                  title: 'Additional Profile (Optional)',
                  subtitle: 'Supplementary registrar documentation',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  key: const Key('field_gender'),
                  value: _selectedGender,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc_outlined),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Not specified'),
                    ),
                    ...AcademicConstants.genderOptions.map(
                      (g) => DropdownMenuItem<String?>(
                        value: g,
                        child: Text(g),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _selectedGender = value),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('field_address'),
                  controller: _addressController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Residential Address',
                    hintText: 'House, Street, City',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('field_notes'),
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Registrar Notes',
                    hintText: 'Scholarship status, advisor notes, transfer credits...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  key: const Key('btn_cancel_student_form'),
                  onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  key: const Key('btn_save_student_form'),
                  onPressed: _submitting ? null : _handleSave,
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_submitting ? 'Saving...' : widget.submitLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
