// lib/screens/scan_screen.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:geolocator/geolocator.dart';
import '../global_data.dart';   // 🔥 local students list

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  bool scanning = true;
  bool processing = false;
  bool success = false;

  String statusText = "Ready to scan";
  String lastPayload = "";

  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // LOCAL ATTENDANCE UPDATE (DEMO)
  void updateLocalAttendance() {
    students.shuffle();
    final s = students.first;

    s["present"] = (s["present"] ?? 0) + 1;
    s["history"].insert(0, {
      "date":
      "${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      "status": "Present",
    });

    print("UPDATED → ${s['name']}");
  }

  // -------------------------------------------------------------------------
  Future<void> handleScan(String raw) async {
    if (processing) return;

    setState(() {
      processing = true;
      statusText = "Processing QR...";
    });

    await Future.delayed(const Duration(milliseconds: 300));

    Map<String, dynamic> payload = {};

    // -------------------- DECODE QR --------------------
    try {
      payload = jsonDecode(utf8.decode(base64Decode(raw)));
    } catch (_) {
      setState(() {
        statusText = "Invalid QR";
        processing = false;
      });
      return;
    }

    lastPayload = jsonEncode(payload);

    // -------------------- VALIDATE TYPE --------------------
    if (payload['type'] != 'ATTENDANCE') {
      setState(() {
        statusText = "Not an attendance QR";
        processing = false;
      });
      return;
    }

    // -------------------- LOCATION CHECK --------------------
    setState(() => statusText = "Checking location...");

    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      setState(() {
        statusText = "Enable GPS location";
        processing = false;
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        statusText = "Location permanently denied";
        processing = false;
      });
      return;
    }

    final pos = await Geolocator.getCurrentPosition();

    const classLat = 23.8103;
    const classLon = 90.4125;
    const radius = 250;

    double dist =
    _distance(pos.latitude, pos.longitude, classLat, classLon);

    if (dist > radius) {
      setState(() {
        statusText = "Outside allowed area (${dist.toStringAsFixed(0)} m)";
        processing = false;
      });
      return;
    }

    // -------------------- SUCCESS --------------------
    updateLocalAttendance();

    setState(() {
      success = true;
      scanning = false;
      statusText = "Attendance recorded ✓";
      processing = false;
    });

    _anim.forward(from: 0);

    await Future.delayed(const Duration(milliseconds: 600));
    Navigator.pop(context, "updated");
  }

  // -------------------------------------------------------------------------
  double _distance(double lat1, double lon1, double lat2, double lon2) {
    const R = 6371000;
    final p1 = lat1 * pi / 180;
    final p2 = lat2 * pi / 180;
    final dp = (lat2 - lat1) * pi / 180;
    final dl = (lon2 - lon1) * pi / 180;

    final a = sin(dp / 2) * sin(dp / 2) +
        cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return R * c;
  }

  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan QR"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0EA5E9), Color(0xFF6D28D9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _header(),
                const SizedBox(height: 10),
                _scanner(),
                const SizedBox(height: 10),
                _statusBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const CircleAvatar(child: Text("S")),
        const SizedBox(width: 8),
        const Expanded(
          child: Text("Hello Student",
              style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _scanner() {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: MobileScanner(
          onDetect: (capture) {
            if (!scanning || processing) return;

            final barcode = capture.barcodes.first.rawValue;
            if (barcode != null && barcode.isNotEmpty) {
              scanning = false;
              statusText = "QR detected";
              handleScan(barcode);
            }
          },
        ),
      ),
    );
  }

  Widget _statusBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(statusText, style: const TextStyle(color: Colors.white)),
          if (lastPayload.isNotEmpty)
            Text("Payload: $lastPayload",
                style:
                const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
