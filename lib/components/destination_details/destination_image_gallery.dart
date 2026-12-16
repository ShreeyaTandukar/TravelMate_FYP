import 'package:flutter/material.dart';

/// Hero image of the destination.
/// The favourite button now lives in the page's Stack so it can
/// straddle the top edge of the white sheet.
class DestinationImage extends StatelessWidget {
  final List<String> images;
  final int selectedIndex;

  const DestinationImage({
    super.key,
    required this.images,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    return Image.asset(
      images[selectedIndex],
      height: 280,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}