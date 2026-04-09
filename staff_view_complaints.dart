import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'package:provider/provider.dart';
import '../language/app_language.dart';

class StaffViewComplaints extends StatefulWidget {
  const StaffViewComplaints({super.key});

  @override
  State<StaffViewComplaints> createState() => _StaffViewComplaintsState();
}

class _StaffViewComplaintsState extends State<StaffViewComplaints> {
  List complaints = [];

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    final response = await http.get(
      Uri.parse("${Config.baseUrl}/staff_complaints"),
    );

    if (response.statusCode == 200) {
      setState(() {
        complaints = jsonDecode(response.body);
      });
    }
  }

  // ================= STATUS TRANSLATION =================
  String translateStatus(AppLanguage lang, String status) {
    switch (status) {
      case "Pending":
        return lang.translate("pending");
      case "In Progress":
        return lang.translate("in_progress");
      case "Resolved":
        return lang.translate("resolved");
      default:
        return status;
    }
  }

  // ================= UPDATE STATUS =================
  Future<void> updateStatus(int complaintId, String newStatus) async {
    await http.post(
      Uri.parse("${Config.baseUrl}/update_status"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"complaint_id": complaintId, "status": newStatus}),
    );

    fetchComplaints();
  }

  Widget buildActionButton(Map complaint, AppLanguage lang) {
    String status = complaint["status"];

    if (status == "Pending") {
      return ElevatedButton(
        onPressed: () => updateStatus(complaint["id"], "In Progress"),
        child: Text(lang.translate("start_work")),
      );
    }

    if (status == "In Progress") {
      return ElevatedButton(
        onPressed: () => updateStatus(complaint["id"], "Resolved"),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        child: Text(lang.translate("mark_resolved")),
      );
    }

    return const SizedBox(); // No button if resolved
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppLanguage>(context);
    int total = complaints.length;
    int pending = complaints.where((c) => c["status"] == "Pending").length;
    int progress = complaints.where((c) => c["status"] == "In Progress").length;
    int resolved = complaints.where((c) => c["status"] == "Resolved").length;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.translate("staff_dashboard")),
        backgroundColor: const Color(0xFF1E3C72),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF43C6AC)],
          ),
        ),
        child: Column(
          children: [
            // ===== STATS =====
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  statCard(lang.translate("total"), total),
                  statCard(lang.translate("pending"), pending),
                  statCard(lang.translate("in_progress"), progress),
                  statCard(lang.translate("resolved"), resolved),
                ],
              ),
            ),

            // ===== LIST =====
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                child: ListView.builder(
                  itemCount: complaints.length,
                  itemBuilder: (context, index) {
                    final c = complaints[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c["category"],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "${lang.translate("address")}: ${c["address"]}",
                            ),
                            Text(
                              "${lang.translate("status")}: ${translateStatus(lang, c["status"])}",
                            ),

                            const SizedBox(height: 10),

                            buildActionButton(c, lang),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statCard(String title, int value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title),
          Text(
            value.toString(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
