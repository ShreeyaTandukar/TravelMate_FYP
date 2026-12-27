class Destination {
  final int id;
  final String name;
  final String location;
  final String description;
  final String image;
  final String region;
  final String bestSeason;
  final String estimatedCost;
  final bool isHiddenGem;

  bool isFavourite;
  bool isSelectedForComparison;

  Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.image,
    required this.region,
    required this.bestSeason,
    required this.estimatedCost,
    this.isFavourite = false,
    this.isHiddenGem = false,
    this.isSelectedForComparison = false,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    final imageUrl = json['image']?.toString() ?? '';

    // Temporary debugging
    print('Destination: ${json['name']}');
    print('Image received from API: $imageUrl');

    return Destination(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: imageUrl,
      region: json['region']?.toString() ?? '',
      bestSeason: json['best_season']?.toString() ?? '',
      estimatedCost: json['estimated_cost']?.toString() ?? '',
      isHiddenGem: json['is_hidden_gem'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'description': description,
      'image': image,
      'region': region,
      'best_season': bestSeason,
      'estimated_cost': estimatedCost,
      'is_hidden_gem': isHiddenGem,
    };
  }
}