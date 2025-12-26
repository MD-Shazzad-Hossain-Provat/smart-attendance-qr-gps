// lib/screens/settings_screen.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  /// Optional: pass currentTheme or callbacks if you want immediate effect.
  final bool? initialDarkMode;
  const SettingsScreen({Key? key, this.initialDarkMode}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Local UI state (replace with persistent storage or provider)
  late bool _darkMode;
  bool _notifications = true;
  String _language = 'English';
  bool _analytics = true;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Use passed initial value if provided; otherwise default to false.
    _darkMode = widget.initialDarkMode ?? false;

    // TODO: load real saved preferences from SharedPreferences / secure storage
    // Example:
    // final prefs = await SharedPreferences.getInstance();
    // _darkMode = prefs.getBool('darkMode') ?? false;
  }

  Future<void> _saveSettings() async {
    setState(() => _saving = true);
    // Simulate saving
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved')));

    // If you want to apply theme change to entire app, you can:
    // 1) Use Provider / Riverpod / Bloc to update app theme.
    // 2) Or send the new value back to previous screen and let it handle it:
    // Navigator.pop(context, {'darkMode': _darkMode});
  }

  Future<void> _clearCache() async {
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));
    // TODO: Clear app cache or files (implementation depends on your app storage)
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared')));
  }

  Future<void> _exportData() async {
    // In a real app: fetch local DB / prefs and export; here we copy mock JSON to clipboard
    final mock = {
      'profile': {'name': 'Sazzad', 'id': '222-15-6146', 'course': 'CSE - 62_C'},
      'attendance_summary': {
        'AI': {'total': 28, 'present': 25},
        'MAD': {'total': 28, 'present': 22}
      },
      'settings': {'darkMode': _darkMode, 'notifications': _notifications, 'language': _language}
    };
    final text = const JsonEncoder.withIndent('  ').convert(mock);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data copied to clipboard')));
  }

  Future<void> _confirmDeleteAccount() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Delete account'),
          content: const Text('This will permanently delete your account data from this device. This action cannot be undone. Are you sure?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
          ],
        );
      },
    );

    if (ok != true) return;

    setState(() => _saving = true);
    // TODO: call backend API to delete the account and clear local storage.
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _saving = false);

    // After deletion, navigate to login (replace with your auth flow)
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _logout() {
    // TODO: Clear tokens and navigate to login
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
    );
  }

  Widget _buildThemeTile() {
    return SwitchListTile.adaptive(
      value: _darkMode,
      onChanged: (v) {
        setState(() => _darkMode = v);
        // Optional: instantly apply theme by popping result
        // Navigator.pop(context, {'darkMode': _darkMode});
        // Or use your app-level theme manager.
      },
      title: const Text('Dark mode'),
      subtitle: const Text('Use dark theme throughout the app'),
      secondary: const Icon(Icons.dark_mode),
    );
  }

  Widget _buildNotificationTile() {
    return SwitchListTile.adaptive(
      value: _notifications,
      onChanged: (v) {
        setState(() => _notifications = v);
        // TODO: register/unregister firebase notifications or local notifications
      },
      title: const Text('Notifications'),
      subtitle: const Text('Receive class & admin notifications'),
      secondary: const Icon(Icons.notifications_active_outlined),
    );
  }

  Widget _buildAnalyticsTile() {
    return SwitchListTile.adaptive(
      value: _analytics,
      onChanged: (v) => setState(() => _analytics = v),
      title: const Text('Usage analytics'),
      subtitle: const Text('Help us improve the app (anonymous)'),
      secondary: const Icon(Icons.analytics_outlined),
    );
  }

  Widget _buildLanguageTile() {
    return ListTile(
      leading: const Icon(Icons.language),
      title: const Text('Language'),
      subtitle: Text(_language),
      trailing: PopupMenuButton<String>(
        onSelected: (v) {
          setState(() => _language = v);
          // TODO: wire localization provider to apply language across app
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'English', child: Text('English')),
          PopupMenuItem(value: 'Bangla', child: Text('Bangla / বাংলা')),
        ],
        child: const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildSecuritySection() {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change password'),
          subtitle: const Text('Update your account password'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.pushNamed(context, '/change_password'),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          subtitle: const Text('Sign out from this device'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _logout,
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever),
          title: const Text('Delete account'),
          subtitle: const Text('Remove all local data and delete account'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _confirmDeleteAccount,
        ),
      ],
    );
  }

  Widget _buildAboutCard() {
    final appVersion = '1.0.0'; // TODO: get from package_info
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Material(
        elevation: 0.6,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          leading: CircleAvatar(child: const Icon(Icons.info_outline)),
          title: const Text('Smart Attendance'),
          subtitle: Text('Version $appVersion • Built for DIU'),
          trailing: IconButton(
            onPressed: () {
              // Show licenses or contact info
              showAboutDialog(
                context: context,
                applicationName: 'Smart Attendance',
                applicationVersion: appVersion,
                applicationLegalese: '© 2025 Your University',
                children: const [Text('Developer: Shahariar Sark\nContact: admin@example.com')],
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
      child: Column(
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.delete_forever),
            label: const Text('Clear local cache'),
            onPressed: _saving ? null : _clearCache,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Export my data (copy)'),
            onPressed: _exportData,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _saveSettings,
              icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
              label: Text(_saving ? 'Saving...' : 'Save changes'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use MediaQuery for responsive paddings
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            tooltip: 'Quick export',
            onPressed: _exportData,
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: mq.size.height - kToolbarHeight - mq.padding.top),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionTitle('Appearance'),
                  _buildThemeTile(),
                  if (!isWide) const Divider(),
                  _buildSectionTitle('Preferences'),
                  _buildNotificationTile(),
                  _buildAnalyticsTile(),
                  _buildLanguageTile(),
                  _buildSectionTitle('Account & Security'),
                  _buildSecuritySection(),
                  _buildSectionTitle('App'),
                  _buildAboutCard(),
                  const Spacer(),
                  _buildDangerZone(),
                  _buildSaveBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
