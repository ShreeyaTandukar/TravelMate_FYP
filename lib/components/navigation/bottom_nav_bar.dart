import 'package:flutter/material.dart';
import '../common/app_colors.dart';

class NavBar extends StatelessWidget {
  final int current;
  final Function(int) onTap;

  const NavBar({
    super.key,
    required this.current,
    required this.onTap,
  });
  static const List<IconData> icons = [
    Icons.home_rounded,
    Icons.explore_outlined,
    Icons.auto_awesome,
    Icons.confirmation_num_outlined,
    Icons.people_outline_rounded,
  ];
  static const List<String> labels = [
    'Home',
    'Explore',
    'AI Assistant',
    'Compare',
    'Community',
  ];
  @override
  Widget build(BuildContext context){
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0,-3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: current,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey.shade500,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          elevation: 0,
          showUnselectedLabels: true,
          items: List.generate(
            icons.length, 
            (index) => BottomNavigationBarItem(
              icon: Icon(icons[index], size: 22),
              label: labels[index],
               ),
               ),

        ),
      ),
    );
  }
}