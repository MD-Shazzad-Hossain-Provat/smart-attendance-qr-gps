// lib/screens/profile_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  static const routeName = '/profile';
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Mock profile fields (replace with real model / provider)
  String _name = 'Sazzad';
  String _studentId = '222-15-6146';
  String _course = 'CSE - 62_C';
  String _phone = '+8801876529182';
  String _email = 'sazzad@example.com';

  bool _saving = false;

  // Placeholder for picked image file
  File? _avatarFile;

  // Mock async save -- replace with API call
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 900));
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  // Avatar change stub (implement with image_picker or file_picker)
  Future<void> _changeAvatar() async {
    // TODO: Integrate image_picker (or similar). Example flow:
    // final XFile? picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    // if (picked != null) setState(() => _avatarFile = File(picked.path));
    // For now we simulate a delay & show toast
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Avatar change stub — implement image picker to enable')));
  }

  // Logout stub
  void _logout() {
    // Implement your logout logic (clear storage, navigate to login)
    Navigator.pushReplacementNamed(context, '/login');
  }

  Widget _buildAvatar(double radius) {
    final initials = (_name.isNotEmpty) ? _name.trim()[0].toUpperCase() : 'S';
    final avatar = _avatarFile == null
        ? CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primary,
      child: Text(initials, style: TextStyle(fontSize: radius * 0.6, color: Colors.white, fontWeight: FontWeight.bold)),
    )
        : CircleAvatar(
      radius: radius,
      backgroundImage: FileImage(_avatarFile!),
    );

    return Hero(tag: 'student-avatar', child: Material(color: Colors.transparent, child: avatar));
  }

  Widget _buildHeader(double width) {
    final isWide = width > 600;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _changeAvatar,
            child: _buildAvatar(isWide ? 54 : 44),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('ID: $_studentId • $_course', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey)),
              const SizedBox(height: 8),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/attendance_overview'),
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Overview'),
                    style: ElevatedButton.styleFrom(elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/attendance_detail'),
                    icon: const Icon(Icons.history),
                    label: const Text('History'),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                ],
              )
            ]),
          ),
          if (isWide) const SizedBox(width: 8),
          if (isWide)
            Column(
              children: [
                IconButton(onPressed: () => Navigator.pushNamed(context, '/settings'), icon: const Icon(Icons.settings)),
                IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
              ],
            )
        ],
      ),
    );
  }

  Widget _buildForm(BuildContext context, double width) {
    final isWide = width > 600;
    final inputPadding = const EdgeInsets.symmetric(vertical: 8);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Row for name + ID on wide screens
          if (isWide)
            Row(children: [
              Expanded(
                child: Padding(
                  padding: inputPadding,
                  child: TextFormField(
                    initialValue: _name,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    textInputAction: TextInputAction.next,
                    onSaved: (v) => _name = v?.trim() ?? '',
                    validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid name' : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: inputPadding,
                  child: TextFormField(
                    initialValue: _studentId,
                    decoration: const InputDecoration(labelText: 'Student ID'),
                    textInputAction: TextInputAction.next,
                    onSaved: (v) => _studentId = v?.trim() ?? '',
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'ID required' : null,
                  ),
                ),
              ),
            ])
          else
            Padding(
              padding: inputPadding,
              child: TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                textInputAction: TextInputAction.next,
                onSaved: (v) => _name = v?.trim() ?? '',
                validator: (v) => (v == null || v.trim().length < 2) ? 'Enter a valid name' : null,
              ),
            ),

          // Course
          Padding(
            padding: inputPadding,
            child: TextFormField(
              initialValue: _course,
              decoration: const InputDecoration(labelText: 'Course / Section'),
              textInputAction: TextInputAction.next,
              onSaved: (v) => _course = v?.trim() ?? '',
            ),
          ),

          // Phone + Email side-by-side if wide
          if (isWide)
            Row(children: [
              Expanded(
                child: Padding(
                  padding: inputPadding,
                  child: TextFormField(
                    initialValue: _phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.phone,
                    onSaved: (v) => _phone = v?.trim() ?? '',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: inputPadding,
                  child: TextFormField(
                    initialValue: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.emailAddress,
                    onSaved: (v) => _email = v?.trim() ?? '',
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final re = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w]{2,4}$');
                      return re.hasMatch(v.trim()) ? null : 'Enter valid email';
                    },
                  ),
                ),
              ),
            ])
          else
            Padding(
              padding: inputPadding,
              child: TextFormField(
                initialValue: _phone,
                decoration: const InputDecoration(labelText: 'Phone'),
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.phone,
                onSaved: (v) => _phone = v?.trim() ?? '',
              ),
            ),

          if (!isWide)
            Padding(
              padding: inputPadding,
              child: TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.emailAddress,
                onSaved: (v) => _email = v?.trim() ?? '',
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final re = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w]{2,4}$');
                  return re.hasMatch(v.trim()) ? null : 'Enter valid email';
                },
              ),
            ),

          const SizedBox(height: 12),

          // Action buttons row
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _saveProfile,
                icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
                label: Text(_saving ? 'Saving...' : 'Save'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
            ),
          ]),

          const SizedBox(height: 18),

          // Quick settings / actions
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to change password screen or show dialog
              Navigator.pushNamed(context, '/change_password');
            },
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Appearance'),
            subtitle: const Text('Theme & display'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & support'),
            subtitle: const Text('Contact admin or report issue'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pushNamed(context, '/support');
            },
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(onPressed: () => Navigator.pushNamed(context, '/settings'), icon: const Icon(Icons.settings)),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(width),
              const Divider(height: 1),
              _buildForm(context, width),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _changeAvatar,
        tooltip: 'Change avatar',
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
