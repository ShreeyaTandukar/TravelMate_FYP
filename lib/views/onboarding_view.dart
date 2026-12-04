
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login.dart';
import '../components/common/onboarding_page_indicator.dart';

class OnboardingView extends StatefulWidget {
  final VoidCallback? onFinished;

  const OnboardingView({
    super.key,
    this.onFinished,
  });

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final Color primaryColor = const Color(0xFF174A6E);
  final Color accentColor = const Color(0xFFE7B76A);

  // Onboarding page information.
  final List<Map<String, String>> _pages = [
    {
      'title': 'Your Next Adventure Awaits',
      'description':
          'Discover breathtaking destinations across Nepal, '
          'from peaceful lakes to majestic mountains. '
          'Your unforgettable journey starts here.',
      'image': 'assets/images/onboarding1.png',
    },
    {
      'title': 'Travel Made Simple',
      'description':
          'Plan your journey, explore amazing places and '
          'organize your travel experience with your '
          'personal AI travel companion.',
      'image': 'assets/images/onboarding2.png',
    },
    {
      'title': 'Experience the Beauty of Nepal',
      'description':
          'Discover the Himalayas, beautiful lakes and '
          'cultural destinations. Nepal has something '
          'special waiting for you.',
      'image': 'assets/images/onboarding3.png',
    },
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Login(), )
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // Background image pages.
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return SizedBox.expand(
                child: Image.asset(
                  _pages[index]['image']!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: primaryColor,
                      child: const Center(
                        child: Icon(
                          Icons.landscape,
                          size: 100,
                          color: Colors.white54,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // Dark gradient for readable text.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.35, 1.0],
              ),
            ),
          ),

          

          // Bottom onboarding content.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 25,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Animated heading.
                 
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  child: Text(
                    _pages[_currentPage]['title']!,
                    key: ValueKey(_currentPage),
                    style: GoogleFonts.poppins(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                ),


                  const SizedBox(height: 15),

                  // Animated description.
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: Text(
                      _pages[_currentPage]['description']!,
                      key: ValueKey('description_$_currentPage'),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.7,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Animated page indicators.
                  OnboardingPageIndicator(
                  totalPages: _pages.length,
                  currentPage: _currentPage,
                ),

                  // Previous and Next buttons.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      if (_currentPage > 0)
                        TextButton.icon(
                          onPressed: _previousPage,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                            size: 18,
                          ),
                          label: Text(
                            'Previous',
                            style: GoogleFonts.inter(
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 100),

                      ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7561),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentPage == 2
                                  ? 'Get Started'
                                  : 'Next',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ],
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
