
class DestinationGalleryImage {
  final int id;
  final String imageUrl;
  final bool isPrimary;

  DestinationGalleryImage({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
  });

  factory DestinationGalleryImage.fromJson(Map<String, dynamic> json) {
    return DestinationGalleryImage(
      id: json['id'] ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      isPrimary: json['is_primary'] ?? false,
    );
  }
}

class AttractionDetail {
  final int id;
  final String name;
  final String category;
  final String description;
  final String? image;
  final double entryFee;

  AttractionDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    this.image,
    required this.entryFee,
  });

  factory AttractionDetail.fromJson(Map<String, dynamic> json) {
    return AttractionDetail(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString(),
      entryFee: double.tryParse(
        json['entry_fee']?.toString() ?? '0',
      ) ?? 0,
    );
  }
}

class AccommodationDetail {
  final int id;
  final String name;
  final String address;
  final String description;
  final double rating;
  final String? image;
  final String accommodationType;

  AccommodationDetail({
    required this.id,
    required this.name,
    required this.address,
    required this.description,
    required this.rating,
    this.image,
    required this.accommodationType,
  });

  factory AccommodationDetail.fromJson(Map<String, dynamic> json) {
    return AccommodationDetail(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      rating: double.tryParse(
        json['rating']?.toString() ?? '0',
      ) ?? 0,
      image: json['image']?.toString(),
      accommodationType:
          json['accommodation_type']?.toString() ?? '',
    );
  }
}

class ActivityDetail {
  final int id;
  final String title;
  final String category;
  final String description;
  final double durationHours;
  final double pricePerPerson;
  final String? imageUrl;
  final String? externalBookingUrl;

  ActivityDetail({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.durationHours,
    required this.pricePerPerson,
    this.imageUrl,
    this.externalBookingUrl,
  });

  factory ActivityDetail.fromJson(Map<String, dynamic> json) {
    return ActivityDetail(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      durationHours: double.tryParse(
        json['duration_hours']?.toString() ?? '0',
      ) ?? 0,
      pricePerPerson: double.tryParse(
        json['price_per_person']?.toString() ?? '0',
      ) ?? 0,
      imageUrl: json['image_url']?.toString(),
      externalBookingUrl:
          json['external_booking_url']?.toString(),
    );
  }
}

class DestinationDetails {
  final int id;
  final String name;
  final String location;
  final String province;
  final String description;
  final String image;
  final String region;
  final String bestSeason;
  final String climateType;
  final double sceneryScore;
  final String idealForTags;
  final String estimatedCost;
  final bool isHiddenGem;

  final List<DestinationGalleryImage> images;
  final List<AttractionDetail> attractions;
  final List<AccommodationDetail> hotels;
  final List<AccommodationDetail> homestays;
  final List<ActivityDetail> activities;

  DestinationDetails({
    required this.id,
    required this.name,
    required this.location,
    required this.province,
    required this.description,
    required this.image,
    required this.region,
    required this.bestSeason,
    required this.climateType,
    required this.sceneryScore,
    required this.idealForTags,
    required this.estimatedCost,
    required this.isHiddenGem,
    required this.images,
    required this.attractions,
    required this.hotels,
    required this.homestays,
    required this.activities,
  });

  factory DestinationDetails.fromJson(Map<String, dynamic> json) {
    final gallery = (json['images'] as List<dynamic>? ?? [])
        .map((item) => DestinationGalleryImage.fromJson(item))
        .where((item) => item.imageUrl.isNotEmpty)
        .toList();

    // Use the main destination image if no gallery images exist.
    if (gallery.isEmpty) {
      final mainImage = json['image']?.toString() ?? '';

      if (mainImage.isNotEmpty) {
        gallery.add(
          DestinationGalleryImage(
            id: 0,
            imageUrl: mainImage,
            isPrimary: true,
          ),
        );
      }
    }

    return DestinationDetails(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      province: json['province']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      region: json['region']?.toString() ?? '',
      bestSeason: json['best_season']?.toString() ?? '',
      climateType: json['climate_type']?.toString() ?? '',
      sceneryScore: double.tryParse(
        json['scenery_score']?.toString() ?? '0',
      ) ?? 0,
      idealForTags: json['ideal_for_tags']?.toString() ?? '',
      estimatedCost: json['estimated_cost']?.toString() ?? '',
      isHiddenGem: json['is_hidden_gem'] ?? false,
      images: gallery,
      attractions: (json['attractions'] as List<dynamic>? ?? [])
          .map((item) => AttractionDetail.fromJson(item))
          .toList(),
      hotels: (json['hotels'] as List<dynamic>? ?? [])
          .map((item) => AccommodationDetail.fromJson(item))
          .toList(),
      homestays: (json['homestays'] as List<dynamic>? ?? [])
          .map((item) => AccommodationDetail.fromJson(item))
          .toList(),
      activities: (json['activities'] as List<dynamic>? ?? [])
          .map((item) => ActivityDetail.fromJson(item))
          .toList(),
    );
  }

  // Convenient list for the existing image gallery.
  List<String> get galleryImages =>
      images.map((item) => item.imageUrl).toList();
}
