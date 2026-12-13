
class Destination {
  final String name;
  final String location;
  final String description;
  final String image;
  final String region;
  final String bestSeason;
  final String estimatedCost;

  bool isFavourite;
  bool isSelectedForComparison;

  Destination({
    required this.name,
    required this.location,
    required this.description,
    required this.image,
    required this.region,
    required this.bestSeason,
    required this.estimatedCost,
    this.isFavourite = false,
    this.isSelectedForComparison = false,
  });
}
