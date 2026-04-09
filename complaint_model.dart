class Complaint {
  String id;
  String category;
  String location;
  String lat;
  String lon;
  int likes;
  List<Map<String, String>> comments;
  String status; // Pending, In Progress, Resolved
  String postedBy;
  final String imagePath;
  final String address;
  List<String> likedBy;

  Complaint({
    required this.id,
    required this.category,
    required this.location,
    required this.lat,
    required this.lon,
    this.likes = 0,
    this.comments = const [],
    this.status = "Pending",
    required this.postedBy,
    required this.imagePath, // NEW
    required this.address,
    required this.likedBy,
  });
}
