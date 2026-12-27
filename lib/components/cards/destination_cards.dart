
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/destination_model.dart';
import '../common/app_colors.dart';

class DestinationCards extends StatefulWidget {
  final Destination destination;
  final VoidCallback onTap;
  final VoidCallback? onCompare;
  final bool isSelectedForComparison;
  final double width;

  const DestinationCards({
    super.key,
    required this.destination,
    required this.onTap,
    this.onCompare,
    this.isSelectedForComparison = false,
    this.width = 230,
  });

  @override
  State<DestinationCards> createState() => _DestinationCardsState();
}
Widget _buildImagePlaceholder() {
  return Container(
    height: 135,
    width: double.infinity,
    color: AppColors.primary.withValues(alpha: 0.12),
    child: const Icon(
      Icons.landscape,
      size: 30,
      color: AppColors.primary,
    ),
  );
}

class _DestinationCardsState extends State<DestinationCards> {
  bool _isPressed = false;

  Widget _buildDestinationImage(String imagePath) {
  if (imagePath.isEmpty) {
    return _buildImagePlaceholder();
  }

  if (imagePath.startsWith('http://') ||
      imagePath.startsWith('https://')) {
    return Image.network(
      imagePath,
      height: 135,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return Container(
          height: 135,
          width: double.infinity,
          color: AppColors.primary.withValues(alpha: 0.08),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Destination image URL: $imagePath');
        debugPrint('Destination image error: $error');

        return _buildImagePlaceholder();
      },
    );
  }

  return Image.asset(
    imagePath,
    height: 135,
    width: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      debugPrint('Asset image error: $error');
      return _buildImagePlaceholder();
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        setState(() => _isPressed = true);
      },
      onPointerUp: (_) {
        setState(() => _isPressed = false);
      },
      onPointerCancel: (_) {
        setState(() => _isPressed = false);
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
    final destination = widget.destination;
    final isSelected = widget.isSelectedForComparison;
    final imagePath = destination.image.trim();

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Destination image and comparison button
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: _buildDestinationImage(imagePath),
              ),

              // Compare button
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: widget.onCompare,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isSelected ? 'Added' : 'Compare',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Destination information
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

                  Expanded(
                    child: Text(
                      destination.description,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.text,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'From ${destination.estimatedCost}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.terracotta,
                    ),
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
