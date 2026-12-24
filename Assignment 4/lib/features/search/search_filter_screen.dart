import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/academic_constants.dart';
import '../../core/theme/veritas_theme.dart';
import '../../core/widgets/veritas_card.dart';
import '../../data/models/registrar_models.dart';
import '../../data/models/student_record.dart';
import '../../providers/registrar_providers.dart';
import '../students/student_details_screen.dart';
import '../students/widgets/student_record_card.dart';

class SearchFilterScreen extends ConsumerStatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  ConsumerState<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends ConsumerState<SearchFilterScreen> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';
  final Set<String> _selectedDepartments = <String>{};
  final Set<int> _selectedSemesters = <int>{};
  SyncStatus? _selectedSyncStatus;
  StudentSortOption _sortBy = StudentSortOption.nameAsc;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _selectedDepartments.isNotEmpty ||
      _selectedSemesters.isNotEmpty ||
      _selectedSyncStatus != null;

  void _clearAll() {
    _queryController.clear();
    setState(() {
      _query = '';
      _selectedDepartments.clear();
      _selectedSemesters.clear();
      _selectedSyncStatus = null;
      _sortBy = StudentSortOption.nameAsc;
    });
  }

  List<StudentRecord> _filterRecords(List<StudentRecord> all) {
    final q = _query.trim().toLowerCase();
    final results = all.where((student) {
      if (_selectedDepartments.isNotEmpty &&
          !_selectedDepartments.contains(student.department)) {
        return false;
      }
      if (_selectedSemesters.isNotEmpty &&
          !_selectedSemesters.contains(student.semester)) {
        return false;
      }
      if (_selectedSyncStatus != null &&
          student.syncStatus != _selectedSyncStatus) {
        return false;
      }
      if (q.isNotEmpty) {
        final matched = student.name.toLowerCase().contains(q) ||
            student.rollNumber.toLowerCase().contains(q) ||
            student.registrationNumber.toLowerCase().contains(q);
        if (!matched) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case StudentSortOption.nameAsc:
        results.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case StudentSortOption.recentlyUpdated:
        results.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case StudentSortOption.rollNumberAsc:
        results.sort(
          (a, b) =>
              a.rollNumber.toLowerCase().compareTo(b.rollNumber.toLowerCase()),
        );
      case StudentSortOption.semesterAsc:
        results.sort((a, b) {
          final cmp = a.semester.compareTo(b.semester);
          return cmp != 0
              ? cmp
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrarControllerProvider);
    final matches = _filterRecords(state.students);
    final theme = Theme.of(context);

    final departments = <String>{
      ...AcademicConstants.departments,
      ...state.students.map((s) => s.department),
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Registry Search'),
        actions: <Widget>[
          if (_hasActiveFilters)
            TextButton.icon(
              key: const Key('btn_clear_search_filters'),
              onPressed: _clearAll,
              icon: const Icon(Icons.clear_all_rounded, size: 18),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          VeritasCard(
            accentBarColor: VeritasPalette.forestDeep,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  key: const Key('field_advanced_search'),
                  controller: _queryController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    labelText: 'Name, Roll Number, or Registration Number',
                    hintText: 'e.g., FA24-BCS-114 or Ayesha',
                    prefixIcon: const Icon(Icons.manage_search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _queryController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Departments (multi-select)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: departments.map((dept) {
                    final selected = _selectedDepartments.contains(dept);
                    return FilterChip(
                      label: Text(dept),
                      selected: selected,
                      selectedColor: VeritasPalette.forestDeep,
                      checkmarkColor: Colors.white,
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? Colors.white
                            : VeritasPalette.inkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (isSelected) {
                        setState(() {
                          if (isSelected) {
                            _selectedDepartments.add(dept);
                          } else {
                            _selectedDepartments.remove(dept);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  'Semesters (multi-select)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: VeritasPalette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AcademicConstants.semesters.map((sem) {
                    final selected = _selectedSemesters.contains(sem);
                    return FilterChip(
                      label: Text('Sem $sem'),
                      selected: selected,
                      selectedColor: VeritasPalette.emeraldRich,
                      checkmarkColor: Colors.white,
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? Colors.white
                            : VeritasPalette.inkPrimary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: VeritasTheme.tabularFigures,
                      ),
                      onSelected: (isSelected) {
                        setState(() {
                          if (isSelected) {
                            _selectedSemesters.add(sem);
                          } else {
                            _selectedSemesters.remove(sem);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<SyncStatus?>(
                        value: _selectedSyncStatus,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Sync Status',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        items: <DropdownMenuItem<SyncStatus?>>[
                          const DropdownMenuItem<SyncStatus?>(
                            value: null,
                            child: Text('All Statuses'),
                          ),
                          ...SyncStatus.values.map(
                            (st) => DropdownMenuItem<SyncStatus?>(
                              value: st,
                              child: Text(st.label),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _selectedSyncStatus = value),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<StudentSortOption>(
                        value: _sortBy,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Sort Results',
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
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Live Match Counter Header
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: VeritasPalette.forestDeep,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${matches.length} ${matches.length == 1 ? 'Match' : 'Matches'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: VeritasPalette.ivoryWarm,
                    fontWeight: FontWeight.w700,
                    fontFeatures: VeritasTheme.tabularFigures,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'out of ${state.students.length} total active students',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (matches.isEmpty)
            VeritasCard(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: <Widget>[
                  const Icon(
                    Icons.search_off_rounded,
                    size: 38,
                    color: VeritasPalette.goldBurnished,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No records match these criteria',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: VeritasPalette.forestDeep,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Modify your query or clear active department/semester filters.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  if (_hasActiveFilters) ...<Widget>[
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _clearAll,
                      child: const Text('Clear All Filters'),
                    ),
                  ],
                ],
              ),
            )
          else
            ...matches.map(
              (student) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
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
    );
  }
}
