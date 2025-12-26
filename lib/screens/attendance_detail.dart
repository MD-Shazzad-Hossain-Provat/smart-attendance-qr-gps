// lib/screens/attendance_detail.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class AttendanceDetailScreen extends StatefulWidget {
  static const routeName = '/attendance_detail';
  const AttendanceDetailScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceDetailScreen> createState() => _AttendanceDetailScreenState();
}

class _AttendanceDetailScreenState extends State<AttendanceDetailScreen> {
  // Mock full dataset (in real app fetch from backend)
  final List<Map<String, dynamic>> _allRecords = [];
  bool _loading = true;
  bool _refreshing = false;

  // UI state
  String _query = '';
  String _sort = 'desc'; // 'desc' or 'asc'
  String _statusFilter = 'All'; // All, Present, Absent
  String _subjectFilter = 'All';
  DateTimeRange? _rangeFilter;

  // Pagination
  final int _pageSize = 12;
  int _page = 0;
  List<Map<String, dynamic>> _visibleRecords = [];

  // Subjects used for filter (from mock)
  final List<String> _subjects = ['AI', 'MAD', 'SPIC', 'DB'];

  @override
  void initState() {
    super.initState();
    _initialLoad();
  }

  // Create mock data
  void _createMockData() {
    _allRecords.clear();
    for (int i = 0; i < 120; i++) {
      final dt = DateTime.now().subtract(Duration(days: i));
      final subject = _subjects[i % _subjects.length];
      final present = (i % 5) != 0;
      _allRecords.add({
        'id': 'rec_$i',
        'date': dt,
        'subject': subject,
        'status': present ? 'Present' : 'Absent',
        'note': present ? 'Marked via QR' : 'Missed - Absent',
        'location': present ? 'Room 204' : null
      });
    }
  }

