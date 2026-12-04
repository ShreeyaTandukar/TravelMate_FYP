import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../services/destination_service.dart';

class DestinationController extends ChangeNotifier {
  final DestinationService _service = DestinationService();

  List<Destination> destinations = [];

  void loadDestinations() {
    destinations = _service.getDestination();
    notifyListeners();
  }
  void toggleFavourite(int id) {
    final destination = destinations.firstWhere(
      (destination) => destination.id == id,
    );
    destination.isFavaourite = !destination.isFavaourite;

    notifyListeners();
  }
}