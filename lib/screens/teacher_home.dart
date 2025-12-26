// lib/screens/teacher_home.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ PDF service import (ONLY NEW)
import '../services/pdf_service.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});
  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fade;

  // mock data - replace with API results
  final List<Map<String, dynamic>> myCourses = [
    {"code": "CSE101", "title": "Intro to Programming", "section": "A"},
    {"code": "CSE203", "title": "Data Structures", "section": "B"},
  ];

  final List<Map<String, dynamic>> recentSessions = [
    {
      "class": "CSE101",
      "date": "2025-12-05",
      "status": "Completed",
      "students": 38
    },
    {
      "class": "CSE203",
      "date": "2025-12-06",
      "status": "Live",
      "students": 41
    },
  ];

  @override
  void initState() {
    super.initState();
    _anim =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  // ✅ SAME FUNCTION NAME, ONLY LOGIC CHANGED
  Future<void> _exportPdfMock(String classCode) async {
    try {
      await PdfService.generateStudentPdf(
        classCode: classCode,
        context: context,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PDF downloaded successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to generate PDF")),
      );
    }
  }

  Widget _actionChip(
      {required IconData icon,
        required String label,
        required VoidCallback onTap,
        Color? start,
        Color? end}) {
    final s = start ?? const Color(0xFF7C3AED);
    final e = end ?? const Color(0xFF0EA5E9);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [s, e]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: e.withOpacity(0.18),
                blurRadius: 10,
                offset: const Offset(0, 6))
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _courseTile(Map<String, dynamic> c) {
    return FadeTransition(
      opacity: _fade,
      child: GestureDetector(
        onTap: () {
          Navigator.pushNamed(context, '/attendance_overview',
              arguments: {'classCode': c['code']});
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: const Color(0xFF3B82F6),
                    child: Text(
                      c['code']
                          .toString()
                          .split(RegExp(r'(\d+)'))
                          .first,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['code'],
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(c['title'],
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13)),
                        const SizedBox(height: 6),
                        Text('Section: ${c['section']}',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String name = 'Teacher';
    try {
      final app = Provider.of<dynamic>(context);
      if (app != null) name = (app.userId ?? 'Teacher').toString();
    } catch (_) {
      name = 'Teacher';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Generate QR',
            onPressed: () => Navigator.pushNamed(context, '/generate_qr'),
            icon: const Icon(Icons.qr_code, size: 22),
          ),
          IconButton(
            tooltip: 'Attendance overview',
            onPressed: () =>
                Navigator.pushNamed(context, '/attendance_overview'),
            icon: const Icon(Icons.list_alt, size: 22),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(children: [
            DrawerHeader(
              margin: EdgeInsets.zero,
              child: Row(children: [
                const CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
                const SizedBox(width: 12),
                Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                      Text('Faculty',
                          style: TextStyle(color: Colors.grey[700])),
                    ])
              ]),
            ),
            ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Dashboard'),
                onTap: () => Navigator.pop(context)),
            ListTile(
                leading: const Icon(Icons.qr_code),
                title: const Text('Generate QR'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/generate_qr');
                }),
            ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text('Attendance Records'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/attendance_overview');
                }),
            const Spacer(),
            ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/');
                }),
          ]),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [Color(0xFF6D28D9), Color(0xFF0EA5E9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hello, $name',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Manage your classes & attendance',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.9))),
                        ]),
                  ),
                  Column(children: [
                    _actionChip(
                        icon: Icons.picture_as_pdf,
                        label: 'Export PDF',
                        onTap: () {
                          showModalBottomSheet(
                              context: context,
                              builder: (_) {
                                return ListView.separated(
                                  padding: const EdgeInsets.all(12),
                                  itemCount: myCourses.length,
                                  separatorBuilder: (_, __) =>
                                  const Divider(),
                                  itemBuilder: (ctx, i) {
                                    final c = myCourses[i];
                                    return ListTile(
                                      title: Text(
                                          '${c['code']}  •  ${c['title']}'),
                                      trailing: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          _exportPdfMock(c['code']);
                                        },
                                        child: const Text('Export'),
                                      ),
                                    );
                                  },
                                );
                              });
                        },
                        start: const Color(0xFFE11D48),
                        end: const Color(0xFFFB923C)),
                    const SizedBox(height: 8),
                    _actionChip(
                        icon: Icons.qr_code_scanner,
                        label: 'Generate QR',
                        onTap: () {
                          Navigator.pushNamed(context, '/generate_qr');
                        },
                        start: const Color(0xFF06B6D4),
                        end: const Color(0xFF10B981)),
                  ])
                ]),
                const SizedBox(height: 18),
                const Text('My Courses',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: myCourses.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 12),
                    itemBuilder: (_, idx) =>
                        _courseTile(myCourses[idx]),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Recent Sessions',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recentSessions.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final s = recentSessions[i];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Container(
                            width: 220,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius:
                                BorderRadius.circular(14)),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(s['class'],
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(s['date'],
                                    style: TextStyle(
                                        color: Colors.white
                                            .withOpacity(0.85))),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('${s['students']} students',
                                        style: TextStyle(
                                            color: Colors.white
                                                .withOpacity(0.7),
                                            fontSize: 12)),
                                    Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: s['status'] == 'Live'
                                              ? Colors.green
                                              : Colors.orange,
                                          borderRadius:
                                          BorderRadius.circular(8)),
                                      child: Text(s['status'],
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12)),
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
