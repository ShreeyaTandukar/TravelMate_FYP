import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/interest_model.dart';
import '../common/app_colors.dart';

class InterestCard extends StatefulWidget {
  final Interest interest;
  final VoidCallback onTap;

  const InterestCard({
    super.key,
    required this.interest,
    required this.onTap,
  });
  @override
  State<InterestCard> createState() => _InterestCardState();
  }
  class _InterestCardState extends State<InterestCard>{
   bool _isPressed = false;

   @override
  Widget build(BuildContext context){
    return Listener(
      onPointerDown:(_){
        setState(() => _isPressed =true);
      },
      onPointerUp: (_) {
        setState(()=> _isPressed = false);
      },
      onPointerCancel: (_){
        setState(()=> _isPressed = false);
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: _buildCard(),
        ),
      ),
    );
  }
  Widget _buildCard() {
    final interest = widget.interest;
    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0,5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Interest image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
            child: Image.asset(
              interest.image,
              height:135,
              width: double.infinity,
              fit:BoxFit.cover,
              errorBuilder:(context,error,stackTrace){
                return Container(
                  height: 135,
                  width:double.infinity,
                  color: AppColors.primary.withValues(alpha:0.12),
                  child: const Icon(
                    Icons.landscape,
                    size: 35,
                    color:AppColors.primary,
                  ),
                );
              },
            ),
          ),
          //Interest information
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:[
                  Text(
                    interest.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 9),
                   Text(
                      interest.description,
                      maxLines:5,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.text,
                      ),
                    ),
                  
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Explore',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight:FontWeight.w700,
                          color: AppColors.terracotta,
                        ),
                      ),
                      const SizedBox(width:5),
                      const Icon(
                        Icons.arrow_forward,
                        size: 15,
                        color: AppColors.terracotta,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}