import '../models/destination.dart';

class DestinationService{
  List<Destination> getDestination() {
    return [
      Destination(
        id:1,
        name: 'Pokhara',
        location: 'Gandaki Province, Nepal',
        description: 'Abeautiful city known for lakes and mountain views.',
        price: 5000,
      ),
      Destination(
        id: 2,
        name: 'Kathmandu',
        location: 'Bagmati Province, Nepal',
        description: "Experience wildlife, jungle safaris, and nature.",
        price:3000,
      ),
    ];
  }
}