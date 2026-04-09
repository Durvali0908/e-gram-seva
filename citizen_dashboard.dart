import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/app_drawer.dart';
import '../config.dart';
import 'post_complaint.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../language/app_language.dart';

class CitizenDashboard extends StatefulWidget {
  final String username;
  final String email;
  final int userId; // 👈 ADD

  const CitizenDashboard({
    super.key,
    required this.username,
    required this.email,
    required this.userId, // 👈 ADD
  });

  @override
  State<CitizenDashboard> createState() => _CitizenDashboardState();
}

class _CitizenDashboardState extends State<CitizenDashboard> {
  // ================= ADD NEW COMPLAINT =================
  String formatDate(String? dateString) {
    if (dateString == null) return "";

    final date = DateTime.parse(dateString);
    return "${date.day}/${date.month}/${date.year}";
  }

  // ================= GOOGLE MAP =================
  List complaints = [];
  Future<void> _openGoogleMap(String lat, String lon) async {
    if (lat == "N/A" || lon == "N/A") return;

    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lon",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch map');
    }
  }

  // databse connection....

  Future<void> fetchComplaints() async {
    try {
      final response = await http.get(
        Uri.parse("${Config.baseUrl}/get_complaints"),
      );

      ///print("STATUS CODE: ${response.statusCode}");
      //print("RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          complaints = data;
        });

        // print("COMPLAINT COUNT: ${complaints.length}");
      } else {
        //print("API ERROR");
      }
    } catch (e) {
      print("FETCH ERROR: $e");
    }
  }

  // ================= LIKE =================
  Future<void> toggleLike(int complaintId) async {
    final response = await http.post(
      Uri.parse("${Config.baseUrl}/toggle_like"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"complaint_id": complaintId, "user_id": widget.userId}),
    );

    if (response.statusCode == 200) {
      fetchComplaints(); // refresh UI
    }
  }

  Future<int> fetchLikeCount(int complaintId) async {
    final response = await http.get(
      Uri.parse("${Config.baseUrl}/like_count/$complaintId"),
    );

    final data = jsonDecode(response.body);
    return data["like_count"];
  }

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  // ================= TRANSLATE STATUS =================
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
  // ================= COMMENTS =================

  void openCommentSection(int complaintId) {
    final lang = Provider.of<AppLanguage>(context, listen: false);
    TextEditingController controller = TextEditingController();
    List comments = [];
    bool isLoading = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> loadComments() async {
              final response = await http.get(
                Uri.parse("${Config.baseUrl}/get_comments/$complaintId"),
              );

              if (response.statusCode == 200) {
                comments = jsonDecode(response.body);
              }

              isLoading = false;
              setModalState(() {});
            }

            // 👇 Load only once
            if (isLoading) {
              loadComments();
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                height: 450,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      lang.translate("comments"),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Expanded(
                      child: isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : comments.isEmpty
                          ? Center(child: Text(lang.translate("no_comments")))
                          : ListView.builder(
                              itemCount: comments.length,
                              itemBuilder: (context, i) {
                                return ListTile(
                                  leading: const Icon(Icons.person),
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        comments[i]["username"],
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(comments[i]["text"]),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller,
                            decoration: InputDecoration(
                              hintText: lang.translate("write_comment"),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: () async {
                            if (controller.text.trim().isEmpty) return;

                            final response = await http.post(
                              Uri.parse("${Config.baseUrl}/add_comment"),
                              headers: {"Content-Type": "application/json"},
                              body: jsonEncode({
                                "complaint_id": complaintId,
                                "user_id": widget.userId,
                                "comment_text": controller.text.trim(),
                              }),
                            );

                            if (response.statusCode == 200) {
                              controller.clear();
                              isLoading = true;
                              setModalState(() {});
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppLanguage>(context);
    return Scaffold(
      drawer: AppDrawer(
        username: widget.username,
        email: widget.email,
        role: "Citizen",
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF43C6AC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [
              // ===== HEADER =====
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: Color(0xFF1E3C72)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        lang.translate("citizen_dashboard"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ===== COMPLAINT LIST =====
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: complaints.isEmpty
                      ? Center(child: Text(lang.translate("no_complaints")))
                      : ListView.builder(
                          itemCount: complaints.length,
                          itemBuilder: (context, index) {
                            final complaint = complaints[index];

                            return Card(
                              margin: const EdgeInsets.all(12),
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // LEFT SIDE
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            complaint["category"] ?? "",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF1E3C72),
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          GestureDetector(
                                            onTap: () => _openGoogleMap(
                                              complaint["latitude"] ?? "N/A",
                                              complaint["longitude"] ?? "N/A",
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  color: Colors.red,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  lang.translate(
                                                    "view_location",
                                                  ),
                                                  style: TextStyle(
                                                    color: Colors.blue,
                                                    decoration: TextDecoration
                                                        .underline,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          Text(
                                            complaint["address"] ?? "",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          Text(
                                            "${lang.translate("posted_on")}: ${formatDate(complaint["created_at"])}",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),

                                          const SizedBox(height: 4),

                                          Text(
                                            "${lang.translate("status")}: ${translateStatus(lang, complaint["status"])}",
                                          ),

                                          if (complaint["status"] ==
                                                  "Resolved" &&
                                              complaint["resolved_at"] != null)
                                            Text(
                                              "${lang.translate("resolved_on")}: ${formatDate(complaint["resolved_at"])}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.green,
                                              ),
                                            ),
                                          const SizedBox(height: 8),

                                          FutureBuilder<int>(
                                            future: fetchLikeCount(
                                              complaint["id"],
                                            ),
                                            builder: (context, snapshot) {
                                              final likeCount =
                                                  snapshot.data ?? 0;

                                              return Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.favorite,
                                                      color: Colors.red,
                                                    ),
                                                    onPressed: () => toggleLike(
                                                      complaint["id"],
                                                    ),
                                                  ),
                                                  Text(likeCount.toString()),

                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.comment,
                                                    ),
                                                    onPressed: () =>
                                                        openCommentSection(
                                                          complaint["id"],
                                                        ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    // RIGHT SIDE IMAGE
                                    complaint["image_path"] != null &&
                                            complaint["image_path"]
                                                .toString()
                                                .isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            child: Image.network(
                                              "${Config.baseUrl}/uploads/${complaint["image_path"]}",
                                              width: 100,
                                              height: 100,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : const SizedBox(),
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
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E3C72),
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostComplaintPage(userId: widget.userId),
            ),
          );

          // 👇 Refresh after returning
          fetchComplaints();
        },
      ),
    );
  }
}
