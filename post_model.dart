class PostModel {
  String imagePath;
  String location;
  String category;
  bool isLiked;
  List<String> comments;

  PostModel({
    required this.imagePath,
    required this.location,
    required this.category,
    this.isLiked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}
