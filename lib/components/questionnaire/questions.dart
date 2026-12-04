import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';

class Questions extends StatelessWidget {
  final String questions;
  final String description;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const Questions({
    super.key,
    required this.questions,
    required this.description,
    required this.options,
    required this.selected,
    required this.onSelected,
  }) ;

  @override
  Widget build(BuildContext contexts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //Question title
        Text(
          questions,
          style: GoogleFonts.inter(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),

        //Question descriptions
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 22),

        //Options
        ...options.map((option){
          final bool isSelected = selected == option;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),

            child: InkWell(
              onTap: () => onSelected(option),
              borderRadius: BorderRadius.circular(14),

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.secondary.withValues(alpha: 0.10): Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected? AppColors.secondary: Colors.grey.shade300,
                    width: isSelected? 1.6: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        option,
                        style:GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: isSelected?FontWeight.w600: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: isSelected? AppColors.secondary: Colors.grey.shade400,
                      size: 21
                    ),
                  ],),
              ),
            ),
          );
        }),
      ],
    );
  }
}