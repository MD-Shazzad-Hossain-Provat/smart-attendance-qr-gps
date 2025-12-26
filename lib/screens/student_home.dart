// lib/screens/student_home.dart
import 'dart:async';
import 'package:flutter/material.dart';

class StudentHomeScreen extends StatefulWidget {
  static const routeName = '/student_home';
  const StudentHomeScreen({Key? key}) : super(key: key);

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  bool _refreshing = false;
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  // Mock user + attendance data
  final Map<String, String> _student = {
    'name': 'Sazzad',
    'id': '0242220005101226',
    'course': 'CSE - 63_D'
  };

  List<Map<String, dynamic>> _recentAttendance = [];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // simulate initial data load
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    // populate mock attendance
    _recentAttendance = List.generate(6, (i) {
      final isPresent = i % 3 != 0;
      return {
        'date': DateTime.now().subtract(Duration(days: i)),
        'subject': ['AI', 'MAD', 'SPIC', 'DB'][i % 4],
        'status': isPresent ? 'Present' : 'Absent',
        'note': isPresent ? 'Marked via QR' : 'Missed'
      };
    });
    _controller.forward();
    setState(() => _loading = false);
  }

  Future<void> _onRefresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(seconds: 1));
    // In real app: re-fetch from backend
    _recentAttendance.shuffle();
    setState(() => _refreshing = false);
    if (!_controller.isCompleted) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Helper to format Date
  String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    return '$d/$m/$y';
  }

  Widget _buildHeader(BuildContext context) {
    return FadeTransition(
      opacity: _fadeIn,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Hero(
              tag: 'student-avatar',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // open profile
                    Navigator.pushNamed(context, '/profile');
                  },
                  borderRadius: BorderRadius.circular(36),
                  child: CircleAvatar(
                    radius: 34,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      _student['name']!.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 26,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    _student['name'] ?? 'Student',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_student['course']} • ID: ${_student['id']}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[400],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                // quick settings/profile shortcut
                Navigator.pushNamed(context, '/profile');
              },
              icon: const Icon(Icons.more_vert),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {
        'title': 'Scan to Mark',
        'icon': Icons.qr_code_scanner,
        'route': '/scan',
        'color': Colors.blue
      },
      {
        'title': 'My Attendance',
        'icon': Icons.history,
        'route': '/attendance_detail',
        'color': Colors.deepPurple
      },
      {
        'title': 'Timetable',
        'icon': Icons.schedule,
        'route': '/timetable',
        'color': Colors.teal
      },
      {
        'title': 'My Profile',
        'icon': Icons.person,
        'route': '/profile',
        'color': Colors.orange
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _loading
            ? SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, __) => Container(
              width: 140,
              decoration: BoxDecoration(
                color: Colors.grey.shade800, // changed from shade850
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: 3,
          ),
        )
            : SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) {
              final a = actions[i];
              return _QuickActionCard(
                title: a['title'] as String,
                icon: a['icon'] as IconData,
                color: a['color'] as Color,
                onTap: () {
                  Navigator.pushNamed(context, a['route'] as String);
                },
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: actions.length,
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceOverview(BuildContext context) {
    // quick stats - in real app compute from API
    final total = _recentAttendance.length;
    final present = _recentAttendance.where((e) => e['status'] == 'Present').length;
    final percent = total == 0 ? 0 : ((present / total) * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Material(
        elevation: 0.8,
        borderRadius: BorderRadius.circular(14),
        color: Theme.of(context).cardColor,
        child: Container(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.check_circle, color: Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Attendance Overview',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$present of $total present • $percent% attendance',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/attendance_detail'),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('View'),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentList(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_recentAttendance.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Text(
            'No attendance history yet.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _recentAttendance.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, i) {
        final item = _recentAttendance[i];
        final isPresent = item['status'] == 'Present';
        return Dismissible(
          key: ValueKey(item['date'].toString() + item['subject']),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete_forever, color: Colors.white),
          ),
          onDismissed: (_) {
            setState(() {
              _recentAttendance.removeAt(i);
            });
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Record removed')));
          },
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: isPresent ? Colors.green[50] : Colors.red[50],
                child: Icon(isPresent ? Icons.check : Icons.close,
                    color: isPresent ? Colors.green : Colors.red),
              ),
              title: Text(
                item['subject'],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${_formatDate(item['date'] as DateTime)} • ${item['note']}',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: Text(
                item['status'],
                style: TextStyle(
                  color: isPresent ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(context, '/attendance_detail', arguments: item);
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/scan'),
        label: const Text('Scan QR'),
        icon: const Icon(Icons.qr_code_scanner),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 120,
                automaticallyImplyLeading: false,
                backgroundColor: theme.scaffoldBackgroundColor,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: Colors.transparent,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _buildHeader(context),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(child: _buildQuickActions(context)),
              SliverToBoxAdapter(child: _buildAttendanceOverview(context)),
              // Recent heading
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      Text('Recent Attendance', style: theme.textTheme.titleMedium),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/attendance_detail');
                        },
                        child: const Text('See all'),
                      )
                    ],
                  ),
                ),
              ),

              // Recent list
              SliverToBoxAdapter(child: _buildRecentList(context)),

              // Some bottom spacing
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    Key? key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: brightness == Brightness.dark ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  )),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}
