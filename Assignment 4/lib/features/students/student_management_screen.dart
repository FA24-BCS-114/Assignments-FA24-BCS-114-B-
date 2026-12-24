import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/veritas_card.dart';
import '../../data/models/registrar_models.dart';
import '../../data/models/student_record.dart';
import '../../providers/registrar_providers.dart';
import 'add_student_screen.dart';
import 'student_details_screen.dart';
import 'widgets/student_record_card.dart';

class StudentManagementScreen extends ConsumerStatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  ConsumerState<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState
    extends ConsumerState<StudentManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedDepartment;
  int? _selectedSemester;
  StudentSortOption _sortBy = StudentSortOption.recentlyUpdated;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StudentRecord> _applyFilters(List<StudentRecord> all) {
    final q = _query.trim().toLowerCase();
    final filtered = all.where((student) {
      if (_selectedDepartment != null &&
          student.department != _selectedDepartment) {
        return false;
      }
      if (_selectedSemester != null && student.semester != _selectedSemester) {
        return false;
      }
      if (q.isNotEmpty) {
        final match = student.name.toLowerCase().contains(q) ||
            student.rollNumber.toLowerCase().contains(q) ||
            student.registrationNumber.toLowerCase().contains(q) ||
            student.email.toLowerCase().contains(q) ||
            student.department.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case StudentSortOption.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case StudentSortOption.recentlyUpdated:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case StudentSortOption.rollNumberAsc:
        filtered.sort(
          (a, b) =>
              a.rollNumber.toLowerCase().compareTo(b.rollNumber.toLowerCase()),
        );
      case StudentSortOption.semesterAsc:
        filtered.sort((a, b) {
          final semCmp = a.semester.compareTo(b.semester);
          if (semCmp != 0) return semCmp;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    }
    return filtered;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedDepartment = null;
      _selectedSemester = null;
      _sortBy = StudentSortOption.recentlyUpdated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrarControllerProvider);
    final filtered = _applyFilters(state.students);
    final theme = Theme.of(context);

    final departmentsInRegistry = <String>{
      ...AcademicConstants.departments,
      ...state.students.map((s) => s.department),
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Student Registry'),
            Text(
              '${filtered.length} of ${state.students.length} active records',
              style: theme.textTheme.labelSmall?.copyWith(
                color: VeritasPalette.inkMuted,
                fontFeatures: VeritasTheme.tabularFigures,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Sync Registry',
            onPressed: state.isSyncing
                ? null
                : () => ref
                    .read(registrarControllerProvider.notifier)
                    .syncNow(reason: 'Students list sync'),
            icon: state.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab_add_student'),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AddStudentScreen()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Student'),
      ),
      body: RefreshIndicator(
        color: VeritasPalette.forestDeep,
        onRefresh: () async {
          await ref
              .read(registrarControllerProvider.notifier)
              .syncNow(reason: 'Pull-to-refresh sync');
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: <Widget>[
            TextField(
              key: const Key('field_students_live_search'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search by name, roll no, reg no, or email...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),

            // Department Filter Chips
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Departments'),
                      selected: _selectedDepartment == null,
                      selectedColor: VeritasPalette.forestDeep,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: _selectedDepartment == null
                            ? Colors.white
                            : VeritasPalette.inkPrimary,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedDepartment = null),
                    ),
                  ),
                  ...departmentsInRegistry.map((dept) {
                    final selected = _selectedDepartment == dept;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(dept),
                        selected: selected,
                        selectedColor: VeritasPalette.forestDeep,
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: selected
                              ? Colors.white
                              : VeritasPalette.inkPrimary,
                        ),
                        onSelected: (_) => setState(
                          () => _selectedDepartment = selected ? null : dept,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Semester Dropdown + Sort Selector
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    value: _selectedSemester,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: <DropdownMenuItem<int?>>[
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Semesters'),
                      ),
                      ...AcademicConstants.semesters.map(
                        (s) => DropdownMenuItem<int?>(
                          value: s,
                          child: Text('Semester $s'),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedSemester = value),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<StudentSortOption>(
                    value: _sortBy,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Sort By',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    items: StudentSortOption.values
                        .map(
                          (opt) => DropdownMenuItem<StudentSortOption>(
                            value: opt,
                            child: Text(opt.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sortBy = value);
                      }
                    },
                  ),
                ),
              ],
            ),

            if (_query.isNotEmpty ||
                _selectedDepartment != null ||
                _selectedSemester != null) ...<Widget>[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                  label: const Text('Clear Active Filters'),
                ),
              ),
            ],

            const SizedBox(height: 14),

            if (filtered.isEmpty)
              VeritasCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 34,
                ),
                child: Column(
                  children: <Widget>[
                    const Icon(
                      Icons.school_outlined,
                      size: 42,
                      color: VeritasPalette.goldBurnished,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.students.isEmpty
                          ? 'No students enrolled yet'
                          : 'No matching student records',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: VeritasPalette.forestDeep,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.students.isEmpty
                          ? 'Tap "Add Student" to enroll the first student offline or online.'
                          : 'Try adjusting your search query, department, or semester filter.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    if (state.students.isEmpty)
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AddStudentScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('Enroll First Student'),
                      )
                    else
                      OutlinedButton(
                        onPressed: _clearFilters,
                        child: const Text('Reset Filters'),
                      ),
                  ],
                ),
              )
            else
              ...filtered.map(
                (student) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StudentRecordCard(
                    student: student,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              StudentDetailsScreen(studentId: student.id),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
