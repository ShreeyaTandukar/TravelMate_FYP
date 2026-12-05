import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/destination_data.dart';
import '../common/app_colors.dart';

class DestinationCards extends StatelessWidget {
    final Destination destination;
    final VoidCallback onTap;
    const DestinationCards({
        super.key,
        required this.destination,
        required this.onTap,
    });
    @override
    Widget build(BuildContext context){
        return GestureDetector(
            onTap: onTap,
            child: Container(
                width: 230,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha:0.08),
                            blurRadius: 12,
                            offset: const Offset(0,5),
                        ),
                    ],
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:[
                        ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20),
                            ),
                            child: Image.asset(
                                destination.image,
                                height: 135,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder:(context, error, stackTrace){
                                    return Container(
                                        height: 135,
                                        color: AppColors.primary.withValues(alpha:0.12),
                                        child: const Icon(
                                            Icons.landscape,
                                            size: 24,
                                            color: AppColors.primary,
                                        ),
                                    );
                                },
                            ),
                        ),
                        Padding(
                            padding: const EdgeInsets.all(13),
                            
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children:[
                                        Text(
                                            destination.name,
                                            style: GoogleFonts.poppins(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                            ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                            destination.location,
                                            style: GoogleFonts.inter(
                                                fontSize: 11,
                                                color: Colors.grey.shade600,
                                            ),
                                        ),
                                        const SizedBox(height: 9),
                                        Text(
                                            destination.description,
                                            maxLines:5,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                                fontSize: 11,
                                                height: 1.4,
                                                color: AppColors.text,
                                            ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                            'fROM ${destination.estimatedCost}',
                                            style: GoogleFonts.inter(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.terracotta,
                                            ),
                                        ),
                                    ],
                                ),
                            
                        ),
                    ],
                ),
            ),
        );
    }
}