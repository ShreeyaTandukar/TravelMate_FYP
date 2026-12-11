import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';
import '../components/common/search.dart';
import '../components/cards/destination_cards.dart';
import '../data/destination_data.dart';
import '../components/home/home_header.dart';

class Explore extends StatefulWidget {
  const Explore({super.key});

  @override
  State<Explore> createState() => _ExploreState();
}
class _ExploreState extends State<Explore> {
  final TextEditingController searchController = TextEditingController();
  String selectedRegion = 'All Nepal';
  String searchQuery = '';

  final List<String> regions =[
    "All Nepal",
    "Mountains",
    "Hills",
    "Terai",
  ];
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
  List<Destination> get filteredDestination {
    return destination.where((destination){
      final matchesRegion = selectedRegion == 'All Nepal' ||
      destination.region == selectedRegion;

      final matcheSearch = destination.name.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesRegion && matcheSearch; 
    }) .toList();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Header(),
              const SizedBox(height: 25),
              //Heading
              Text(
                'Explore Nepal',
                style: GoogleFonts.poppins(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Find your next unforgettable adventure.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.text.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 23),

              //search bar
              SearchBars(
                controller: searchController,
                onChanged: (value){
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 25),

              //Region selection
              Text(
                'Explore by Region',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 13),
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: regions.length,
                  separatorBuilder:(_,_) =>
                    const SizedBox(width: 9),
                  itemBuilder: (context, index){
                    final region = regions[index];
                    final isSelected = selectedRegion == region;
                    return ChoiceChip(
                      label: Text(region),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          selectedRegion = region;
                        });
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: GoogleFonts.inter(
                        fontSize: 11,
                        color: isSelected? Colors.white: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                    );
                  },
                ),
              ),
              const SizedBox(height: 27),

              //Destination heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Discover Destinations',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    '${filteredDestination.length} places',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              //Destination cards
              if(filteredDestination.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('No destination found'),
                ),
              )
              else
              SizedBox(
                height: 340,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: filteredDestination.length,
                  separatorBuilder:(_,_) =>
                    const SizedBox(width: 15),
                  itemBuilder: (context, index){
                    return DestinationCards(
                      destination: filteredDestination[index],
                      onTap: (){
                        ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(
                              content: Text(
                                '${filteredDestination[index].name} details coming soon!',
                              ),
                            ),

                        );
                      },
                    );
                  },
                ),
                
              ),
              const SizedBox(height: 25),
              Text(
                'Your next adventure awaits!',
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Discover beautiful places, unique experiences '
                'and unforgettable moments across Nepal.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.6,
                  color: AppColors.text,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}