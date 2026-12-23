
import 'package:flutter/material.dart';

/// Reusable destination photo widget.
/// Supports both local assets and online image URLs.
class DestinationPhoto extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit fit;

  const DestinationPhoto({
    super.key,
    required this.image,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // Check for an empty image
    if (image.isEmpty) {
      return _placeholder();
    }

    // Check whether the image is an online URL
    final bool isNetworkImage =
        image.startsWith('https://') ||
        image.startsWith('http://');

    return Image(
      image: isNetworkImage
          ? NetworkImage(image)
          : AssetImage(image) as ImageProvider,

      height: height,
      width: width,
      fit: fit,

      // Show placeholder if image fails to load
      errorBuilder: (context, error, stackTrace) {
        return _placeholder();
      },
    );
  }

  // Placeholder for missing images
  Widget _placeholder() {
    return Container(
      height: height,
      width: width,
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey,
          size: 35,
        ),
      ),
    );
  }
}


/// Main hero image of the destination.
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

    // Handle empty image list
    if (images.isEmpty ||
        selectedIndex < 0 ||
        selectedIndex >= images.length) {
      return Container(
        height: 280,
        width: double.infinity,
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 40,
          ),
        ),
      );
    }

    return DestinationPhoto(
      image: images[selectedIndex],
      height: 280,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}
