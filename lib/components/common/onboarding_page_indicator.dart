
import 'package:flutter/material.dart';

import 'app_colors.dart';

class OnboardingPageIndicator extends StatelessWidget {
  final int totalPages;
  final int currentPage;

  const OnboardingPageIndicator({
    super.key,
    required this.totalPages,
    required this.currentPage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        totalPages,
        (index) {
          final isSelected = currentPage == index;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            margin: const EdgeInsets.only(right: 7),
            height: 5,
            width: isSelected ? 30 : 12,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.secondary
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
          );
        },
      ),
    );
  }
}
