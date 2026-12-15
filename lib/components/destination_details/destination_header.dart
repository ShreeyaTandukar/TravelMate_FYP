
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class DestinationHeader extends StatelessWidget {
  final String name;
  final String location;
  final String description;
  final String price;

  const DestinationHeader({
    super.key,
    required this.name,
    required this.location,
    required this.description,
    required this.price,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // destination name and price
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            Text(
              price,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),

        //location
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 17,
              color:Colors.black87,
            ),
            const SizedBox(width: 4),
            Text(
              location,
              style: GoogleFonts.inter(fontSize:12),
            ),
          ],
        ),
        const SizedBox(height:15),
        //description heading
        Text(
          'Description',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 7),

        Text(
          description,
         // maxLines:4,
         //overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 11,
            height: 1.5,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }

}