import 'package:flutter/material.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({super.key});

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  int _selectedCategory = 0;
  final List<String> _categories = [
    'Todos',
    'Matemáticas',
    'Ciencias',
    'Historia',
    'Español',
    'Recursos'
  ];

  final List<Map<String, dynamic>> _resources = [
    {
      'title': 'Álgebra básica',
      'type': 'PDF',
      'size': '2.3 MB',
      'category': 'Matemáticas',
      'author': 'Prof. Pérez',
      'date': '10/03/2026',
      'icon': Icons.picture_as_pdf,
      'color': Colors.red,
    },
    {
      'title': 'Tabla periódica',
      'type': 'PDF',
      'size': '1.1 MB',
      'category': 'Ciencias',
      'author': 'Prof. García',
      'date': '15/03/2026',
      'icon': Icons.picture_as_pdf,
      'color': Colors.red,
    },
    {
      'title': 'Revolución Mexicana',
      'type': 'Video',
      'size': '15.2 MB',
      'category': 'Historia',
      'author': 'Prof. López',
      'date': '20/03/2026',
      'icon': Icons.play_circle,
      'color': Colors.blue,
    },
    {
      'title': 'Ecuaciones lineales',
      'type': 'Ejercicios',
      'size': '0.5 MB',
      'category': 'Matemáticas',
      'author': 'Prof. Pérez',
      'date': '25/03/2026',
      'icon': Icons.assignment,
      'color': Colors.green,
    },
    {
      'title': 'Fotosíntesis',
      'type': 'Presentación',
      'size': '5.2 MB',
      'category': 'Ciencias',
      'author': 'Prof. García',
      'date': '28/03/2026',
      'icon': Icons.slideshow,
      'color': Colors.orange,
    },
  ];

  List<Map<String, dynamic>> get _filteredResources {
    if (_selectedCategory == 0) return _resources;
    return _resources
        .where((r) => r['category'] == _categories[_selectedCategory])
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca'),
        backgroundColor: Colors.blue.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Subir recurso')),
              );
            },
          ),
        ],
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
                      hintText: 'Buscar recursos...',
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
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(_categories[index]),
                    selected: _selectedCategory == index,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = index;
                      });
                    },
                    backgroundColor: Colors.grey.shade200,
                    selectedColor: Colors.blue.shade800,
                    labelStyle: TextStyle(
                      color: _selectedCategory == index ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filteredResources.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay recursos disponibles',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredResources.length,
                    itemBuilder: (context, index) {
                      final resource = _filteredResources[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: resource['color'].withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              resource['icon'],
                              color: resource['color'],
                            ),
                          ),
                          title: Text(resource['title']),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${resource['author']} • ${resource['date']}'),
                              Text('${resource['type']} • ${resource['size']}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.download),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Descargando ${resource['title']}...'),
                                ),
                              );
                            },
                          ),
                          onTap: () {
                            // Ver recurso
                          },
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