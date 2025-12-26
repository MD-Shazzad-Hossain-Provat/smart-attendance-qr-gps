import 'package:flutter/material.dart';

class StudentDetailScreen extends StatelessWidget {
  final Map<String, dynamic> studentData;

  const StudentDetailScreen({Key? key, required this.studentData})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final name = studentData["name"];
    final present = studentData["present"];
    final total = studentData["total"];
    final percent = ((present / total) * 100).round();

    final List<Map<String, dynamic>> history =
        studentData["history"] ?? []; // full history list

    return Scaffold(
      appBar: AppBar(title: Text("$name – Attendance Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SUMMARY CARD
            Material(
              elevation: 1,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text("Present: $present / $total"),
                    Text("Percentage: $percent%"),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: present / total,
                      minHeight: 10,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text("Attendance History",
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // HISTORY LIST
            Column(
              children: history.map((h) {
                final date = h["date"];
                final status = h["status"];
                final bool present = status == "Present";

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                      present ? Colors.green.shade100 : Colors.red.shade100,
                      child: Text(present ? "P" : "A"),
                    ),
                    title: Text(date),
                    trailing: Text(
                      status,
                      style: TextStyle(
                        color: present ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            )
          ],
        ),
      ),
    );
  }
}
