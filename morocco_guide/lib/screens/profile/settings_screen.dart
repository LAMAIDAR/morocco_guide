import 'package:flutter/material.dart';
import '../../services/app_settings_service.dart';
import '../../services/app_texts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = AppSettingsService.instance;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_refresh);
  }

  @override
  void dispose() {
    _settings.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppTexts.t('settings'))),
      body: ListView(
        children: [
          SwitchListTile(
            value: _settings.notifications,
            onChanged: (v) async {
              final messenger = ScaffoldMessenger.of(context);
              await _settings.setNotifications(v);
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text(v ? 'Notifications activées' : 'Notifications désactivées')),
              );
            },
            title: Text(AppTexts.t('notifications')),
            subtitle: const Text('Recevoir les alertes et conseils'),
          ),
          SwitchListTile(
            value: _settings.location,
            onChanged: (v) => _settings.setLocation(v),
            title: Text(AppTexts.t('location')),
            subtitle: const Text('Activer la localisation pour la carte'),
          ),
          ListTile(
            title: Text(AppTexts.t('language')),
            subtitle: const Text('Choisir la langue de l application'),
            trailing: DropdownButton<String>(
              value: _settings.language,
              items: const [
                DropdownMenuItem(value: 'fr', child: Text('Francais')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ar', child: Text('Arabic')),
              ],
              onChanged: (v) {
                if (v == null) return;
                _settings.setLanguage(v);
              },
            ),
          ),
          ListTile(
            title: Text(AppTexts.t('theme')),
            subtitle: const Text('Choisir sombre, clair ou systeme'),
            trailing: DropdownButton<ThemeMode>(
              value: _settings.themeMode,
              items: const [
                DropdownMenuItem(value: ThemeMode.light, child: Text('Clair')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Sombre')),
                DropdownMenuItem(value: ThemeMode.system, child: Text('Systeme')),
              ],
              onChanged: (v) {
                if (v == null) return;
                _settings.setThemeMode(v);
              },
            ),
          ),
          const Divider(),
          const ListTile(
            title: Text('A propos'),
            subtitle: Text('Morocco Guide v1.0.0'),
          ),
        ],
      ),
    );
  }
}
