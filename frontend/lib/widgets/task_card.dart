import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../utils/helpers.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final bool isProfessor;
  final bool? isSubmitted;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.isProfessor,
    this.isSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.dueDate.isBefore(DateTime.now());
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isOverdue ? Colors.red.shade200 : Colors.transparent,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(task, isOverdue).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(task, isOverdue),
                      ),
                    ),
                    child: Text(
                      _getStatusText(task, isOverdue, isProfessor),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getStatusColor(task, isOverdue),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: isOverdue ? Colors.red : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    formatDate(task.dueDate),
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.red : Colors.grey.shade600,
                      fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.star,
                    size: 14,
                    color: Colors.amber.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${task.points} pts',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(TaskModel task, bool isOverdue) {
    if (isProfessor) {
      return task.submissions.isNotEmpty ? Colors.green : Colors.orange;
    } else {
      if (isOverdue) return Colors.red;
      if (isSubmitted ?? false) return Colors.green;
      return Colors.orange;
    }
  }

  String _getStatusText(TaskModel task, bool isOverdue, bool isProfessor) {
    if (isProfessor) {
      return '${task.submissions.length} entregas';
    } else {
      if (isOverdue) return 'Vencida';
      if (isSubmitted ?? false) return 'Entregada';
      return 'Pendiente';
    }
  }
}