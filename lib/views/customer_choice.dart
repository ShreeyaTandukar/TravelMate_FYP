import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';
import '../components/cards/choice_card.dart';
import '../utils/app_text_styles.dart';
import 'trip_questions.dart';

class CustomerChoice extends StatefulWidget{
  final VoidCallback? onPlanTrip;
  final VoidCallback? onBookDirectly;

  const CustomerChoice({
    super.key,
    this.onPlanTrip,
    this.onBookDirectly,
  });
  @override
  State<CustomerChoice> createState() => _CustomerChoiceState();
}

class _CustomerChoiceState extends State<CustomerChoice>
  with SingleTickerProviderStateMixin {
    
    late AnimationController _controller;
    late Animation<double> _fadeAnimation;
    late Animation<Offset> _headingAnimation;
    late Animation<Offset> _firstCardAnimation;
    late Animation<Offset> _secondCardAnimation;

    @override
    void initState(){
      super.initState();

      _controller =AnimationController(vsync: this, duration: const Duration(milliseconds: 1400),);
      _fadeAnimation = CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      );
      _headingAnimation = Tween<Offset> (
        begin: const Offset(0, 0.4),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0,0.5, curve: Curves.easeOutCubic),
        ),
      );
      _firstCardAnimation = Tween<Offset>(
        begin: const Offset(0,0.5),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.25,0.75, curve: Curves.easeOutCubic),
        ),
      );
      _secondCardAnimation = Tween<Offset>(
        begin: const Offset(0,0.5),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: _controller, curve: const Interval(0.45,1.0, curve: Curves.easeOutCubic),),
      );
      _controller.forward();
    
    } 
    @override
    void dispose() {
      _controller.dispose();
      super.dispose();
    }

    void _handleChoice(VoidCallback? callback, String message) {
      if(callback !=null) {
        callback();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal:24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 55),

              //Animated heading
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Journey, Your Way!',
                      style: GoogleFonts.poppins(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'How would you like to explore Nepal Today?',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        height: 1.5,
                        color: AppColors.text.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 45,),
              //First choice card
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _firstCardAnimation,
                  child: ChoiceCard(
                    icon: Icons.explore_rounded,
                    title: 'Plan My Trip',
                    description: 'Let AI help you discover destinations, create '
                      'personalised itineraries and compare places.',
                    buttonText: 'Start Planning',
                    cardColor: AppColors.primary,
                    iconColor: AppColors.secondary,
                    onTap: () {
                      if(widget.onPlanTrip !=null){
                        widget.onPlanTrip!();
                      }else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const TripQuestionnaire(),),
                        );
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Second choice card
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _secondCardAnimation,
                  child: ChoiceCard(
                    icon: Icons.hotel_rounded,
                    title: 'Book Directly',
                    description:
                        'Find hotels, homestays and exciting activities '
                        'for your next adventure.',
                    buttonText: 'Explore Services',
                    cardColor: AppColors.terracotta,
                    iconColor: Colors.white,
                    onTap: () => _handleChoice(
                      widget.onBookDirectly,
                      'Booking services are coming soon!',
                    ),
                  ),
                ),
              ),
              const Spacer(),

              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: Text(
                    'Made for your next adventure in Nepal.',
                    textAlign: TextAlign.center,
                    style:GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.text.withValues(alpha: 0.6),
                    ),
                  ),),
              ),
            ],
          ),
        ),),
      );
    }

   
  }