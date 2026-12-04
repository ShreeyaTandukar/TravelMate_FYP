class Destination {
  final int id;
  final String name;
  final String location;
  final String description;
  final double price;
  bool isFavaourite;

  Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.price,
    this.isFavaourite = false
  });
}