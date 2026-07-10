import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gap/gap.dart';
import '../../../core/theme/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  void _showMockDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(height: 1.4)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Gap(16),
              ...['English (US)', 'Spanish (ES)', 'French (FR)', 'German (DE)'].map((lang) {
                return ListTile(
                  title: Text(lang, style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: lang == 'English (US)' ? Icon(Icons.check, color: theme.colorScheme.primary) : null,
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Language changed to $lang (mock)')),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeController = Provider.of<ThemeController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          children: [
            // Appearance section
            _buildSectionHeader('Appearance'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
              title: const Text('Dark Theme Mode', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                themeController.themeMode == ThemeMode.dark
                    ? 'Enabled'
                    : (themeController.themeMode == ThemeMode.light ? 'Disabled' : 'Follows System'),
              ),
              trailing: Switch(
                value: themeController.themeMode == ThemeMode.dark,
                activeColor: theme.colorScheme.primary,
                onChanged: (value) {
                  themeController.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
                },
              ),
            ),
            const Divider(),
            const Gap(16),

            // Preferences
            _buildSectionHeader('Preferences'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.language_rounded),
              title: const Text('Language', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('English (US)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showLanguageSelector,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.notifications_none_rounded),
              title: const Text('Push Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Alerts for rentals & special pricing'),
              trailing: Switch(
                value: _notificationsEnabled,
                activeColor: theme.colorScheme.primary,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
            ),
            const Divider(),
            const Gap(16),

            // About
            _buildSectionHeader('Support & Legal'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About Neo Rental', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showMockDialog(
                'About Neo Rental',
                'Neo Rental is a premium car renting utility designed using state-of-the-art Flutter methodologies. It serves as a beautiful offline portal highlighting clean UI animations, fluid layouts, and persistent local storage.',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showMockDialog(
                'Privacy Policy',
                'Your data security is critical. All user records, favorites lists, and booking histories are stored completely locally on your device inside secure Hive folders. No remote services are requested or analyzed.',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.gavel_rounded),
              title: const Text('Terms of Service', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showMockDialog(
                'Terms of Service',
                'By using Neo Rental, you acknowledge that all activities represent mock operations. Car items are generated locally. All booking summaries and transactions simulate mock reservations.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}
