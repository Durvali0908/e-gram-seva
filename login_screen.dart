import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/otp_service.dart';
import '../config.dart';
import 'citizen_dashboard.dart';
import 'staff_dashboard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../language/app_language.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController loginMobileController = TextEditingController();
  final TextEditingController loginPassController = TextEditingController();

  bool isLoginMode = true;
  bool otpSent = false;
  String generatedOtp = "";
  String selectedRole = "citizen";

  // ================= OTP =================

  void sendOtp() {
    final lang = Provider.of<AppLanguage>(context, listen: false);
    if (mobileController.text.length != 10) {
      showMessage(lang.translate("enter_valid_mobile"));
      return;
    }

    generatedOtp = OtpService.generateOtp();

    setState(() {
      otpSent = true;
    });

    showMessage("OTP: $generatedOtp");
  }

  // ================= REGISTER (BACKEND CONNECTED) =================

  Future<void> register() async {
    final lang = Provider.of<AppLanguage>(context, listen: false);
    if (otpController.text != generatedOtp) {
      showMessage(lang.translate("invalid_otp"));
      return;
    }

    if (usernameController.text.isEmpty ||
        mobileController.text.isEmpty ||
        passwordController.text.isEmpty) {
      showMessage(lang.translate("fill_all_fields"));
      return;
    }

    final response = await http.post(
      Uri.parse("${Config.baseUrl}/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": usernameController.text.trim(),
        "mobile": mobileController.text.trim(),
        "role": selectedRole.toLowerCase(),
        "password": passwordController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      showMessage(lang.translate("registration_success"));

      // Clear everything
      usernameController.clear();
      mobileController.clear();
      passwordController.clear();
      otpController.clear();

      setState(() {
        otpSent = false;
        isLoginMode = true; // 👈 THIS switches to Login UI
      });
    } else {
      showMessage(lang.translate("registration_failed"));
    }
  }

  // ================= LOGIN (BACKEND CONNECTED) =================

  Future<void> login() async {
    final lang = Provider.of<AppLanguage>(context, listen: false);

    final response = await http.post(
      Uri.parse("${Config.baseUrl}/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "mobile": loginMobileController.text.trim(),
        "password": loginPassController.text.trim(),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt("user_id", data["user_id"]);
      await prefs.setString("username", data["name"]);
      await prefs.setString("role", data["role"]);
      print("LOGIN RESPONSE: $data");
      navigateToDashboard(data["role"], data["name"], data["user_id"]);
    } else {
      showMessage(lang.translate("invalid_credentials"));
    }
  }

  // ================= NAVIGATION =================

  void navigateToDashboard(String role, String username, int userId) {
    Widget page;

    if (role.trim().toLowerCase() == "citizen") {
      page = CitizenDashboard(username: username, email: "", userId: userId);
    } else if (role.trim().toLowerCase() == "staff") {
      page = StaffDashboard(username: username, email: "", userId: userId);
    } else {
      // fallback
      page = CitizenDashboard(username: username, email: "", userId: userId);
    }

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppLanguage>(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298), Color(0xFF43C6AC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    lang.translate("app_name"),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => isLoginMode = true),
                        child: Text(
                          lang.translate("login"),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isLoginMode
                                ? const Color(0xFF1E3C72)
                                : Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () => setState(() => isLoginMode = false),
                        child: Text(
                          lang.translate("register"),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: !isLoginMode
                                ? const Color(0xFF1E3C72)
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  if (isLoginMode) ...[
                    TextField(
                      controller: loginMobileController,
                      decoration: InputDecoration(
                        hintText: lang.translate("mobile"),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: loginPassController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: lang.translate("password"),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3C72),
                        ),
                        child: Text(lang.translate("login")),
                      ),
                    ),
                  ] else ...[
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole, // NOT initialValue
                      items: const [
                        DropdownMenuItem(
                          value: "citizen",
                          child: Text("Citizen"),
                        ),
                        DropdownMenuItem(value: "staff", child: Text("Staff")),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedRole = value!;
                        });
                      },
                      decoration: InputDecoration(
                        labelText: lang.translate("select_role"),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: mobileController,
                      maxLength: 10,
                      decoration: InputDecoration(
                        hintText: lang.translate("mobile"),
                      ),
                    ),

                    ElevatedButton(
                      onPressed: sendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3C72),
                      ),
                      child: Text(lang.translate("send_otp")),
                    ),

                    if (otpSent) ...[
                      TextField(
                        controller: otpController,
                        decoration: InputDecoration(
                          hintText: lang.translate("enter_otp"),
                        ),
                      ),
                      TextField(
                        controller: usernameController,
                        decoration: InputDecoration(
                          hintText: lang.translate("username"),
                        ),
                      ),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: lang.translate("password"),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3C72),
                          ),
                          child: Text(lang.translate("register")),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
