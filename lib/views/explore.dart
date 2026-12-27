
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';
import '../components/common/search.dart';
import '../components/cards/destination_cards.dart';
import '../models/destination_model.dart';
import '../components/home/home_header.dart';
import '../components/cards/interest_card.dart';
import '../data/explore_interest.dart';
import '../views/destination_detail_view.dart';
import '../services/destination_service.dart';
import '../components/cards/hotel_card.dart';
import '../components/cards/activity_card.dart';
import '../components/destination_details/popular_attraction.dart';
import '../models/destination_details_model.dart';

class Explore extends StatefulWidget {
  const Explore({super.key});

  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  final TextEditingController searchController =
      TextEditingController();

  final DestinationService destinationService =
      DestinationService();

  // Destinations fetched from backend
  List<Destination> allDestinations = [];

  bool isLoadingDestinations = true;
  String? destinationError;

  String selectedRegion = 'All Nepal';
  String searchQuery = '';

  final List<String> regions = [
    "All Nepal",
    "Mountains",
    "Hills",
    "Terai",
  ];

  @override
  void initState() {
    super.initState();
    _loadDestinations();
  }

  // Fetch destinations from FastAPI
  Future<void> _loadDestinations() async {
    setState(() {
      isLoadingDestinations = true;
      destinationError = null;
    });

    try {
      final result =
          await destinationService.getDestinations();

      if (!mounted) return;

      setState(() {
        allDestinations = result;
        isLoadingDestinations = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingDestinations = false;
        destinationError = e.toString();
      });
    }
  }

  // Get destination gallery images
 
