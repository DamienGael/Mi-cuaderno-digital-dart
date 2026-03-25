class SubmissionModel {
  final String studentId;
  final String studentName;
  final String comment;
  final DateTime submittedAt;
  final String? filePath;
  final String? fileName;
  final bool graded;
  final int? grade;
  final String? feedback;

  SubmissionModel({
    required this.studentId,
    required this.studentName,
    required this.comment,
    required this.submittedAt,
    this.filePath,
    this.fileName,
    required this.graded,
    this.grade,
    this.feedback,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName'] ?? '',
      comment: json['comment'] ?? '',
      submittedAt: json['submittedAt'] != null 
          ? DateTime.parse(json['submittedAt']) 
          : DateTime.now(),
      filePath: json['filePath']?.toString(),
      fileName: json['fileName']?.toString(),
      graded: json['graded'] ?? false,
      grade: json['grade'],
      feedback: json['feedback']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'comment': comment,
      'submittedAt': submittedAt.toIso8601String(),
      'filePath': filePath,
      'fileName': fileName,
      'graded': graded,
      'grade': grade,
      'feedback': feedback,
    };
  }

  bool get isGraded => graded && grade != null;
  String get gradeDisplay => isGraded ? '$grade/100' : 'Sin calificar';
}