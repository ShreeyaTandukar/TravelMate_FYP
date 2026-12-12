import 'package:flutter/material.dart';
import '../../components/common/app_colors.dart';
import '../../components/home/home_header.dart';
import '../../components/home/trip_banner.dart';
import '../../components/home/ai_assistant_section.dart';
import '../../components/home/explore_section.dart';
import '../../components/home/compare_banner.dart';
import '../../components/home/community_section.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 19,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //header
              const Header(),
              const SizedBox(height: 25),
              //plan a new trip banner
              TripBanner(onTap: () {
                
              }),
              const SizedBox(height: 28),
              //AI Assistant section
              const AISection(),
              const SizedBox(height: 28),
              const ExploreSection(),
              const SizedBox(height: 28),
              CompareBanner(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Compare destinations coming soon!'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              CommunitySection(),
            ],
          )
        ))
    );
  }
}