  Future<void> _initialLoad() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    _createMockData();
    _page = 0;
    _applyFilters(resetPage: true);
    setState(() => _loading = false);
  }

  Future<void> _onRefresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    // In real app: re-fetch remote data here
    _createMockData();
    _page = 0;
    _applyFilters(resetPage: true);
    setState(() => _refreshing = false);
  }

  // Filter / search / sort pipeline
  void _applyFilters({bool resetPage = false}) {
    if (resetPage) _page = 0;
    List<Map<String, dynamic>> temp = List.from(_allRecords);

    // Date range
    if (_rangeFilter != null) {
      temp = temp.where((r) {
        final d = r['date'] as DateTime;
        return (d.isAtSameMomentAs(_rangeFilter!.start) ||
            d.isAfter(_rangeFilter!.start)) &&
            (d.isAtSameMomentAs(_rangeFilter!.end) || d.isBefore(_rangeFilter!.end));
      }).toList();
    }

    // Subject filter
    if (_subjectFilter != 'All') {
      temp = temp.where((r) => r['subject'] == _subjectFilter).toList();
    }

    // Status filter
    if (_statusFilter != 'All') {
      temp = temp.where((r) => r['status'] == _statusFilter).toList();
    }

    // Search
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      temp = temp.where((r) {
        final s = '${r['subject']} ${r['status']} ${r['note'] ?? ''}'.toLowerCase();
        return s.contains(q);
      }).toList();
    }

    // Sort
    temp.sort((a, b) {
      final da = a['date'] as DateTime;
      final db = b['date'] as DateTime;
      return _sort == 'desc' ? db.compareTo(da) : da.compareTo(db);
    });

    // Pagination: slice up to pageSize * (page + 1)
    final limit = (_page + 1) * _pageSize;
    _visibleRecords = temp.take(limit).toList();
  }

  // Load more (pagination)
  void _loadMore() {
    setState(() {
      _page += 1;
      _applyFilters();
    });
  }

  // Utility to format date
  String _fmt(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }

  // Export current visible records to CSV and copy to clipboard
  Future<void> _exportToCsv() async {
    if (_visibleRecords.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('No records to export'),
      ));
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('id,date,subject,status,note,location');
    for (final r in _visibleRecords) {
      final id = r['id'];
      final date = (r['date'] as DateTime).toIso8601String();
      final subject = r['subject'];
      final status = r['status'];
      final note = r['note']?.toString().replaceAll(',', ' ') ?? '';
      final loc = r['location']?.toString().replaceAll(',', ' ') ?? '';
      buffer.writeln('$id,$date,$subject,$status,$note,$loc');
    }

    final csv = buffer.toString();
    await Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('CSV copied to clipboard'),
    ));
  }

  // Show detail modal for one record
  void _showDetail(Map<String, dynamic> record) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: MediaQuery.of(ctx).viewInsets,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(height: 4, width: 48, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.grey.shade400, borderRadius: BorderRadius.circular(4))),
                Row(
                  children: [
                    CircleAvatar(child: Text(record['subject'][0]), radius: 26),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record['subject'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(_fmt(record['date']), style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: (record['status'] == 'Present') ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(record['status'], style: TextStyle(color: (record['status'] == 'Present') ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.note),
                  title: const Text('Note'),
                  subtitle: Text(record['note'] ?? '-'),
                ),
                if (record['location'] != null) ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on),
                  title: const Text('Location'),
                  subtitle: Text(record['location']),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Example action: copy single record as JSON
                          final txt = jsonEncode({
                            'id': record['id'],
                            'date': (record['date'] as DateTime).toIso8601String(),
                            'subject': record['subject'],
                            'status': record['status'],
                            'note': record['note'],
                            'location': record['location']
                          });
                          Clipboard.setData(ClipboardData(text: txt));
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record copied')));
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Future: Add action to sync/flag or open edit
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Action placeholder')));
                        },
                        icon: const Icon(Icons.sync),
                        label: const Text('Flag'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // UI widgets
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (v) {
                _query = v;
                _applyFilters(resetPage: true);
                setState(() {});
              },
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search subject, status or note...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    _query = '';
                    _applyFilters(resetPage: true);
                    setState(() {});
                  },
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'date-range') {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now(),
                );
                _rangeFilter = picked;
                _applyFilters(resetPage: true);
                setState(() {});
              } else if (v == 'clear-range') {
                _rangeFilter = null;
                _applyFilters(resetPage: true);
                setState(() {});
              } else if (v == 'export') {
                await _exportToCsv();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'date-range', child: Text('Pick date range')),
              const PopupMenuItem(value: 'clear-range', child: Text('Clear date range')),
              const PopupMenuItem(value: 'export', child: Text('Export CSV (copy)')),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          // Status filter
          DropdownButton<String>(
            value: _statusFilter,
            items: ['All', 'Present', 'Absent'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) {
              _statusFilter = v ?? 'All';
              _applyFilters(resetPage: true);
              setState(() {});
            },
          ),
          const SizedBox(width: 12),
          // Subject filter
          DropdownButton<String>(
            value: _subjectFilter,
            items: ['All', ..._subjects].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) {
              _subjectFilter = v ?? 'All';
              _applyFilters(resetPage: true);
              setState(() {});
            },
          ),
          const Spacer(),
          // Sort toggle
          IconButton(
            tooltip: 'Sort by date',
            onPressed: () {
              _sort = (_sort == 'desc') ? 'asc' : 'desc';
              _applyFilters(resetPage: true);
              setState(() {});
            },
            icon: Icon(_sort == 'desc' ? Icons.arrow_downward : Icons.arrow_upward),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    final total = _visibleRecords.length;
    final present = _visibleRecords.where((r) => r['status'] == 'Present').length;
    final percent = total == 0 ? 0 : ((present / total) * 100).round();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Material(
        elevation: 0.6,
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).cardColor,
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(child: const Icon(Icons.check, size: 20), backgroundColor: Colors.green.shade50),
              const SizedBox(width: 12),
              Expanded(child: Text('Showing $total records • $percent% present', style: const TextStyle(fontWeight: FontWeight.w600))),
              TextButton(
                onPressed: () {
                  // Quick action: clear filters
                  _query = '';
                  _statusFilter = 'All';
                  _subjectFilter = 'All';
                  _rangeFilter = null;
                  _applyFilters(resetPage: true);
                  setState(() {});
                },
                child: const Text('Reset'),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_visibleRecords.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(child: Text('No records found', style: TextStyle(color: Colors.grey.shade600))),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _visibleRecords.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (ctx, idx) {
        if (idx == _visibleRecords.length) {
          // "Load more" tile
          final totalMatching = _computeTotalMatchingCount();
          final canLoadMore = _visibleRecords.length < totalMatching;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: canLoadMore
                ? OutlinedButton(
              onPressed: _loadMore,
              child: const Text('Load more'),
            )
                : Center(child: Text('End of records', style: TextStyle(color: Colors.grey.shade600))),
          );
        }
        final r = _visibleRecords[idx];
        final dt = r['date'] as DateTime;
        final present = r['status'] == 'Present';
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            onTap: () => _showDetail(r),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            leading: CircleAvatar(
              backgroundColor: present ? Colors.green.shade50 : Colors.red.shade50,
              child: Icon(present ? Icons.check : Icons.close, color: present ? Colors.green : Colors.red),
            ),
            title: Text(r['subject'], style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(_fmt(dt)),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(r['status'], style: TextStyle(color: present ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(r['note'] ?? '-', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  // Compute total count matching filters (for pagination)
  int _computeTotalMatchingCount() {
    List<Map<String, dynamic>> temp = List.from(_allRecords);
    if (_rangeFilter != null) {
      temp = temp.where((r) {
        final d = r['date'] as DateTime;
        return (d.isAtSameMomentAs(_rangeFilter!.start) ||
            d.isAfter(_rangeFilter!.start)) &&
            (d.isAtSameMomentAs(_rangeFilter!.end) || d.isBefore(_rangeFilter!.end));
      }).toList();
    }
    if (_subjectFilter != 'All') temp = temp.where((r) => r['subject'] == _subjectFilter).toList();
    if (_statusFilter != 'All') temp = temp.where((r) => r['status'] == _statusFilter).toList();
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      temp = temp.where((r) {
        final s = '${r['subject']} ${r['status']} ${r['note'] ?? ''}'.toLowerCase();
        return s.contains(q);
      }).toList();
    }
    return temp.length;
  }

  @override
  Widget build(BuildContext context) {
    // Re-apply filters whenever building (keeps UI consistent if state mutated externally)
    _applyFilters();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Details'),
        actions: [
          IconButton(onPressed: _onRefresh, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _exportToCsv, icon: const Icon(Icons.download)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _buildTopBar(),
              _buildFiltersRow(),
              if (_rangeFilter != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.date_range, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text('From: ${_rangeFilter!.start.toLocal().toString().split(' ')[0]}  —  To: ${_rangeFilter!.end.toLocal().toString().split(' ')[0]}')),
                      IconButton(
                        onPressed: () {
                          _rangeFilter = null;
                          _applyFilters(resetPage: true);
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      )
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              _buildStatsCard(),
              const SizedBox(height: 6),
              _buildList(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
