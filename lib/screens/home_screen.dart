// lib/screens/home_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  // Mock course list — later backend theke ashbe
  final List<Map<String, dynamic>> courses = [
    {"code": "CSE101", "title": "Introduction to Programming", "students": 42},
    {"code": "CSE203", "title": "Data Structures", "students": 38},
    {"code": "CSE307", "title": "Database Systems", "students": 45},
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _courseCard(Map<String, dynamic> course) {
    return FadeTransition(
      opacity: _fade,
      child: GestureDetector(
        onTap: () {
          // Course detail page e jabe — pore banabo
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    height: 55,
                    width: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B82F6), Color(0xFF6D28D9)],
                      ),
                    ),
                    child: const Icon(Icons.menu_book,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course["code"],
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          course["title"],
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Enrolled: ${course['students']}",
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: Colors.white70, size: 26),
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
    final app = Provider.of<dynamic>(context, listen: false);
    final name = app.userId.isNotEmpty ? app.userId : "User";

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                margin: EdgeInsets.zero,
                child: Row(
                  children: [
                    const CircleAvatar(
                        radius: 32, child: Icon(Icons.person, size: 35)),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(app.role == "teacher" ? "Teacher" : "Student",
                            style:
                            TextStyle(color: Colors.grey[700], fontSize: 13)),
                      ],
                    )
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text("Dashboard"),
                onTap: () => Navigator.pop(context),
              ),
              if (app.role == "teacher")
                ListTile(
                  leading: const Icon(Icons.qr_code),
                  title: const Text("Generate QR"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, "/generate");
                  },
                ),
              if (app.role == "student")
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text("Scan QR"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, "/scan");
                  },
                ),
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text("Attendance Records"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, "/attendance_overview");
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("Logout"),
                onTap: () {
                  app.logout();
                  Navigator.pushReplacementNamed(context, "/");
                },
              ),
            ],
          ),
        ),
      ),

      // TOP BAR + TITLE
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      // BACKGROUND + CONTENT
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6D28D9), Color(0xFF0EA5E9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, $name 👋",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  "Select a course to continue",
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.9), fontSize: 14),
                ),

                const SizedBox(height: 20),

                // COURSE LIST
                Expanded(
                  child: ListView.separated(
                    itemCount: courses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => _courseCard(courses[i]),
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
