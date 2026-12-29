
import 'package:flutter/material.dart';

import 'views/splash_view.dart';
import 'views/onboarding_view.dart';
import 'views/customer_choice.dart';
import 'services/auth_service.dart';
import 'views/main_nav.dart';
import 'views/login.dart';


void main() {
  runApp(const TravelMateApp());
}

class TravelMateApp extends StatelessWidget {
  const TravelMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TravelMate AI',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const AppStart(),
    );
  }
}

class AppStart extends StatefulWidget {
  const AppStart({super.key});

  @override
  State<AppStart> createState() => _AppStartState();
}

class _AppStartState extends State<AppStart> {
  final AuthService authService = AuthService();
  //check session after splash screen
  Future<void> checkUserSession() async{
    final isLoggedIn = await authService.checkSession();
    if(!mounted) return;
    if(isLoggedIn){
      //existing user
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigation(),),
      );
    }else{
      //New user: show onboarding and login
      Navigator.pushReplacement(
        context,
         MaterialPageRoute(
          builder: (context) => const OnboardingView(),
          ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FrontView(
      onFinished: checkUserSession,
        );
      
    
  }
}
