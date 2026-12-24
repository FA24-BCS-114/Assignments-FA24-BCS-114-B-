import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/registrar_providers.dart';
import 'widgets/student_form_view.dart';

class AddStudentScreen extends ConsumerWidget {
  const AddStudentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enroll New Student'),
      ),
      body: StudentFormView(
        submitLabel: 'Save Student Record',
        onSubmit: (data) async {
          final created = await ref
              .read(registrarControllerProvider.notifier)
              .addStudent(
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
                '${created.name} (${created.rollNumber}) saved locally and queued for sync.',
              ),
            ),
          );
          Navigator.of(context).pop(created);
        },
      ),
    );
  }
}
