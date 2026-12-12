
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import 'explore_card.dart';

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

  late List<Animation<double>> cardFadeAnimations;
  late List<Animation<Offset>> cardSlideAnimations;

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

    // Three destination card animations
    cardFadeAnimations = List.generate(3, (index) {
      final start = 0.25 + (index * 0.18);

      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          start,
          start + 0.35,
          curve: Curves.easeIn,
        ),
      );
    });

    cardSlideAnimations = List.generate(3, (index) {
      final start = 0.25 + (index * 0.18);

      return Tween<Offset>(
        begin: const Offset(0.2, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: Interval(
            start,
            start + 0.35,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    });

    // Start animation
    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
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

  // Animated destination card
  Widget animatedCard({
    required int index,
    required Widget child,
  }) {
    return FadeTransition(
      opacity: cardFadeAnimations[index],
      child: SlideTransition(
        position: cardSlideAnimations[index],
        child: child,
      ),
    );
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

        // Destination cards
        SizedBox(
          height: 190,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [

              // Pokhara
              animatedCard(
                index: 0,
                child: ExploreCard(
                  name: 'Pokhara',
                  location: 'Gandaki Province',
                  image: 'assets/images/pokhara.png',
                  onTap: () {
                    showComingSoon(context, 'Pokhara');
                  },
                ),
              ),

              const SizedBox(width: 12),

              // Kathmandu
              animatedCard(
                index: 1,
                child: ExploreCard(
                  name: 'Kathmandu',
                  location: 'Bagmati Province',
                  image: 'assets/images/kathmandu.png',
                  onTap: () {
                    showComingSoon(context, 'Kathmandu');
                  },
                ),
              ),

              const SizedBox(width: 12),

              // Chitwan
              animatedCard(
                index: 2,
                child: ExploreCard(
                  name: 'Chitwan',
                  location: 'Bagmati Province',
                  image: 'assets/images/chitwan.png',
                  onTap: () {
                    showComingSoon(context, 'Chitwan');
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
