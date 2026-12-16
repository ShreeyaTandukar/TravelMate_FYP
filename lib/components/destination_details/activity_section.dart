
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import '../cards/activity_card.dart';

class ActivitySection extends StatelessWidget {
  final List<ActivityCard> activities;
  final VoidCallback? onSeeMore;

  const ActivitySection({
    super.key,
    required this.activities,
    this.onSeeMore,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Things to Do',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),

            GestureDetector(
              onTap: onSeeMore,
              child: Text(
                'See More  >',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: activities.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return activities[index];
            },
          ),
        ),
      ],
    );
  }
}
