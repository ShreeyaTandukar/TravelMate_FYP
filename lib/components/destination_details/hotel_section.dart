import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import '../cards/hotel_card.dart';

class HotelSection extends StatelessWidget {
  final List<HotelCard> hotels;
  final VoidCallback? onSeeMore;
  const HotelSection({
    super.key,
    required this.hotels,
    this.onSeeMore,
  });
  @override
  Widget build(BuildContext context){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hotel & Homestays',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            GestureDetector(
              onTap: onSeeMore,
              child: Text(
                'See More >',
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
            itemCount: hotels.length,
            separatorBuilder: (_,_) => 
              const SizedBox(width: 12),
            itemBuilder: (context,index){
              return hotels[index];
            },),
        ),
      ],
    );
  }
}
