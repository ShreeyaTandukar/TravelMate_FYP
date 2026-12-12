
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import 'explore_card.dart';

class CommunitySection extends StatefulWidget {
  const CommunitySection({super.key});

  @override
  State<CommunitySection> createState() => _CommunitySectionState();
}

class _CommunitySectionState extends State<CommunitySection>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  late Animation<double> headingFade;
  late Animation<Offset> headingSlide;

  late List<Animation<double>> cardFadeAnimations;
  late List<Animation<Offset>> cardSlideAnimations;

  @override
  void initState() {
    super.initState();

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
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(
          0.0,
          0.35,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    // Individual card animations
    cardFadeAnimations = List.generate(3, (index) {
      final start = 0.3 + (index * 0.2);

      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          start,
          start + 0.3,
          curve: Curves.easeIn,
        ),
      );
    });

    cardSlideAnimations = List.generate(3, (index) {
      final start = 0.3 + (index * 0.2);

      return Tween<Offset>(
        begin: const Offset(0, 0.18),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: Interval(
            start,
            start + 0.3,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    });

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // Coming soon message
  void showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Community posts coming soon!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  // Animated card wrapper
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
                      Icons.groups_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),

                    const SizedBox(width: 7),

                    Text(
                      'Community Highlights',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),

                GestureDetector(
                  onTap: () => showComingSoon(context),
                  child: Row(
                    children: [
                      Text(
                        'View All',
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

        const SizedBox(height: 13),

        // Community post cards
        SizedBox(
          height: 85,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [

              animatedCard(
                index: 0,
                child: ExploreCard(
                  name: 'Pokhara',
                  location: 'Nepal',
                  image: 'assets/images/pokhara.png',
                  likes: '12.4K',
                  onTap: () => showComingSoon(context),
                ),
              ),

              const SizedBox(width: 12),

              animatedCard(
                index: 1,
                child: ExploreCard(
                  name: 'Kathmandu',
                  location: 'Nepal',
                  image: 'assets/images/kathmandu.png',
                  likes: '8.2K',
                  onTap: () => showComingSoon(context),
                ),
              ),

              const SizedBox(width: 12),

              animatedCard(
                index: 2,
                child: ExploreCard(
                  name: 'Chitwan',
                  location: 'Nepal',
                  image: 'assets/images/chitwan.png',
                  likes: '6.5K',
                  onTap: () => showComingSoon(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
