// lib/screens/attendance_overview.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'student_detail.dart';

class AttendanceOverviewScreen extends StatefulWidget {
  static const routeName = '/attendance_overview';
  const AttendanceOverviewScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceOverviewScreen> createState() =>
      _AttendanceOverviewScreenState();
}

class _AttendanceOverviewScreenState extends State<AttendanceOverviewScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;

  // 🔥 Student-wise static + history
  final List<Map<String, dynamic>> students = [
    {
      "name": "Mimi",
      "present": 12,
      "total": 16,
      "history": [
        {"date": "12/12/2025", "status": "Present"},
        {"date": "11/12/2025", "status": "Absent"},
        {"date": "10/12/2025", "status": "Present"},
      ]
    },
    {
      "name": "Arif",
      "present": 10,
      "total": 16,
      "history": [
        {"date": "12/12/2025", "status": "Present"},
        {"date": "11/12/2025", "status": "Present"},
        {"date": "10/12/2025", "status": "Absent"},
      ]
    },
    {
      "name": "Ayan",
      "present": 14,
      "total": 16,
      "history": [
        {"date": "12/12/2025", "status": "Present"},
        {"date": "11/12/2025", "status": "Present"},
        {"date": "10/12/2025", "status": "Present"},
      ]
    },
    {
      "name": "Habib",
      "present": 15,
      "total": 16,
      "history": [
        {"date": "12/12/2025", "status": "Present"},
        {"date": "11/12/2025", "status": "Present"},
        {"date": "10/12/2025", "status": "Present"},
      ]
    },
    {
      "name": "Mahfuz",
      "present": 11,
      "total": 16,
      "history": [
        {"date": "12/12/2025", "status": "Absent"},
        {"date": "11/12/2025", "status": "Present"},
        {"date": "10/12/2025", "status": "Absent"},
      ]
    },
  ];

  late AnimationController _animController;
  late Animation<double> _anim;

  double _overallPercent = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _anim = CurvedAnimation(
        parent: _animController, curve: Curves.easeOutCubic);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    // Calculate overall attendance
    int totalPresent =
    students.fold(0, (sum, s) => sum + (s["present"] as int));
    int totalClasses =
    students.fold(0, (sum, s) => sum + (s["total"] as int));

    _overallPercent =
    totalClasses == 0 ? 0 : (totalPresent / totalClasses) * 100;

    _animController.forward();
    setState(() => _loading = false);
  }

  // -------------------------------------------------------------------
  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.group_outlined, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Attendance Summary (Students)",
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text("Semester attendance record",
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // GAUGE
  Widget _buildGauge() {
    return SizedBox(
      height: 170,
      child: Center(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            final value =
                _anim.value * (_overallPercent.clamp(0, 100) / 100);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(140, 140),
                  painter: _RingPainter(value),
                  child: SizedBox(
                    width: 140,
                    height: 140,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${_overallPercent.round()}%',
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('Overall',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${students.fold(0, (a, s) => a + s["present"] as int)}'
                      ' / '
                      '${students.fold(0, (a, s) => a + s["total"] as int)} classes',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              ],
            );
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // STUDENT CARDS
  Widget _buildStudentCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: students.map((s) {
          final name = s["name"];
          final present = s["present"];
          final total = s["total"];
          final percent = ((present / total) * 100).round();

          return Material(
            elevation: 0.5,
            borderRadius: BorderRadius.circular(12),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        StudentDetailScreen(studentData: s),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade50,
                child: Text(name[0]),
              ),
              title: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('$present / $total  •  $percent%'),
              trailing: SizedBox(
                width: 80,
                child: LinearProgressIndicator(
                  value: present / total,
                  minHeight: 8,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // -------------------------------------------------------------------
  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance Overview")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildGauge(),
            _buildStudentCards(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------
// GAUGE RING PAINTER
class _RingPainter extends CustomPainter {
  final double fraction;
  _RingPainter(this.fraction);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 12.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - stroke;

    final bgPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final fgPaint = Paint()
      ..shader = SweepGradient(
        colors: [Colors.green, Colors.lightGreenAccent],
        startAngle: -3.14 / 2,
        endAngle: -3.14 / 2 + (6.28 * fraction),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        -3.14 / 2, 6.28 * fraction, false, fgPaint);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
