
import 'package:flutter/material.dart';

import '../components/destination_details/destination_image_gallery.dart';
import '../components/destination_details/destination_header.dart';
import '../components/destination_details/popular_attraction.dart';
import '../components/destination_details/destination_weather.dart';
import '../components/destination_details/hotel_section.dart';
import '../components/destination_details/activity_section.dart';
import '../components/destination_details/destination_booking_button.dart';

import '../components/cards/hotel_card.dart';
import '../components/cards/activity_card.dart';

class DestinationDetailPage extends StatefulWidget {
  final String name;
  final String location;
  final String description;
  final String price;

  final List<String> images;
  final List<DestinationAttraction> attractions;

  final double temperature;
  final String condition;
  final String bestTime;

  final List<HotelCard> hotels;
  final List<ActivityCard> activities;

  final VoidCallback? onBookNow;
  final VoidCallback? onSeeHotels;
  final VoidCallback? onSeeActivities;

  const DestinationDetailPage({
    super.key,
    required this.name,
    required this.location,
    required this.description,
    required this.price,
    required this.images,
    required this.attractions,
    required this.temperature,
    required this.condition,
    required this.bestTime,
    required this.hotels,
    required this.activities,
    this.onBookNow,
    this.onSeeHotels,
    this.onSeeActivities,
  });

  @override
  State<DestinationDetailPage> createState() =>
      _DestinationDetailPageState();
}

class _DestinationDetailPageState
    extends State<DestinationDetailPage> {

  int selectedIndex = 0;
  bool isFavourite = false;

  // Layout constants
  static const double _heroHeight = 280;
  static const double _sheetTop = 250;
  static const double _heartSize = 46;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3E9),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF174A6E),
          ),
          onPressed: () => Navigator.pop(context),
        ),

        title: const Text(
          'Destination Details',
          style: TextStyle(
            color: Color(0xFF174A6E),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Stack(
          clipBehavior: Clip.none,
          children: [

            // Hero image
            SizedBox(
              height: _heroHeight,
              width: double.infinity,

              child: DestinationImage(
                images: widget.images,
                selectedIndex: selectedIndex,
              ),
            ),

            // White content sheet
            Padding(
              padding: const EdgeInsets.only(
                top: _sheetTop,
              ),

              child: Container(
                width: double.infinity,

                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),

                padding: const EdgeInsets.fromLTRB(
                  20, 18, 20, 24,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Destination thumbnail gallery
                    Container(
                      height: 76,
                      width: double.infinity,

                      padding: const EdgeInsets.all(7),

                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: 0.18,
                            ),
                            blurRadius: 9,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,

                        itemCount: widget.images.length,

                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 9),

                        itemBuilder: (context, index) {

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedIndex = index;
                              });
                            },

                            child: Container(
                              width: 78,

                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),

                                border: Border.all(
                                  color: selectedIndex == index
                                      ? const Color(0xFF174A6E)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),

                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),

                                // Supports local assets and network images
                                child: DestinationPhoto(
                                  image: widget.images[index],
                                  height: double.infinity,
                                  width: double.infinity,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Destination information
                    DestinationHeader(
                      name: widget.name,
                      location: widget.location,
                      description: widget.description,
                      price: widget.price,
                    ),

                    const SizedBox(height: 24),

                    // Popular attractions
                    PopularAttraction(
                      attractions: widget.attractions,

                      onAttractionTap: (attraction) {
                        // Attraction navigation will be added later.
                      },
                    ),

                    const SizedBox(height: 28),

                    // Weather information
                    DestinationWeather(
                      temperature: widget.temperature,
                      condition: widget.condition,
                      bestTime: widget.bestTime,
                    ),

                    const SizedBox(height: 24),

                    // Hotels and homestays
                    HotelSection(
                      hotels: widget.hotels,
                      onSeeMore: widget.onSeeHotels,
                    ),

                    const SizedBox(height: 24),

                    // Activities
                    ActivitySection(
                      activities: widget.activities,
                      onSeeMore: widget.onSeeActivities,
                    ),

                    const SizedBox(height: 28),

                    // Booking button
                    DestinationBookingButton(
                      onTap: widget.onBookNow ?? () {},
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Favourite heart button
            Positioned(
              top: _sheetTop - (_heartSize / 2),
              right: 18,

              child: GestureDetector(
                onTap: () {
                  setState(() {
                    isFavourite = !isFavourite;
                  });
                },

                child: Container(
                  height: _heartSize,
                  width: _heartSize,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: 0.15,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),

                  child: Icon(
                    isFavourite
                        ? Icons.favorite
                        : Icons.favorite_border,

                    color: const Color(0xFFB44336),
                    size: 25,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
