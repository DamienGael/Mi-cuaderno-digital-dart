import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state.dart';

class ClassStudentsView extends StatefulWidget {
  final ClassModel classData;

  const ClassStudentsView({super.key, required this.classData});

  @override
  State<ClassStudentsView> createState() => _ClassStudentsViewState();
}

class _ClassStudentsViewState extends State<ClassStudentsView> {
  final bool _isLoading = false;
  String _searchQuery = '';

  List<StudentModel> get _filteredStudents {
    final students = widget.classData.students;
    if (_searchQuery.isEmpty) return students;
    
    return students.where((s) =>
        s.studentName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        s.studentEmail.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  Future<void> _removeStudent(String studentId, String studentName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar estudiante'),
        content: Text('¿Eliminar a $studentName de la clase?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        widget.classData.students.removeWhere((s) => s.studentId == studentId);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$studentName eliminado de la clase'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Estudiantes - ${widget.classData.name}'),
        backgroundColor: Colors.blue,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar estudiante...',
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                hintStyle: const TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _filteredStudents.isEmpty
              ? EmptyState(
                  title: 'No hay estudiantes',
                  message: _searchQuery.isEmpty
                      ? 'Comparte el código de la clase para que se unan'
                      : 'No se encontraron resultados para "$_searchQuery"',
                  icon: Icons.people_outline,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = _filteredStudents[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(
                            student.studentName[0].toUpperCase(),
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(student.studentName),
                        subtitle: Text(student.studentEmail),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _removeStudent(
                            student.studentId,
                            student.studentName,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}