  // Fetch and display complete destination details
  Future<void> _openDestinationDetails(
    Destination destination,
  ) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Loading destination details...'),
        duration: Duration(seconds: 30),
      ),
    );

    try {
      // Fetch destination details from FastAPI
      final details = await destinationService
          .getDestinatioinDetails(destination.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      // Convert backend attractions into UI objects
      final attractions = details.attractions.map((attraction) {
        return DestinationAttraction(
          name: attraction.name,
          location: details.location,
          image: attraction.image ?? '',
        );
      }).toList();

      // Combine hotels and homestays
      

    // Combine hotels and homestays
final List<AccommodationDetail> allAccommodations = [
  ...details.hotels,
  ...details.homestays,
];

final List<HotelCard> hotelCards =
    allAccommodations.map((AccommodationDetail hotel) {
  return HotelCard(
    name: hotel.name,
    location: hotel.address,
    image: hotel.image ?? '',
    price: 'Price unavailable',
    rating: hotel.rating,
    onTap: () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${hotel.name} details will be available soon'),
        ),
      );
    },
  );
}).toList();

      // Convert backend activities into ActivityCard objects
      final activities = details.activities.map((activity) {
        return ActivityCard(
          name: activity.title,
          location: details.location,
          image: activity.imageUrl ?? '',
          prices: activity.pricePerPerson > 0
              ? 'NPR ${activity.pricePerPerson.toStringAsFixed(0)}'
              : 'Price unavailable',
          category: activity.category,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${activity.title} details will be available soon.',
                ),
              ),
            );
          },
        );
      }).toList();

      // Open the existing destination detail page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DestinationDetailPage(
            name: details.name,
            location: details.location,
            description: details.description,
            price: details.estimatedCost,

            // Images fetched from destination_images table
            images: details.galleryImages,

            // Database attractions
            attractions: attractions,

            // Temporary weather values until weather API integration
            temperature: 20.0,
            condition: 'Partly Cloudy',

            bestTime: details.bestSeason,

            // Database accommodations
            hotels: hotelCards,

            // Database activities
            activities: activities,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not load destination details. Please try again.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );

      debugPrint('Destination details error: $e');
    }
  }


  // Get selected destinations for comparison
  List<Destination> get selectedDestinations {
    return allDestinations
        .where((destination) =>
            destination.isSelectedForComparison)
        .toList();
  }

  // Filter destinations by region and search
  List<Destination> get filteredDestination {
    return allDestinations.where((destination) {
      final matchesRegion =
          selectedRegion == 'All Nepal' ||
          destination.region.toLowerCase() ==
              selectedRegion.toLowerCase();

      final matchesSearch = destination.name
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      return matchesRegion && matchesSearch;
    }).toList();
  }

  // Regular destinations only
  List<Destination> get regularDestinations {
    return filteredDestination
        .where((destination) =>
            !destination.isHiddenGem)
        .toList();
  }

  // Hidden gems only
  List<Destination> get hiddenGems {
    return filteredDestination
        .where((destination) =>
            destination.isHiddenGem)
        .toList();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Toggle destination comparison selection
  void toggleComparison(Destination destination) {
    setState(() {
      if (destination.isSelectedForComparison) {
        destination.isSelectedForComparison = false;
      } else {
        if (selectedDestinations.length >= 3) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'You can compare up to 3 destinations at a time.',
              ),
            ),
          );
          return;
        }

        destination.isSelectedForComparison = true;
      }
    });
  }

  // Floating comparison bar
  Widget _buildCompareBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${selectedDestinations.length} destinations selected',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Ready to compare your destinations?',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Compare page will be connected next!',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Compare Now'),
                  SizedBox(width: 6),
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Destination loading and error states
  Widget _buildDestinationStatus() {
    if (isLoadingDestinations) {
      return const SizedBox(
        height: 250,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (destinationError != null) {
      return SizedBox(
        height: 250,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              Text(
                'Could not load destinations.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadDestinations,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // Display destination cards
  Widget _buildDestinationContent(
      List<Destination> destinations) {
    if (destinations.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 25),
        child: Center(
          child: Text('No destinations found'),
        ),
      );
    }

    return SizedBox(
      height: 340,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        separatorBuilder: (_, _) =>
            const SizedBox(width: 15),
        itemBuilder: (context, index) {
          final currentDestination = destinations[index];

          return DestinationCards(
            destination: currentDestination,
            onTap: () {
              _openDestinationDetails(currentDestination);
            },
            isSelectedForComparison:
                currentDestination.isSelectedForComparison,
            onCompare: () {
              toggleComparison(currentDestination);
            },
            
          );
        },
      ),
    );
  }

  // Discover Destinations section
  Widget _buildRegularDestinationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Discover Destinations',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${regularDestinations.length} places',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        _buildDestinationContent(regularDestinations),
      ],
    );
  }

  // Hidden Gems section
  Widget _buildHiddenGemsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hidden Gems',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            Text(
              '${hiddenGems.length} places',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        Text(
          'Discover Nepal’s lesser-known treasures.',
          style: GoogleFonts.inter(
            fontSize: 12,
            color: AppColors.text.withValues(alpha: 0.7),
          ),
        ),

        const SizedBox(height: 15),

        _buildDestinationContent(hiddenGems),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // Show comparison bar only when destinations are selected
      bottomNavigationBar:
          selectedDestinations.isNotEmpty
              ? _buildCompareBar()
              : null,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Header(),

              const SizedBox(height: 25),

              // Main heading
              Text(
                'Explore Nepal',
                style: GoogleFonts.poppins(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Find your next unforgettable adventure.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.text.withValues(alpha: 0.7),
                ),
              ),

              const SizedBox(height: 23),

              // Search bar
              SearchBars(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),

              const SizedBox(height: 25),

              // Region selection
              Text(
                'Explore by Region',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 13),

              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: regions.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: 9),
                  itemBuilder: (context, index) {
                    final region = regions[index];
                    final isSelected =
                        selectedRegion == region;

                    return ChoiceChip(
                      label: Text(region),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          selectedRegion = region;
                        });
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: GoogleFonts.inter(
                        fontSize: 11,
                        color: isSelected
                            ? Colors.white
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    );
                  },
                ),
              ),

              const SizedBox(height: 27),

              // Destination sections
              if (isLoadingDestinations ||
                  destinationError != null)
                _buildDestinationStatus()
              else ...[
                // Regular destinations
                _buildRegularDestinationsSection(),

                const SizedBox(height: 27),

                // Hidden gems
                _buildHiddenGemsSection(),
              ],

              const SizedBox(height: 27),

              // Explore by Interest heading
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Explore by Interest',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    '${interests.length} interests',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Interest Cards
              SizedBox(
                height: 280,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: interests.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: 15),
                  itemBuilder: (context, index) {
                    final currentInterest =
                        interests[index];

                    return InterestCard(
                      interest: currentInterest,
                      onTap: () {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(
                              '${currentInterest.name} selected!',
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 27),

              // Footer heading
              Text(
                'Your next adventure awaits!',
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Discover beautiful places, unique experiences '
                'and unforgettable moments across Nepal.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.text,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
