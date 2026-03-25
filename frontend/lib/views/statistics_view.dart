import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/statistics_card.dart';

class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StatisticsCard(
              title: 'Rendimiento general',
              color: Colors.blue,
              data: const [
                {'icon': Icons.assignment, 'label': 'Tareas totales', 'value': 25},
                {'icon': Icons.check_circle, 'label': 'Completadas', 'value': 22},
                {'icon': Icons.pending, 'label': 'Pendientes', 'value': 3},
                {'icon': Icons.star, 'label': 'Promedio', 'value': '88%'},
              ],
            ),
            const SizedBox(height: 16),
            StatisticsCard(
              title: 'Por materia',
              color: Colors.green,
              data: const [
                {'icon': Icons.calculate, 'label': 'Matemáticas', 'value': '92%'},
                {'icon': Icons.science, 'label': 'Ciencias', 'value': '85%'},
                {'icon': Icons.history, 'label': 'Historia', 'value': '78%'},
                {'icon': Icons.menu_book, 'label': 'Español', 'value': '95%'},
              ],
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Progreso mensual',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildBar('Ene', 80, Colors.blue),
                          _buildBar('Feb', 95, Colors.blue),
                          _buildBar('Mar', 70, Colors.blue),
                          _buildBar('Abr', 100, Colors.green),
                          _buildBar('May', 85, Colors.blue),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (auth.isProfesor)
              StatisticsCard(
                title: 'Estadísticas de clase',
                color: Colors.purple,
                data: const [
                  {'icon': Icons.people, 'label': 'Estudiantes', 'value': 32},
                  {'icon': Icons.assignment, 'label': 'Tareas creadas', 'value': 15},
                  {'icon': Icons.grading, 'label': 'Por calificar', 'value': 8},
                  {'icon': Icons.rate_review, 'label': 'Calificadas', 'value': 7},
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(String label, double percentage, Color color) {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: percentage * 1.5,
                  width: 30,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
        Text(
          '${percentage.toInt()}%',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}