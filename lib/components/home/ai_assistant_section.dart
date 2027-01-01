
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../common/app_colors.dart';
import 'assistant_card.dart';
import '../../views/chatbot_screen.dart';

class AISection extends StatefulWidget {
  const AISection({super.key});

  @override
  State<AISection> createState() => _AISectionState();
}

class _AISectionState extends State<AISection>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  late List<Animation<double>> fadeAnimations;
  late List<Animation<Offset>> slideAnimations;

  @override
  void initState() {
    super.initState();

    // Animation controller
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Fade animations
    fadeAnimations = List.generate(3, (index) {
      final start = index * 0.15;

      return CurvedAnimation(
        parent: controller,
        curve: Interval(
          start,
          0.7 + start,
          curve: Curves.easeInOut,
        ),
      );
    });

    // Slide animations
    slideAnimations = List.generate(3, (index) {
      final start = index * 0.15;

      return Tween<Offset>(
        begin: const Offset(0, 0.18),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: Interval(
            start,
            0.7 + start,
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

  // Open TravelMate AI chatbot
  void openChatbot(
    BuildContext context, {
    String? prompt,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatbotScreen(
          initialMessage: prompt,
        ),
      ),
    );
  }

  // Animated card wrapper
  Widget animatedCard({
    required int index,
    required Widget child,
  }) {
    return Expanded(
      child: FadeTransition(
        opacity: fadeAnimations[index],
        child: SlideTransition(
          position: slideAnimations[index],
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Heading and Explore More
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            Row(
              children: [

                const Icon(
                  Icons.auto_awesome_outlined,
                  color: Color(0xFFE0B94F),
                  size: 19,
                ),

                const SizedBox(width: 7),

                Text(
                  'AI Travel Assistant',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),

            // Explore More
            GestureDetector(
              onTap: () => openChatbot(context),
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

                  const SizedBox(width: 3),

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

        const SizedBox(height: 4),

        // Subtitle
        Text(
          'Get personalized travel help, anytime',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 12),

        // Assistant Cards
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Card 1: Generate Itinerary
            animatedCard(
              index: 0,
              child: Cards(
                title: 'Generate Itinerary',
                subtitle: 'Plan your perfect Nepal trip',
                icon: Icons.calendar_month_rounded,
                backgroundColor: const Color(0xFFDCE8F3),
                iconColor: const Color(0xFF174A6E),
                onTap: () => openChatbot(
                  context,
                  prompt: 'Help me generate a travel itinerary for Nepal.',
                ),
              ),
            ),

            const SizedBox(width: 9),

            // Card 2: Packing Suggestion
            animatedCard(
              index: 1,
              child: Cards(
                title: 'Packing Suggestion',
                subtitle: 'Pack smart for your journey',
                icon: Icons.backpack_rounded,
                backgroundColor: const Color(0xFFDCEDE3),
                iconColor: const Color(0xFF2E7561),
                onTap: () => openChatbot(
                  context,
                  prompt: 'Help me prepare a packing list for my Nepal trip.',
                ),
              ),
            ),

            const SizedBox(width: 9),

            // Card 3: Ask AI Anything
            animatedCard(
              index: 2,
              child: Cards(
                title: 'Ask AI Anything',
                subtitle: 'Get instant travel advice',
                icon: Icons.chat_rounded,
                backgroundColor: const Color(0xFFF4E7CA),
                iconColor: const Color(0xFFB17A29),
                onTap: () => openChatbot(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
