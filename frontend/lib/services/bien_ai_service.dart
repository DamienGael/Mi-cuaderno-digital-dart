import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class BienAIService {
  static const String _apiKey = AppConstants.geminiApiKey;
  static const String _geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent';
  
  final Map<String, String> _predefinedAnswers = {
    'hola': '¡Hola! Soy **Bien** 🤖, tu asistente en Mi Cuaderno Digital. ¿En qué materia necesitas ayuda hoy?',
    'quien eres': '¡Soy **Bien**! 🤖 Tu tutor virtual en Mi Cuaderno Digital. Estoy aquí para ayudarte con tus dudas académicas.',
    'ayuda': 'Puedo ayudarte con:\n• Explicar conceptos\n• Resolver dudas\n• Dar ejemplos\n• Sugerir ejercicios\n¿Qué necesitas?',
    'gracias': '¡De nada! 😊 ¿Necesitas ayuda con algo más?',
    'matematicas': '🧮 Matemáticas - ¿Qué tema específico necesitas? ¿Álgebra, geometría, cálculo?',
    'ciencias': '🔬 Ciencias - ¿Es sobre biología, química o física?',
    'historia': '📜 Historia - ¿Qué período histórico te interesa?',
  };

  int _usageCount = 0;
  final int _dailyLimit = AppConstants.bienDailyLimit;

  Future<Map<String, dynamic>> askQuestion(String question, String materia) async {
    await _loadUsage();
    
    if (_usageCount >= _dailyLimit) {
      return {
        'success': false,
        'response': 'Límite diario de preguntas alcanzado ($_dailyLimit). Vuelve mañana.',
        'limitReached': true,
      };
    }

    final lowerQuestion = question.toLowerCase().trim();
    for (var entry in _predefinedAnswers.entries) {
      if (lowerQuestion.contains(entry.key)) {
        await _incrementUsage();
        return {
          'success': true,
          'response': entry.value,
          'predefined': true,
          'usage': _usageCount,
          'remaining': _dailyLimit - _usageCount,
        };
      }
    }

    try {
      final response = await http.post(
        Uri.parse('$_geminiUrl?key=$_apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': 'Eres "Bien", un asistente educativo amable y paciente. Responde preguntas sobre $materia de forma clara y con ejemplos. Máximo 150 palabras.\n\nPregunta: $question'
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 300,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final answer = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? 'No pude procesar tu pregunta.';
        
        await _incrementUsage();
        
        return {
          'success': true,
          'response': answer,
          'predefined': false,
          'usage': _usageCount,
          'remaining': _dailyLimit - _usageCount,
        };
      } else {
        return {
          'success': false,
          'response': 'Error al conectar con la IA. Intenta más tarde.',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'response': 'Error de conexión. Verifica tu internet.',
      };
    }
  }

  Future<List<Map<String, String>>> getSuggestions(String materia) async {
    return [
      {'question': '¿Qué es la fotosíntesis?', 'icon': '🌱'},
      {'question': 'Explica el teorema de Pitágoras', 'icon': '📐'},
      {'question': '¿Cuándo fue la Revolución Mexicana?', 'icon': '📜'},
      {'question': 'Resuelve: 2x + 5 = 15', 'icon': '🧮'},
      {'question': '¿Qué es un adjetivo?', 'icon': '📝'},
    ];
  }

  Future<void> _loadUsage() async {
    final prefs = await SharedPreferences.getInstance();
    final lastReset = prefs.getString('bien_last_reset') ?? '';
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    if (lastReset != today) {
      _usageCount = 0;
      await prefs.setString('bien_last_reset', today);
      await prefs.setInt('bien_usage', 0);
    } else {
      _usageCount = prefs.getInt('bien_usage') ?? 0;
    }
  }

  Future<void> _incrementUsage() async {
    _usageCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bien_usage', _usageCount);
  }

  Future<int> getRemainingQuestions() async {
    await _loadUsage();
    return _dailyLimit - _usageCount;
  }
}