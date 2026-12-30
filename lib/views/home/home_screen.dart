
import 'package:flutter/material.dart';

import '../../components/home/home_header.dart';
import '../../components/home/trip_banner.dart';
import '../../components/home/ai_assistant_section.dart';
import '../../components/home/explore_section.dart';
import '../../components/home/compare_banner.dart';
import '../trip_questions.dart';
import '../../components/home/booking_banner.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),

      body: SafeArea(
        child: Column(
          children: [

            // FIXED HEADER
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 19,
                vertical: 12,
              ),
              child: Header(),
            ),

            // SCROLLABLE HOME CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 19,
                  vertical: 12,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Plan a New Trip Banner
                    TripBanner(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TripQuestionnaire(
                              openedFromHome: true,
                            )
                          )
                        );
                      },
                    ),

                    const SizedBox(height: 25),

                    // AI Travel Assistant
                    const AISection(),

                    const SizedBox(height: 25),

                    // Explore Nepal
                    const ExploreSection(),

                    const SizedBox(height: 25),

                    // Compare Destinations
                    CompareBanner(
                      onTap: () {
                        // Connect Compare navigation here
                      },
                    ),

                    const SizedBox(height: 25),
                    //my bookings
                    const BookingBanner(),
                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
