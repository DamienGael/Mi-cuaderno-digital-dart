class ClassModel {
  final String id;
  final String name;
  final String subject;
  final String description;
  final String classCode;
  final String professorId;
  final String professorName;
  final DateTime createdAt;
  final List<StudentModel> students;

  ClassModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.description,
    required this.classCode,
    required this.professorId,
    required this.professorName,
    required this.createdAt,
    required this.students,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      classCode: json['classCode'] ?? '',
      professorId: json['professorId']?.toString() ?? '',
      professorName: json['professorName'] ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      students: (json['students'] as List? ?? [])
          .map((s) => StudentModel.fromJson(s))
          .toList(),
    );
  }
}

class StudentModel {
  final String studentId;
  final String studentName;
  final String studentEmail;
  final DateTime joinedAt;

  StudentModel({
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.joinedAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName'] ?? '',
      studentEmail: json['studentEmail'] ?? '',
      joinedAt: json['joinedAt'] != null 
          ? DateTime.parse(json['joinedAt']) 
          : DateTime.now(),
    );
  }
}