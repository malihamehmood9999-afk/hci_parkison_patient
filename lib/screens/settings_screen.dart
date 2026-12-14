import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'splash_screen.dart';
import '../services/theme_service.dart';
import '../services/language_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);
    final langService = Provider.of<LanguageService>(context);

    return Scaffold(
      appBar: AppBar(title: Text(langService.translate('settings'))),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Appearance & Language', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ListTile(
            leading: Icon(themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            title: Text(langService.translate('dark_mode')),
            trailing: Switch(
              value: themeService.isDarkMode,
              onChanged: (val) {
                themeService.toggleTheme(val ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(langService.translate('urdu_lang')),
            trailing: Switch(
              value: langService.currentLocale == 'ur',
              onChanged: (val) {
                langService.toggleLanguage();
              },
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Support', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About LevoMove'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'LevoMove',
                applicationVersion: '1.0.5',
                children: [
                  const Text('Disclaimer: This app is for informational purposes only and is not medical advice. Always consult your doctor for Parkinson\'s therapy.')
                ],
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
