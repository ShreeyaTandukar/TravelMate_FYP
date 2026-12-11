
import 'package:flutter/material.dart';

import '../components/navigation/bottom_nav_bar.dart';

import 'home/home_screen.dart';
import 'explore.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({
    super.key,
    this.initialIndex = 1,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {

  late int currentIndex;

  // Used to restart Home animation
  int homeKey = 0;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  late final List<Widget> pages = [
    Home(key: ValueKey(homeKey)),
    const Explore(),
  ];

  void changePage(int index) {
    if (index == currentIndex) return;

    setState(() {

      // Recreate Home when returning to it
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
