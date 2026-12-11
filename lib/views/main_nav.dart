
import 'package:flutter/material.dart';

import '../components/navigation/bottom_nav_bar.dart';
// Import your screens
import 'home/home_screen.dart';
import 'explore.dart';

// We will add these screens when they are ready.
// import 'ai/ai_screen.dart';
// import 'compare/compare_screen.dart';
// import 'community/community_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;
  const MainNavigation({super.key, this.initialIndex=1,});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {

  late int currentIndex ;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }
   late final List<Widget> pages = [
    const Home(),
    const Explore(),
    //const AIAssistant(),
    //const Compare(),
    //const Community(),
  ];

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavBar(
        current: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
