
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import 'explore_card.dart';

import '../../services/destination_service.dart';
import '../../models/destination_model.dart';
import '../../views/destination_detail_view.dart';
import '../cards/hotel_card.dart';
import '../cards/activity_card.dart';
import '../destination_details/popular_attraction.dart';

class ExploreSection extends StatefulWidget {
  const ExploreSection({super.key});

  @override
  State<ExploreSection> createState() => _ExploreSectionState();
}

class _ExploreSectionState extends State<ExploreSection>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  late Animation<double> headingFade;
  late Animation<Offset> headingSlide;

  late Animation<double> subtitleFade;

 
  late Future<List<Destination>> destinationsFuture;
  @override
  void initState() {
    super.initState();

    // Main animation controller
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    // Heading animation
    headingFade = CurvedAnimation(
      parent: controller,
      curve: const Interval(
        0.0,
        0.35,
        curve: Curves.easeIn,
      ),
    );

    headingSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(
          0.0,
          0.4,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    // Subtitle animation
    subtitleFade = CurvedAnimation(
      parent: controller,
      curve: const Interval(
        0.2,
        0.5,
        curve: Curves.easeIn,
      ),
    );

    // fetching destination from backend
    destinationsFuture = DestinationService().getDestinations();
    

    // Start animation
    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  void retryLoading() {
    setState((){
      destinationsFuture = DestinationService().getDestinations();
    });
    controller.forward(from: 0);
  }

  // Coming soon message
  void showComingSoon(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name details will be available soon!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget animatedCard({
  required int index,
  required Widget child,
}) {
  // Stagger animation for each card
  final double start = (index * 0.08).clamp(0.0, 0.6);

  final double end = start + 0.35;

  final fadeAnimation = CurvedAnimation(
    parent: controller,
    curve: Interval(
      start,
      end,
      curve: Curves.easeIn,
    ),
  );

  final slideAnimation = Tween<Offset>(
    begin: const Offset(0.2, 0),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: controller,
      curve: Interval(
        start,
        end,
        curve: Curves.easeOutCubic,
      ),
    ),
  );

  return FadeTransition(
    opacity: fadeAnimation,
    child: SlideTransition(
      position: slideAnimation,
      child: child,
    ),
  );
}
  //Build destination cards using backend data
  Widget buildDestinationList(List<Destination> destinations){
    if(destinations.isEmpty){
      return const SizedBox(
        height: 90,
        child: Center(
          child: Text(
            'No destination available at the monment.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: destinations.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index){
          final destination = destinations[index];
          return animatedCard(index: index, child: ExploreCard(name: destination.name, location: destination.location, image: destination.image, 
          onTap:(){
              openDestinationDetails(destination);
          }, ),);
        }
      )
    );
  }
  Future<void> openDestinationDetails(Destination destination,)
  async{
    try{
      //fetch complete destination information
      final details = await DestinationService()
      .getDestinatioinDetails(destination.id);
      if(!mounted) return;
      //convert backend attration with ui attration
      final attractions = details.attractions.map((item){
        return DestinationAttraction(name: item.name, location: destination.location, image: item.image ?? '');
      }).toList();
      //convert hotels and homestays into hotelcards
      final accommodations = [
        ...details.hotels,
        ...details.homestays,
      ];
      final hotels = accommodations.map((item){
        return HotelCard(
          name: item.name,
          location: item.address,
          image: item.image ?? '',
          price: 'Price unavaulable',
          rating: item.rating,
          onTap:(){
            
          },
        );
      }).toList();

    // Convert backend activities into ActivityCards
    final activities = details.activities.map((item) {
      return ActivityCard(
        name: item.title,
        location: destination.location,
        image: item.imageUrl ?? '',
        prices: item.pricePerPerson.toStringAsFixed(0),
        category: item.category,
        onTap: () {
          // External activity booking can be connected separately.
        },
      );
    }).toList();

    // Open existing destination details page
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DestinationDetailPage(
          destinationId: details.id,
          name: details.name,
          location: details.location,
          description: details.description,
          price: details.estimatedCost,
          images: details.galleryImages,
          attractions: attractions,
          bestTime: details.bestSeason,
          hotels: hotels,
          activities: activities,
        ),
      ),
    );

  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Unable to load destination details: $e',
        ),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Section heading
        FadeTransition(
          opacity: headingFade,
          child: SlideTransition(
            position: headingSlide,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                Row(
                  children: [
                    const Icon(
                      Icons.explore_outlined,
                      color: Color(0xFFE0B94F),
                      size: 19,
                    ),

                    const SizedBox(width: 7),

                    Text(
                      'Explore Nepal',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),

                GestureDetector(
                  onTap: () {
                    showComingSoon(context, 'Explore More');
                  },
                  child: Row(
                    children: [
                      Text(
                        'Explore More',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 4),

        // Subtitle
        FadeTransition(
          opacity: subtitleFade,
          child: Text(
            'Discover beautiful destinations across Nepal.',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.grey.shade600,
            ),
          ),
        ),

        const SizedBox(height: 13),

        // fetch and display destinations
        FutureBuilder<List<Destination>>(
          future: destinationsFuture,
          builder:(context, snapshot){
            //loading state
            if(snapshot.connectionState == ConnectionState.waiting){
              return const SizedBox(
                height: 90,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            }
            //Error state
            if(snapshot.hasError){
              return SizedBox(
                height: 90,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Unable to load destinations.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      TextButton(
                        onPressed: retryLoading,
                        child: const Text(
                          'Try Again',
                          style: TextStyle(fontSize:11),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
             //display backend destinations
          final destinations = snapshot.data?? [];
          return buildDestinationList(destinations);
          }
        )
       
      ],
    );
  }
}
