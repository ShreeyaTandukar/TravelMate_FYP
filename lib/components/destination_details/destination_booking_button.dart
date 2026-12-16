import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class DestinationBookingButton extends StatefulWidget {
  final VoidCallback onTap;

  const DestinationBookingButton({
    super.key,
    required this.onTap,
  });

  @override
  State<DestinationBookingButton> createState() => _DestinationBookingButtonState();
}
class _DestinationBookingButtonState extends State<DestinationBookingButton> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isPressed ? 0.97: 1.0, 
      duration: const Duration(milliseconds: 150),
      child: GestureDetector(
        onTapDown: (_){
          setState(() => isPressed=true);
        },
        onTapUp: (_) {
          setState(() => isPressed = false);
          widget.onTap();
        },
        onTapCancel: () {
          setState(()=> isPressed = false);
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical:15),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha:0.2),
                blurRadius: 8,
                offset: const Offset(0,3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Explore Hotels & Activities',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      );
  }
}