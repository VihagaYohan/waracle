class Cake {
  final String title;
  final String description;
  final String imageUrl;

  const Cake(
      {required this.title, required this.description, required this.imageUrl});

  factory Cake.fromJson(Map<String, dynamic> json) {
    return Cake(
      title: json['title'] as String? ?? '',
      description: json['desc'] as String? ?? '',
      imageUrl: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'desc': description,
      'image': imageUrl,
    };
  }
}
