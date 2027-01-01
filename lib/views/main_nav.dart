
import 'package:flutter/material.dart';

import '../components/navigation/bottom_nav_bar.dart';

import 'home/home_screen.dart';
import 'explore.dart';
import 'chatbot_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int currentIndex;

  int homeKey = 0;

  late List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      Home(key: ValueKey(homeKey)),
      const Explore(),
      ChatbotScreen(),
      const ComingSoonPage(
        title: 'Compare Destinations',
        description: 'Compare Nepal destinations and find your perfect trip.',
        icon: Icons.compare_arrows_rounded,
      ),
      const ComingSoonPage(
        title: 'My Bookings',
        description: 'Your hotel bookings will appear here.',
        icon: Icons.hotel_outlined,
      ),
    ];

    currentIndex = widget.initialIndex.clamp(0, pages.length - 1).toInt();
  }

  void changePage(int index) {
    if (index < 0 || index >= pages.length) return;

    if (index == currentIndex) return;

    setState(() {
      if (index == 0) {
        homeKey++;
        pages[0] = Home(key: ValueKey(homeKey));
      }

      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavBar(
        current: currentIndex,
        onTap: changePage,
      ),
    );
  }
}

class ComingSoonPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const ComingSoonPage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 65,
                color: const Color(0xFF174A6E),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF174A6E),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Coming Soon!',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFC99543),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
