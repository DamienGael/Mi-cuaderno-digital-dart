import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/submission_model.dart';
import '../widgets/submission_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state.dart';

class GradeSubmissionsView extends StatefulWidget {
  final TaskModel task;

  const GradeSubmissionsView({super.key, required this.task});

  @override
  State<GradeSubmissionsView> createState() => _GradeSubmissionsViewState();
}

class _GradeSubmissionsViewState extends State<GradeSubmissionsView> {
  List<SubmissionModel> _submissions = [];
  final bool _isLoading = false;
  final Map<String, int> _tempGrades = {};
  final Map<String, String> _tempFeedbacks = {};

  @override
  void initState() {
    super.initState();
    _submissions = widget.task.submissions;
    for (var sub in _submissions) {
      if (sub.grade != null) {
        _tempGrades[sub.studentId] = sub.grade!;
      }
      if (sub.feedback != null) {
        _tempFeedbacks[sub.studentId] = sub.feedback!;
      }
    }
  }

  void _handleGradeChange(String studentId, int grade) {
    setState(() {
      _tempGrades[studentId] = grade;
    });
  }

  void _handleFeedbackChange(String studentId, String feedback) {
    setState(() {
      _tempFeedbacks[studentId] = feedback;
    });
  }

  void _submitGrade(String studentId) {
    final grade = _tempGrades[studentId];
    if (grade == null || grade < 0 || grade > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa una calificación válida (0-100)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      final index = _submissions.indexWhere((s) => s.studentId == studentId);
      if (index != -1) {
        _submissions[index] = SubmissionModel(
          studentId: _submissions[index].studentId,
          studentName: _submissions[index].studentName,
          comment: _submissions[index].comment,
          submittedAt: _submissions[index].submittedAt,
          filePath: _submissions[index].filePath,
          fileName: _submissions[index].fileName,
          graded: true,
          grade: grade,
          feedback: _tempFeedbacks[studentId] ?? '',
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calificación guardada: $grade/100'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Calificar: ${widget.task.title}'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Cargando entregas...')
          : _submissions.isEmpty
              ? const EmptyState(
                  title: 'No hay entregas',
                  message: 'Los alumnos aún no han entregado esta tarea',
                  icon: Icons.assignment_late,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _submissions.length,
                  itemBuilder: (context, index) {
                    final submission = _submissions[index];
                    return SubmissionCard(
                      submission: submission,
                      isGrading: true,
                      onGradeChanged: (grade) => _handleGradeChange(
                        submission.studentId,
                        grade,
                      ),
                      onFeedbackChanged: (feedback) => _handleFeedbackChange(
                        submission.studentId,
                        feedback ?? '',
                      ),
                      onGradeSubmitted: () => _submitGrade(submission.studentId),
                    );
                  },
                ),
    );
  }
}