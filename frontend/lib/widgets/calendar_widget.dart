import 'package:flutter/material.dart';

class CalendarWidget extends StatefulWidget {
  final DateTime? selectedDate;
  final Function(DateTime)? onDateSelected;
  final Map<DateTime, List<Map<String, dynamic>>>? events;

  const CalendarWidget({
    super.key,
    this.selectedDate,
    this.onDateSelected,
    this.events,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  late List<List<DateTime?>> _calendarDays;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _selectedDate = widget.selectedDate ?? DateTime.now();
    _generateCalendar();
  }

  void _generateCalendar() {
    _calendarDays = [];
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    
    int startOffset = firstDayOfMonth.weekday - 1;
    if (startOffset < 0) startOffset = 6;
    
    List<DateTime?> week = List.filled(7, null);
    int day = 1;
    
    for (int i = 0; i < startOffset; i++) {
      week[i] = null;
    }
    
    for (int i = startOffset; i < 7; i++) {
      week[i] = DateTime(_currentMonth.year, _currentMonth.month, day++);
    }
    _calendarDays.add(week);
    
    while (day <= lastDayOfMonth.day) {
      week = List.filled(7, null);
      for (int i = 0; i < 7 && day <= lastDayOfMonth.day; i++) {
        week[i] = DateTime(_currentMonth.year, _currentMonth.month, day++);
      }
      _calendarDays.add(week);
    }
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
      _generateCalendar();
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
      _generateCalendar();
    });
  }

  bool _hasEvents(DateTime date) {
    if (widget.events == null) return false;
    return widget.events!.keys.any((d) =>
        d.year == date.year && d.month == date.month && d.day == date.day);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white),
                onPressed: _previousMonth,
              ),
              Text(
                '${_months[_currentMonth.month - 1]} ${_currentMonth.year}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white),
                onPressed: _nextMonth,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _weekDays.map((day) {
                  return Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              ..._calendarDays.map((week) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: week.map((date) {
                    return Expanded(
                      child: GestureDetector(
                        onTap: date != null && widget.onDateSelected != null
                            ? () => widget.onDateSelected!(date)
                            : null,
                        child: Container(
                          margin: const EdgeInsets.all(2),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: date != null && _isSameDay(date, _selectedDate)
                                ? Colors.blue
                                : (date != null && _hasEvents(date) ? Colors.blue.withValues(alpha:0.1) : null),
                            borderRadius: BorderRadius.circular(8),
                            border: date != null && _isSameDay(date, DateTime.now())
                                ? Border.all(color: Colors.blue, width: 2)
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                date?.day.toString() ?? '',
                                style: TextStyle(
                                  color: date != null && _isSameDay(date, _selectedDate)
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: date != null && _isSameDay(date, DateTime.now())
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              if (date != null && _hasEvents(date))
                                Container(
                                  margin: const EdgeInsets.only(top: 2),
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static const List<String> _weekDays = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
  static const List<String> _months = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];
}