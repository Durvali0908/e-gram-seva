import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';
import 'staff_view_complaints.dart';
import 'post_complaint.dart';
import 'package:provider/provider.dart';
import '../language/app_language.dart';

class StaffDashboard extends StatelessWidget {
  final String username;
  final String email;
  final int userId; // ADD THIS

  const StaffDashboard({
    super.key,
    required this.username,
    required this.email,
    required this.userId, // ADD THIS
  });

  @override
  Widget build(BuildContext context) {
      final lang = Provider.of<AppLanguage>(context);
    return Scaffold(
      // ================= DRAWER =================
      drawer: AppDrawer(username: username, email: email, role: "Staff"),

      // ================= BODY =================
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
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

                    const SizedBox(width: 8),

                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.admin_panel_settings,
                        color: Color(0xFF1E3C72),
                      ),
                    ),

                    const SizedBox(width: 10),

                     Expanded(
                      child: Text(
                        lang.translate("staff_dashboard"),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Icon(Icons.notifications, color: Colors.white),
                  ],
                ),
              ),

              // ===== MAIN CONTENT =====
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${lang.translate("welcome")}, $username 👋",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const SizedBox(height: 30),

                       Text(
                        lang.translate("staff_controls"),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      // ===== VIEW COMPLAINTS =====
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.report),
                          title:  Text(lang.translate("view_complaints")),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StaffViewComplaints(),
                              ),
                            );
                          },
                        ),
                      ),

                      // ===== RESOLVE PAGE (Redirect Same Page) =====
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.assignment_turned_in),
                          title: Text(lang.translate("resolve_complaints")),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StaffViewComplaints(),
                              ),
                            );
                          },
                        ),
                      ),

                      // ===== ANALYTICS =====
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.analytics),
                          title: Text(lang.translate("complaint_analytics")),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StaffViewComplaints(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // ================= POST COMPLAINT (STAFF CAN ALSO POST) =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1E3C72),
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostComplaintPage(userId: userId),
            ),
          );
        },
      ),
    );
  }
}
