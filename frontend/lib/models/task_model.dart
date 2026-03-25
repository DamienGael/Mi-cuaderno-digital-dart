import 'submission_model.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final int points;
  final String classId;
  final String professorId;
  final String professorName;
  final DateTime createdAt;
  final List<SubmissionModel> submissions;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.points,
    required this.classId,
    required this.professorId,
    required this.professorName,
    required this.createdAt,
    required this.submissions,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null 
          ? DateTime.parse(json['dueDate']) 
          : DateTime.now(),
      points: json['points'] ?? 100,
      classId: json['classId']?.toString() ?? '',
      professorId: json['professorId']?.toString() ?? '',
      professorName: json['professorName'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      submissions: (json['submissions'] as List? ?? [])
          .map((s) => SubmissionModel.fromJson(s))
          .toList(),
    );
  }
}