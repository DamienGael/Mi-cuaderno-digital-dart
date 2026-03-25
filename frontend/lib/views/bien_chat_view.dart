import 'package:flutter/material.dart';
import '../services/bien_ai_service.dart';
import '../widgets/chat_bubble.dart';

class BienChatView extends StatefulWidget {
  final String initialSubject;

  const BienChatView({super.key, this.initialSubject = 'general'});

  @override
  State<BienChatView> createState() => _BienChatViewState();
}

class _BienChatViewState extends State<BienChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final BienAIService _bienService = BienAIService();
  
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  int _remainingQuestions = 50;
  String _selectedSubject = 'general';
  List<Map<String, String>> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _selectedSubject = widget.initialSubject;
    _loadRemaining();
    _loadSuggestions();
    _addWelcomeMessage();
  }

  Future<void> _loadRemaining() async {
    final remaining = await _bienService.getRemainingQuestions();
    setState(() {
      _remainingQuestions = remaining;
    });
  }

  Future<void> _loadSuggestions() async {
    final suggestions = await _bienService.getSuggestions(_selectedSubject);
    setState(() {
      _suggestions = suggestions;
    });
  }

  void _addWelcomeMessage() {
    _messages.add({
      'id': DateTime.now().millisecondsSinceEpoch,
      'text': '¡Hola! Soy **Bien** 🤖, tu asistente en **Mi Cuaderno Digital**. ¿En qué materia necesitas ayuda hoy?',
      'isUser': false,
      'time': DateTime.now(),
    });
  }

  void _addMessage(String text, bool isUser, {bool isError = false}) {
    setState(() {
      _messages.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'text': text,
        'isUser': isUser,
        'time': DateTime.now(),
        'isError': isError,
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty || _isLoading) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    _addMessage(userMessage, true);

    setState(() {
      _isLoading = true;
    });

    final result = await _bienService.askQuestion(userMessage, _selectedSubject);

    setState(() {
      _isLoading = false;
      _remainingQuestions = result['remaining'] ?? _remainingQuestions;
    });

    if (result['success']) {
      _addMessage(result['response'], false);
    } else {
      _addMessage(result['response'], false, isError: true);
    }
  }

  void _selectSuggestion(String question) {
    _messageController.text = question;
    _sendMessage();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text('🤖', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bien - Asistente IA',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '$_remainingQuestions preguntas disponibles',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                DropdownButton<String>(
                  value: _selectedSubject,
                  dropdownColor: Colors.blue.shade900,
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  underline: const SizedBox(),
                  items: [
                    'general', 'matematicas', 'ciencias', 'historia', 'español', 'ingles'
                  ].map((subject) {
                    return DropdownMenuItem<String>(
                      value: subject,
                      child: Text(
                        subject[0].toUpperCase() + subject.substring(1),
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSubject = value!;
                    });
                    _loadSuggestions();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat, size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'Pregúntame cualquier duda',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return ChatBubble(
                        message: msg['text'],
                        isUser: msg['isUser'],
                        time: msg['time'],
                        isError: msg['isError'] ?? false,
                      );
                    },
                  ),
          ),
          if (_suggestions.isNotEmpty && _messages.length < 3)
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: Text(suggestion['icon']!),
                      label: Text(suggestion['question']!),
                      onPressed: () => _selectSuggestion(suggestion['question']!),
                    ),
                  );
                },
              ),
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Bien está pensando...'),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe tu pregunta...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: _isLoading ? null : _sendMessage,
                  child: const Icon(Icons.send),
                  backgroundColor: Colors.blue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}