
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Top row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            // Logo
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.secondary,
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Notification and profile
            Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 5),

                const CircleAvatar(
                  radius: 17,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 19),
        //Greeting
        Text(
          'Good morning, Explorer!',
          style: GoogleFonts.poppins(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 3),

        
        //Subtitle
        Text(
          'Ready for your next adventure in Nepal?',
          style: GoogleFonts.inter(
            fontSize: 11.5,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
