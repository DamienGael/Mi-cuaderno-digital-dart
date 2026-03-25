import 'package:flutter/material.dart';
import '../widgets/forum_post_card.dart';

class ForumView extends StatefulWidget {
  final String classId;
  final String className;

  const ForumView({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  State<ForumView> createState() => _ForumViewState();
}

class _ForumViewState extends State<ForumView> {
  final List<Map<String, dynamic>> _posts = [];
  final TextEditingController _postController = TextEditingController();
  final bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMockPosts();
  }

  void _loadMockPosts() {
    _posts.addAll([
      {
        'id': '1',
        'author': 'Prof. Pérez',
        'time': 'Hace 2 horas',
        'title': 'Dudas sobre la tarea de ecuaciones',
        'content': '¿Alguien tiene problemas con el ejercicio 5? Podemos discutirlo aquí.',
        'likes': 5,
        'replies': 3,
        'pinned': true,
      },
      {
        'id': '2',
        'author': 'Ana García',
        'time': 'Hace 5 horas',
        'title': 'Recursos para el examen',
        'content': 'Comparto unos videos que me ayudaron a entender mejor el tema.',
        'likes': 12,
        'replies': 2,
        'pinned': false,
      },
      {
        'id': '3',
        'author': 'Luis Martínez',
        'time': 'Ayer',
        'title': 'Grupo de estudio',
        'content': '¿Alguien quiere formar un grupo de estudio para preparar el examen?',
        'likes': 8,
        'replies': 5,
        'pinned': false,
      },
    ]);
  }

  void _showNewPostDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva publicación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _postController,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              maxLines: 1,
            ),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Contenido',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _postController.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Publicación creada'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Publicar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Foro - ${widget.className}'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Buscar en el foro...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      return ForumPostCard(
                        post: _posts[index],
                        onTap: () {},
                        onReply: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Responder al post'),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewPostDialog,
        child: const Icon(Icons.add),
        backgroundColor: Colors.blue,
      ),
    );
  }
}