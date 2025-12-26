// lib/screens/generate_qr_screen.dart
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart' as qr_flutter;
import 'package:flutter/services.dart';

class GenerateQRScreen extends StatefulWidget {
  const GenerateQRScreen({super.key});
  @override
  State<GenerateQRScreen> createState() => _GenerateQRScreenState();
}

class _GenerateQRScreenState extends State<GenerateQRScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;

  // Mock courses — replace with API data
  final List<Map<String, String>> courses = [
    {"code": "CSE101", "title": "Intro to Programming"},
    {"code": "CSE203", "title": "Data Structures"},
    {"code": "CSE307", "title": "Database Systems"},
  ];

  String? selectedCourse;
  Duration validFor = const Duration(minutes: 10);
  String qrData = '';
  bool generating = false;

  @override
  void initState() {
    super.initState();
    _anim =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();
    selectedCourse = courses.first['code'];
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _generateQR(BuildContext context) async {
    if (selectedCourse == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a course')));
      return;
    }

    setState(() => generating = true);

    // get teacher id safely
    String teacherId = 'Teacher';
    try {
      final app = Provider.of<dynamic>(context, listen: false);
      if (app != null) {
        teacherId = (app.userId ?? 'Teacher').toString();
      }
    } catch (_) {
      teacherId = 'Teacher';
    }

    final now = DateTime.now().toUtc();

    // ----------------------------------------------------
    // 🔥 ATTENDANCE DEMO PAYLOAD (ONLY LOGIC CHANGE)
    // ----------------------------------------------------
    final payload = {
      'type': 'ATTENDANCE', // ✅ important for scan screen
      'teacherId': teacherId,
      'classCode': selectedCourse,
      'issuedAt': now.toIso8601String(),
      'validUntil': now.add(validFor).toIso8601String(),
      'nonce': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    setState(() {
      qrData = base64Encode(utf8.encode(jsonEncode(payload)));
      generating = false;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('QR Generated')));
  }

  Future<void> _copyToClipboard() async {
    if (qrData.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: qrData));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR payload copied to clipboard')));
  }

  Widget _durationSelector() {
    return Row(
      children: [
        const Text('Valid for:', style: TextStyle(color: Colors.white70)),
        const SizedBox(width: 10),
        DropdownButton<Duration>(
          value: validFor,
          dropdownColor: Colors.indigo.shade700,
          items: const [
            DropdownMenuItem(value: Duration(minutes: 5), child: Text('5 min')),
            DropdownMenuItem(value: Duration(minutes: 10), child: Text('10 min')),
            DropdownMenuItem(value: Duration(minutes: 20), child: Text('20 min')),
            DropdownMenuItem(value: Duration(minutes: 30), child: Text('30 min')),
          ],
          onChanged: (v) {
            if (v != null) setState(() => validFor = v);
          },
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    String teacher = 'Teacher';
    try {
      final app = Provider.of<dynamic>(context, listen: false);
      if (app != null) teacher = (app.userId ?? 'Teacher').toString();
    } catch (_) {
      teacher = 'Teacher';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate QR'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0EA5E9), Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hello, $teacher',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Create a class QR and share with students',
                    style: TextStyle(color: Colors.white.withOpacity(0.9))),
                const SizedBox(height: 18),

                // ---------- CONTROL CARD ----------
                FadeTransition(
                  opacity: _fade,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                          border:
                          Border.all(color: Colors.white.withOpacity(0.12)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.menu_book,
                                    color: Colors.white70),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedCourse,
                                      dropdownColor:
                                      Colors.indigo.shade700,
                                      items: courses
                                          .map(
                                            (c) => DropdownMenuItem(
                                          value: c['code'],
                                          child: Text(
                                            '${c['code']} - ${c['title']}',
                                            style: const TextStyle(
                                                color: Colors.white),
                                          ),
                                        ),
                                      )
                                          .toList(),
                                      onChanged: (v) =>
                                          setState(() => selectedCourse = v),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: _durationSelector()),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: generating
                                      ? null
                                      : () => _generateQR(context),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 12),
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.black,
                                  ),
                                  child: generating
                                      ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                      : const Text('Generate'),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // ---------- QR PREVIEW ----------
                Expanded(
                  child: Center(
                    child: qrData.isEmpty
                        ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.qr_code_2,
                            size: 86, color: Colors.white24),
                        const SizedBox(height: 12),
                        Text('No QR yet',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.8))),
                      ],
                    )
                        : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: qr_flutter.QrImageView(
                            data: qrData,
                            size: 220,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _copyToClipboard,
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),

                Text(
                  'Generated QR will be valid for ${validFor.inMinutes} minutes',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.75), fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
