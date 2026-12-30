
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';
import '../components/common/primary_button.dart';
import '../components/questionnaire/questions_progres.dart';
import '../components/questionnaire/questions.dart';
import '../services/auth_service.dart';
import 'main_nav.dart';

class TripQuestionnaire extends StatefulWidget {
  final bool openedFromHome;
  const TripQuestionnaire({super.key, this.openedFromHome = false});

  @override
  State<TripQuestionnaire> createState() =>
      _TripQuestionnaireState();
}

class _TripQuestionnaireState extends State<TripQuestionnaire> {

  // Current question index
  int currentQuestion = 0;

  // Store selected answers
  final Map<int, String> answers = {};

  // Total number of questions
  final int totalQuestions = 5;

  // Backend service
  final AuthService authService = AuthService();

  // Loading state
  bool isSaving = false;

  // Trip planning questions
  final List<Map<String, dynamic>> questions = [

    {
      'question': 'What type of experience do you prefer?',
      'description': 'Choose the experience you would enjoy most.',
      'options': [
        'Adventure',
        'Nature and Wildlife',
        'Culture and Heritage',
        'Relaxation',
        'A mix of everything',
      ],
    },

    {
      'question': 'What is your estimated budget?',
      'description': 'Select your approximate budget per person.',
      'options': [
        'Below NPR 10,000',
        'NPR 10,000 - 25,000',
        'NPR 25,000 - 50,000',
        'NPR 50,000 - 1,00,000',
        'Above NPR 1,00,000',
      ],
    },

    {
      'question': 'How long would you like to travel?',
      'description': 'Select your preferred trip duration.',
      'options': [
        '1 - 2 days',
        '3 - 5 days',
        '6 - 10 days',
        '11 - 15 days',
        'More than 15 days',
      ],
    },

    {
      'question': 'Who are you travelling with?',
      'description': 'Tell us who will be joining your journey.',
      'options': [
        'Solo',
        'With friends',
        'With family',
        'With partner',
        'Group tour',
      ],
    },

    {
      'question': 'Which season would you prefer to travel?',
      'description': 'Choose the season you would love to explore Nepal.',
      'options': [
        'Spring (Mar – May)',
        'Summer / Monsoon (Jun – Aug)',
        'Autumn (Sep – Nov)',
        'Winter (Dec – Feb)',
        'No preference',
      ],
    },
  ];

  // Move to the next question
  void nextQuestion() {

    if (answers[currentQuestion] == null || isSaving) {
      return;
    }

    if (currentQuestion < totalQuestions - 1) {

      setState(() {
        currentQuestion++;
      });

    } else {

      // Save preferences to backend
      completeQuestionnaire();

    }
  }

  // Save questionnaire answers to FastAPI
  Future<void> completeQuestionnaire() async {

    if (answers.length != totalQuestions || isSaving) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {

      // Send answers to backend
      await authService.saveTripPreferences(
        tripType: answers[0]!,
        budget: answers[1]!,
        duration: answers[2]!,
        travelWith: answers[3]!,
        season: answers[4]!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Your travel preferences have been saved successfully!',
          ),
        ),
      );

      // Navigate based on where the questionnaire was opened
        if (widget.openedFromHome) {
          Navigator.pop(context);
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainNavigation(
                initialIndex: 1,
              ),
            ),
          );
        }

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save preferences: $e',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // Move to the previous question
  void previousQuestion() {

    if (currentQuestion > 0 && !isSaving) {
      setState(() {
        currentQuestion--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final current = questions[currentQuestion];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F3E9),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.primary,
          ),
          onPressed: isSaving
              ? null
              : () {
                  Navigator.pop(context);
                },
        ),

        title: Text(
          'Plan Your Trip',
          style: GoogleFonts.inter(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),

        centerTitle: true,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(23),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 15),

              // Progress indicator
              QuestionBar(
                presentQuestion: currentQuestion + 1,
                total: totalQuestions,
              ),

              const SizedBox(height: 40),

              // Questionnaire heading
              Text(
                'Let’s get to know your travel plans!',
                style: GoogleFonts.inter(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Answer a few questions so TravelMate AI can '
                'create a journey that matches your preferences.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 30),

              // Question and answer options
              Expanded(
                child: SingleChildScrollView(
                  child: Questions(
                    questions: current['question'],
                    description: current['description'],
                    options: List<String>.from(
                      current['options'],
                    ),
                    selected: answers[currentQuestion],

                    onSelected: (answer) {
                      setState(() {
                        answers[currentQuestion] = answer;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // Navigation buttons
              Row(
                children: [

                  if (currentQuestion > 0) ...[

                    Expanded(
                      child: OutlinedButton(
                        onPressed: isSaving
                            ? null
                            : previousQuestion,

                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(
                            color: AppColors.primary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),

                        child: const Text('Back'),
                      ),
                    ),

                    const SizedBox(width: 12),
                  ],

                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      text: isSaving
                          ? 'Saving...'
                          : currentQuestion == totalQuestions - 1
                              ? 'Complete'
                              : 'Continue',

                      icon: Icons.arrow_forward,

                      onPressed: answers[currentQuestion] == null ||
                              isSaving
                          ? null
                          : nextQuestion,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
