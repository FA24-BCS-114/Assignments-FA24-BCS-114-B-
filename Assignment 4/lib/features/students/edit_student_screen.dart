import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/student_record.dart';
import '../../providers/registrar_providers.dart';
import 'widgets/student_form_view.dart';

class EditStudentScreen extends ConsumerWidget {
  const EditStudentScreen({super.key, required this.student});

  final StudentRecord student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Student Dossier'),
      ),
      body: StudentFormView(
        initialStudent: student,
        submitLabel: 'Update Student Record',
        onSubmit: (data) async {
          final updated = await ref
              .read(registrarControllerProvider.notifier)
              .updateStudent(
                id: student.id,
                name: data.name,
                rollNumber: data.rollNumber,
                registrationNumber: data.registrationNumber,
                email: data.email,
                phone: data.phone,
                department: data.department,
                semester: data.semester,
                gender: data.gender,
                address: data.address,
                notes: data.notes,
              );
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${updated.name} updated to v${updated.version} locally and queued for sync.',
              ),
            ),
          );
          Navigator.of(context).pop(updated);
        },
      ),
    );
  }
}
