import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../language/app_language.dart';
import 'package:provider/provider.dart';

class PostComplaintPage extends StatefulWidget {
  final int userId;
  const PostComplaintPage({super.key, required this.userId});

  @override
  State<PostComplaintPage> createState() => _PostComplaintPageState();
}

class _PostComplaintPageState extends State<PostComplaintPage> {
  XFile? _image;
  Uint8List? _webImageBytes;
  String _selectedCategory = "Garbage";
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  Position? _currentPosition;

  final List<String> categories = [
    "Garbage",
    "Drainage",
    "Water",
    "Road",
    "Streetlight",
  ];

  // ================= LOCATION =================

  Future<void> _getLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      // 🌍 Call OpenStreetMap API
      final url =
          "https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String address = data["display_name"];

        setState(() {
          _addressController.text = address;
        });
      } else {
        _addressController.text =
            "Lat: ${position.latitude}, Lon: ${position.longitude}";
      }
    } catch (e) {
      print("LOCATION ERROR: $e");
    }
  }
  // ================= OPEN GOOGLE MAP =================

  Future<void> _openGoogleMap() async {
    if (_currentPosition == null) return;

    final lat = _currentPosition!.latitude;
    final lon = _currentPosition!.longitude;

    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lon",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Fluttertoast.showToast(msg: "Could not open Google Maps");
    }
  }

  // ================= IMAGE PICKER =================

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      if (kIsWeb) {
        _webImageBytes = await pickedFile.readAsBytes();
      }

      setState(() {
        _image = pickedFile;
      });

      await _getLocation();
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Open Camera"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Open Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // ================= CATEGORY TRANSLATION =================
  String translateCategory(AppLanguage lang, String category) {
    switch (category) {
      case "Garbage":
        return lang.translate("garbage");
      case "Drainage":
        return lang.translate("drainage");
      case "Water":
        return lang.translate("water");
      case "Road":
        return lang.translate("road");
      case "Streetlight":
        return lang.translate("streetlight");
      default:
        return category;
    }
  }
  // ================= SUBMIT =================

  Future<void> _submitComplaint() async {
    if (_image == null || _currentPosition == null) {
      Fluttertoast.showToast(msg: "Upload image & allow location");
      return;
    }

    final response = await http.post(
      Uri.parse("${Config.baseUrl}/add_complaint"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": widget.userId, // temporarily hardcoded (we improve later)
        "category": _selectedCategory,
        "description": _descController.text.trim(),
        "latitude": _currentPosition!.latitude.toString(),
        "longitude": _currentPosition!.longitude.toString(),
        "address": _addressController.text,
        "image": base64Encode(await _image!.readAsBytes()),
      }),
    );

    final data = jsonDecode(response.body);

    if (data["status"] == "success") {
      Fluttertoast.showToast(msg: "Complaint Submitted ✅");
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: "Failed to submit");
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<AppLanguage>(context);
    return Scaffold(
      appBar: AppBar(title: Text(lang.translate("post_complaint"))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGE SECTION
            GestureDetector(
              onTap: _showImageOptions,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _image == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 40),
                          SizedBox(height: 10),
                          Text(lang.translate("tap_to_upload_image")),
                        ],
                      )
                    : kIsWeb
                    ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                    : Image.network(_image!.path, fit: BoxFit.cover),
              ),
            ),

            const SizedBox(height: 20),

            // LOCATION DISPLAY
            GestureDetector(
              onTap: _currentPosition == null ? null : _openGoogleMap,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentPosition == null
                            ? lang.translate("location_detect")
                            : "Lat: ${_currentPosition!.latitude}, "
                                  "Lon: ${_currentPosition!.longitude}\n"
                                  "${lang.translate("tap_google_maps")}",
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ADDRESS SECTION
            Text(
              lang.translate("detected_address"),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: _addressController,
              readOnly: true,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: lang.translate("location_detect"),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // CATEGORY
            Text(
              lang.translate("select_category"),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              items: categories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat,
                      child: Text(translateCategory(lang, cat)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // DESCRIPTION
            Text(
              lang.translate("description"),
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: lang.translate("describe_issue"),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _submitComplaint,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: Text(lang.translate("post_complaint")),
            ),
          ],
        ),
      ),
    );
  }
}
