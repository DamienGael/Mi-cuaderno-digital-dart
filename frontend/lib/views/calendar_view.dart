import 'package:flutter/material.dart';
import '../widgets/calendar_widget.dart';

class CalendarView extends StatefulWidget {
  const CalendarView({super.key});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _selectedDate = DateTime.now();
  final Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _generateMockEvents();
  }

  void _generateMockEvents() {
    final now = DateTime.now();
    _events[DateTime(now.year, now.month, 15)] = [
      {'title': 'Entrega: Ecuaciones', 'type': 'task', 'time': '23:59'},
    ];
    _events[DateTime(now.year, now.month, 20)] = [
      {'title': 'Examen de matemáticas', 'type': 'exam', 'time': '10:00'},
    ];
    _events[DateTime(now.year, now.month, 25)] = [
      {'title': 'Entrega: Álgebra', 'type': 'task', 'time': '23:59'},
      {'title': 'Reunión de padres', 'type': 'meeting', 'time': '16:00'},
    ];
    _events[DateTime(now.year, now.month + 1, 5)] = [
      {'title': 'Inicio de nuevo tema', 'type': 'class', 'time': '08:00'},
    ];
  }

  List<Map<String, dynamic>> _getEventsForSelectedDate() {
    return _events.entries
        .where((entry) =>
            entry.key.year == _selectedDate.year &&
            entry.key.month == _selectedDate.month &&
            entry.key.day == _selectedDate.day)
        .expand((entry) => entry.value)
        .toList();
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'task':
        return Colors.orange;
      case 'exam':
        return Colors.red;
      case 'meeting':
        return Colors.green;
      case 'class':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsForDay = _getEventsForSelectedDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          CalendarWidget(
            selectedDate: _selectedDate,
            onDateSelected: (date) {
              setState(() {
                _selectedDate = date;
              });
            },
            events: _events,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            child: Text(
              'Eventos del ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: eventsForDay.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay eventos para este día',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: eventsForDay.length,
                    itemBuilder: (context, index) {
                      final event = eventsForDay[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: Container(
                            width: 4,
                            height: 40,
                            color: _getEventColor(event['type']),
                          ),
                          title: Text(event['title']),
                          subtitle: Text('Hora: ${event['time']}'),
                          trailing: Chip(
                            label: Text(
                              event['type'].toUpperCase(),
                              style: const TextStyle(fontSize: 10),
                            ),
                            backgroundColor: _getEventColor(event['type']).withValues(alpha: 0.2),
                          ),
                          onTap: () {},
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}