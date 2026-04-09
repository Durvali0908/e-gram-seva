import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';

class FarmerDashboard extends StatelessWidget {
  final String username;
  final String email;

  const FarmerDashboard({
    super.key,
    required this.username,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ COMMON DRAWER
      drawer: AppDrawer(username: username, email: email, role: "Farmer"),

      // ================= BODY =================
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
              // ===== HEADER WITH MENU BUTTON =====
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    // MENU BUTTON
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                    ),

                    const SizedBox(width: 5),

                    // ICON
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.agriculture, color: Colors.green),
                    ),

                    const SizedBox(width: 10),

                    // TITLE
                    const Expanded(
                      child: Text(
                        "Farmer Dashboard",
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
                        "Welcome, $username 👋",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "Email: $email",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        "Farmer Services",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.local_florist),
                          title: const Text("Crop Management"),
                          onTap: () {},
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.water_drop),
                          title: const Text("Irrigation Status"),
                          onTap: () {},
                        ),
                      ),

                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.store),
                          title: const Text("Market Prices"),
                          onTap: () {},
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
    );
  }
}
