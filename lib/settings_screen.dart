import 'package:flutter/material.dart';
import 'package:shared_app/preferences_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onThemeChanged;

  const SettingsScreen({super.key, required this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _service = PreferencesService();
  final _usernameController = TextEditingController();

  bool _darkMode = false;
  bool _notifications = true;
  double _fontSize = 16.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final dark = await _service.getDarkMode();
    final notif = await _service.getNotifications();
    final name = await _service.getUsername();
    final size = await _service.getFontSize();

    setState(() {
      _darkMode = dark;
      _notifications = notif;
      _usernameController.text = name;
      _fontSize = size;
      _loading = false;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear all preferences?'),
        content: const Text(
          'This will reset all settings to their default values.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.clearAll();
      await _loadPreferences();
      widget.onThemeChanged();
      _showSnackBar('All preferences cleared');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      children: [
        // ── Profile section ──────────────────────────────────────────────
        _SectionHeader(title: 'Profile'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              hintText: 'Enter your name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) async {
              // Save on every keystroke
              await _service.setUsername(value);
            },
          ),
        ),

        const Divider(),

        // ── Appearance section ───────────────────────────────────────────
        _SectionHeader(title: 'Appearance'),
        SwitchListTile(
          title: const Text('Dark mode'),
          subtitle: const Text('Switch between light and dark theme'),
          secondary: const Icon(Icons.dark_mode_outlined),
          value: _darkMode,
          onChanged: (value) async {
            await _service.setDarkMode(value);
            setState(() => _darkMode = value);
            widget.onThemeChanged(); // rebuild MaterialApp
            _showSnackBar(
              value ? 'Dark mode enabled' : 'Dark mode disabled',
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.format_size),
          title: const Text('Font size'),
          subtitle: Slider(
            value: _fontSize,
            min: 12,
            max: 24,
            divisions: 6,
            label: '${_fontSize.toInt()}px',
            onChanged: (value) async {
              await _service.setFontSize(value);
              setState(() => _fontSize = value);
            },
          ),
          trailing: Text(
            '${_fontSize.toInt()}px',
            style: TextStyle(fontSize: _fontSize),
          ),
        ),

        const Divider(),

        // ── Notifications section ────────────────────────────────────────
        _SectionHeader(title: 'Notifications'),
        SwitchListTile(
          title: const Text('Push notifications'),
          subtitle: const Text('Receive alerts and updates'),
          secondary: const Icon(Icons.notifications_outlined),
          value: _notifications,
          onChanged: (value) async {
            await _service.setNotifications(value);
            setState(() => _notifications = value);
            _showSnackBar(
              value ? 'Notifications enabled' : 'Notifications disabled',
            );
          },
        ),

        const Divider(),

        // ── Actions section ──────────────────────────────────────────────
        _SectionHeader(title: 'Data'),
        ListTile(
          leading: const Icon(Icons.delete_outline, color: Colors.red),
          title: const Text(
            'Clear all preferences',
            style: TextStyle(color: Colors.red),
          ),
          subtitle: const Text('Reset everything to defaults'),
          onTap: _clearAll,
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
