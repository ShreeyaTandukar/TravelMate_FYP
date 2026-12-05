class Destination {
  final String name;
  final String location;
  final String description;
  final String image;
  final String region;
  final String bestSeason;
  final String estimatedCost;

  const Destination({
    required this.name,
    required this.location,
    required this.description,
    required this.image,
    required this.region,
    required this.bestSeason,
    required this.estimatedCost,
  });
}
const List <Destination> destination = [
  Destination(
    name: 'Pokhara',
    location: 'Gandaki Provice',
    description: "Pokhara is one of the most beautiful and popular tourist destinations in Nepal, known for its stunning natural scenery, peaceful lakes, and breathtaking views of the Himalayan mountain range. Surrounded by mountains such as the Annapurna and Machhapuchhre (Fishtail), the city offers a perfect combination of natural beauty, adventure, and relaxation. Visitors can enjoy boating on Phewa Lake, explore the World Peace Pagoda, visit Davis Falls and Gupteshwor Cave, or experience exciting activities such as paragliding, trekking, and zip-lining. With its pleasant atmosphere, beautiful landscapes, and variety of attractions, Pokhara is an ideal destination for travellers seeking adventure, relaxation, and memorable experiences.",
    image: 'assets/images/pokhara.png',
    region: 'Hill',
    bestSeason: 'Autumn',
    estimatedCost: 'NPR 15,000',
  ),
Destination(
    name: 'Kathmandu',
    location: 'Bagmati Province',
    description: 'Kathmandu is the capital city of Nepal and a vibrant destination known for its rich history, cultural heritage, ancient temples, and traditional architecture. The city is home to famous UNESCO World Heritage Sites such as Pashupatinath Temple, Boudhanath Stupa, Swayambhunath Stupa, and Kathmandu Durbar Square. Visitors can explore traditional markets, experience local festivals, discover Nepali art and culture, and enjoy a variety of traditional cuisines. With its unique blend of ancient traditions and modern city life, Kathmandu offers travellers a memorable cultural and historical experience.',
    image: 'assets/images/kathmandu.png',
    region: 'Hills',
    bestSeason: 'Spring',
    estimatedCost: 'NPR 12,000',
  ),
  Destination(
    name: 'Chitwan',
    location: 'Bagmati Province',
    description: 'Chitwan is a popular tourist destination in southern Nepal, famous for its rich wildlife, lush forests, and natural beauty. It is home to Chitwan National Park, a UNESCO World Heritage Site where visitors can experience jungle safaris and observe wildlife such as one-horned rhinoceroses, Bengal tigers, elephants, and various species of birds. Travellers can also enjoy canoeing, birdwatching, nature walks, and cultural experiences with the local Tharu community. With its diverse wildlife, peaceful surroundings, and exciting outdoor activities, Chitwan is an ideal destination for nature lovers, wildlife enthusiasts, and adventure seekers.',
    image: 'assets/images/chitwan.png',
    region: 'Terai',
    bestSeason: 'Winter',
    estimatedCost: 'NPR 10,000',
  ),
  Destination(
    name: 'Mustang',
    location: 'Gandaki Province',
    description: 'Mustang is a spectacular destination in the Himalayan region of Nepal, known for its dramatic landscapes, unique desert-like scenery, ancient monasteries, and Tibetan-influenced culture. Surrounded by mountains and deep valleys, the region offers breathtaking views of the Himalayas and a peaceful atmosphere for travellers. Visitors can explore the ancient walled city of Lo Manthang, discover traditional villages, visit historic monasteries, and experience trekking and mountain adventures. With its distinctive landscapes, rich cultural heritage, and remote mountain settlements, Mustang is an ideal destination for travellers seeking adventure, cultural exploration, and a unique Himalayan experience.',
    image: 'assets/images/mustang.png',
    region: 'Mountains',
    bestSeason: 'Spring',
    estimatedCost: 'NPR 25,000',
  ),
];