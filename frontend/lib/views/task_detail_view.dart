import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/task_model.dart';
import '../widgets/loading_widget.dart';
import 'grade_submissions_view.dart';

class TaskDetailView extends StatefulWidget {
  final TaskModel task;

  const TaskDetailView({super.key, required this.task});

  @override
  State<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<TaskDetailView> {
  final bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isOverdue = widget.task.dueDate.isBefore(DateTime.now());
    final userSubmission = widget.task.submissions.firstWhere(
      (s) => s.studentId == auth.user?.id,
      orElse: () => null as dynamic,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task.title),
        actions: [
          if (auth.isProfesor)
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                } else if (value == 'delete') {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar tarea'),
                      content: const Text('¿Estás seguro de eliminar esta tarea?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context);
                          },
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.shade50
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isOverdue
                            ? Colors.red.shade200
                            : Colors.blue.shade200,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          isOverdue
                              ? Icons.warning_amber
                              : Icons.info_outline,
                          color: isOverdue ? Colors.red : Colors.blue,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isOverdue
                              ? 'Tarea vencida'
                              : 'Tarea pendiente',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isOverdue ? Colors.red : Colors.blue,
                          ),
                        ),
                        if (userSubmission != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Entregada el ${_formatDate(userSubmission.submittedAt)}',
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (userSubmission.graded) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Calificación: ${userSubmission.grade}/100',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildInfoSection(
                    'Descripción',
                    widget.task.description,
                    Icons.description,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    'Fecha límite',
                    _formatDate(widget.task.dueDate),
                    Icons.calendar_today,
                    isOverdue ? Colors.red : null,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    'Puntos',
                    '${widget.task.points} puntos',
                    Icons.star,
                    Colors.amber,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    'Profesor',
                    widget.task.professorName,
                    Icons.person,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    'Fecha de publicación',
                    _formatDate(widget.task.createdAt),
                    Icons.date_range,
                  ),
                  const SizedBox(height: 24),
                  if (userSubmission != null &&
                      userSubmission.feedback != null &&
                      userSubmission.feedback!.isNotEmpty) ...[
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildInfoSection(
                      'Feedback del profesor',
                      userSubmission.feedback!,
                      Icons.feedback,
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (userSubmission != null &&
                      userSubmission.fileName != null) ...[
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildFileSection(userSubmission.fileName!),
                    const SizedBox(height: 24),
                  ],
                  if (auth.isAlumno && !isOverdue && userSubmission == null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GradeSubmissionsView(task: widget.task),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Entregar tarea'),
                      ),
                    ),
                  if (auth.isAlumno && userSubmission != null)
                    Center(
                      child: Text(
                        userSubmission.graded
                            ? 'Tarea calificada'
                            : 'Tarea entregada - esperando calificación',
                        style: TextStyle(
                          fontSize: 16,
                          color: userSubmission.graded
                              ? Colors.green
                              : Colors.orange,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoSection(String title, String content, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue.shade800),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, [Color? color]) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? Colors.grey.shade700),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFileSection(String fileName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Archivo entregado',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            children: [
              const Icon(Icons.insert_drive_file, color: Colors.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  fileName,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.visibility),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.download),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}