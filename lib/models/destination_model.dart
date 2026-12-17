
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
  //convert JSON received from FastAPI into Destination object.
  factory Destination.fromJson(Map<String,dynamic> json){
    return Destination(
      id: json['id'],
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      region: json['region'] ?? '',
      bestSeason: json['best_season'] ?? '',
      estimatedCost: json['estimated_cost'] ?? '',
      isHiddenGem: json['is_hidden_gem'] ?? false,
    );
  }
  //convert a Destination object into JSON
  Map<String, dynamic> toJson() {
    return{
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
