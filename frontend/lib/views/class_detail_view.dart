import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/class_model.dart';
import '../models/task_model.dart';
import '../widgets/task_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state.dart';
import 'create_class_view.dart';
import 'grade_submissions_view.dart';
import 'class_students_view.dart';

class ClassDetailView extends StatefulWidget {
  final String classId;

  const ClassDetailView({super.key, required this.classId});

  @override
  State<ClassDetailView> createState() => _ClassDetailViewState();
}

class _ClassDetailViewState extends State<ClassDetailView> {
  final ApiService _apiService = ApiService();
  ClassModel? _class;
  List<TaskModel> _tasks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final classResult = await _apiService.getClassById(widget.classId);
      if (!classResult['success']) {
        setState(() {
          _error = classResult['error'];
          _isLoading = false;
        });
        return;
      }
      
      _class = classResult['class'];
      _tasks = await _apiService.getTasks(widget.classId);
      
    } catch (e) {
      _error = 'Error al cargar los datos';
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    if (_isLoading) {
      return Scaffold(
        appBar: const AppBar(title: Text('Cargando...')),
        body: const LoadingWidget(message: 'Cargando clase...'),
      );
    }

    if (_error != null || _class == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: EmptyState(
          title: 'Error al cargar',
          message: _error ?? 'No se pudo cargar la clase',
          icon: Icons.error_outline,
          onAction: _loadData,
          actionLabel: 'Reintentar',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_class!.name),
        backgroundColor: Colors.blue,
        actions: [
          if (auth.isProfesor)
            IconButton(
              icon: const Icon(Icons.people),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ClassStudentsView(classData: _class!),
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _class!.subject,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _class!.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.code, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Código: ${_class!.classCode}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.people, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${_class!.students.length} estudiantes',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _tasks.isEmpty
                ? EmptyState(
                    title: 'No hay tareas',
                    message: auth.isProfesor
                        ? 'Crea tu primera tarea para esta clase'
                        : 'El profesor aún no ha creado tareas',
                    icon: Icons.assignment_outlined,
                    onAction: auth.isProfesor
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CreateClassView(),
                              ),
                            );
                          }
                        : null,
                    actionLabel: auth.isProfesor ? 'Crear tarea' : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _tasks.length,
                    itemBuilder: (context, index) {
                      final task = _tasks[index];
                      final isSubmitted = task.submissions.any(
                        (s) => s.studentId == auth.user?.id,
                      );
                      return TaskCard(
                        task: task,
                        isProfessor: auth.isProfesor,
                        isSubmitted: isSubmitted,
                        onTap: () {
                          if (auth.isProfesor) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GradeSubmissionsView(task: task),
                              ),
                            );
                          } else {
                            // Para alumnos, navegar a la vista de entrega
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: auth.isProfesor
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateClassView(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Nueva tarea'),
            )
          : null,
    );
  }
}