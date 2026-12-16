import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class HotelCard extends StatelessWidget{
  final String name;
  final String location;
  final String image;
  final String price;
  final double rating;
  final VoidCallback onTap;

  const HotelCard({
    super.key,
    required this.name,
    required this.location,
    required this.image,
    required this.price,
    required this.rating,
    required this.onTap
  });

  @override
  Widget build(BuildContext context){
    return GestureDetector(
      onTap: onTap,
      child:Container(
        width: 190,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow:[
            BoxShadow(
              color: Colors.black.withValues(aipha:0.08),
              blurRadius: 6,
              offset: const Offset(0,3),
            ),
          ],
        ),
        child: Column(
          crossAxis  
        )
      )
    ) 
  }

}