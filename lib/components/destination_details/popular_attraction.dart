import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../home/explore_card.dart';
import '../common/app_colors.dart';

//attraction data
class DestinationAttraction {
  final String name; 
  final String location;
  final String image;

  const DestinationAttraction({
    required this.name,
    required this.location,
    required this.image
  });
}
class PopularAttraction extends StatelessWidget{
  final List<DestinationAttraction> attractions;
  final Function(DestinationAttraction) onAttractionTap;
  final VoidCallback? onSeeMore;

  const PopularAttraction ({
    super.key,
    required this.attractions,
    required this.onAttractionTap,
    this.onSeeMore,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //section heading
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Popular Attractions',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            GestureDetector(
              onTap: onSeeMore,
              child: Row(
                children: [
                  Text(
                    'See More',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 10,
                    color:Colors.grey,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        //attraction cards
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: attractions.length,
            separatorBuilder: (context,index) =>
              const SizedBox(width:10),
              itemBuilder: (context,index) {
                final attraction = attractions[index];

                return ExploreCard(
                  name: attraction.name,
                  location:attraction.location,
                  image:attraction.image,
                  onTap: () => onAttractionTap(attraction),
                );
              },
          ),
        ),
      ],
    );
  }
}