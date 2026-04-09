//import 'dart:io';
import 'package:flutter/material.dart';
import 'post_complaint.dart'; // IMPORTANT IMPORT

class ComplaintFeedPage extends StatefulWidget {
  final int userId; // 👈 ADD THIS

  const ComplaintFeedPage({
    super.key,
    required this.userId, // 👈 ADD THIS
  });

  @override
  State<ComplaintFeedPage> createState() => _ComplaintFeedPageState();
}

class _ComplaintFeedPageState extends State<ComplaintFeedPage> {
  List<Map<String, dynamic>> complaints = [];

  // Add new complaint

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(title: const Text("Community Feed"), centerTitle: true),

      body: complaints.isEmpty
          ? const Center(
              child: Text(
                "No complaints posted yet.",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: complaints.length,
              itemBuilder: (context, index) {
                final item = complaints[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IMAGE SECTION
                      if (item["image"] != null)
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Image.file(
                            item["image"],
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),

                      // CONTENT SECTION
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // CATEGORY
                            Text(
                              item["category"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // DESCRIPTION
                            Text(
                              item["description"] ?? "",
                              style: const TextStyle(fontSize: 14),
                            ),

                            const SizedBox(height: 8),

                            // LOCATION
                            Text(
                              "Lat: ${item["lat"] ?? "-"}, Lon: ${item["lon"] ?? "-"}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // TIME
                            Text(
                              item["time"] != null
                                  ? item["time"].toString()
                                  : "",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

      // ADD BUTTON
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostComplaintPage(userId: widget.userId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
