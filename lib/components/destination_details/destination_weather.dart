import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class DestinationWeather extends StatelessWidget {
  final double temperature;
  final String condition;
  final String bestTime;
  final IconData weatherIcon;

  const DestinationWeather({
    super.key,
    required this.temperature,
    required this.condition,
    required this.bestTime,
    this.weatherIcon = Icons.wb_sunny_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4F4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weather & Best Time to Visit',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Icon(
                weatherIcon,
                size: 38,
                color: AppColors.secondary,
              ),
              const SizedBox(width:12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${temperature.toStringAsFixed(1)}°C',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    condition,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white),
          const SizedBox(height:8),

          Row(
            children:[
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
                size:19,
              ),
              const SizedBox(width:8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best Time To Visit',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color:Colors.grey.shade600,
                      ),


                    ),
                    Text(
                      bestTime,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color:AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}