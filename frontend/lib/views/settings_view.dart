import 'package:flutter/material.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  String _selectedLanguage = 'Español';
  double _fontSize = 16.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        children: [
          _buildSection(
            'Preferencias generales',
            [
              _buildSwitchTile(
                'Modo oscuro',
                'Activar tema oscuro',
                Icons.dark_mode,
                _darkModeEnabled,
                (value) => setState(() => _darkModeEnabled = value),
              ),
              _buildLanguageTile(),
              _buildSliderTile(
                'Tamaño de fuente',
                Icons.text_fields,
                _fontSize,
                12, 20,
                (value) => setState(() => _fontSize = value),
              ),
            ],
          ),
          _buildSection(
            'Notificaciones',
            [
              _buildSwitchTile(
                'Notificaciones',
                'Activar todas las notificaciones',
                Icons.notifications,
                _notificationsEnabled,
                (value) {
                  setState(() {
                    _notificationsEnabled = value;
                    if (!value) {
                      _emailNotifications = false;
                      _pushNotifications = false;
                    }
                  });
                },
              ),
              _buildSwitchTile(
                'Correo electrónico',
                'Recibir notificaciones por email',
                Icons.email,
                _emailNotifications && _notificationsEnabled,
                (value) => setState(() => _emailNotifications = value),
                enabled: _notificationsEnabled,
              ),
              _buildSwitchTile(
                'Notificaciones push',
                'Recibir alertas en el dispositivo',
                Icons.notifications_active,
                _pushNotifications && _notificationsEnabled,
                (value) => setState(() => _pushNotifications = value),
                enabled: _notificationsEnabled,
              ),
            ],
          ),
          _buildSection(
            'Cuenta',
            [
              ListTile(
                leading: const Icon(Icons.security, color: Colors.blue),
                title: const Text('Privacidad y seguridad'),
                subtitle: const Text('Gestionar datos y privacidad'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.backup, color: Colors.blue),
                title: const Text('Copia de seguridad'),
                subtitle: const Text('Respaldar datos en la nube'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar cuenta'),
                subtitle: const Text('Borrar permanentemente mi cuenta'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDeleteAccountDialog(),
              ),
            ],
          ),
          _buildSection(
            'Acerca de',
            [
              const AboutListTile(
                icon: Icon(Icons.info, color: Colors.blue),
                applicationName: 'Mi Cuaderno Digital',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2026',
                child: Text('Acerca de la app'),
              ),
              ListTile(
                leading: const Icon(Icons.star, color: Colors.amber),
                title: const Text('Calificar la app'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.help, color: Colors.blue),
                title: const Text('Ayuda y soporte'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged, {
    bool enabled = true,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      secondary: Icon(icon, color: enabled ? Colors.blue : Colors.grey),
      value: value,
      onChanged: enabled ? onChanged : null,
      activeColor: Colors.blue,
    );
  }

  Widget _buildLanguageTile() {
    return ListTile(
      leading: const Icon(Icons.language, color: Colors.blue),
      title: const Text('Idioma'),
      subtitle: Text(_selectedLanguage),
      trailing: DropdownButton<String>(
        value: _selectedLanguage,
        underline: const SizedBox(),
        items: ['Español', 'English'].map((lang) {
          return DropdownMenuItem<String>(
            value: lang,
            child: Text(lang),
          );
        }).toList(),
        onChanged: (value) {
          setState(() => _selectedLanguage = value!);
        },
      ),
    );
  }

  Widget _buildSliderTile(
    String title,
    IconData icon,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      subtitle: Text('${value.toInt()} px'),
      trailing: SizedBox(
        width: 150,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: 8,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cuenta'),
        content: const Text(
          '¿Estás seguro de eliminar tu cuenta? Esta acción no se puede deshacer y perderás todos tus datos.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cuenta eliminada (simulación)'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}