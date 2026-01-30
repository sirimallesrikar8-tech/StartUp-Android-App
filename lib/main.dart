import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:eventallinone_app/splash/splash_screen.dart';
import 'package:eventallinone_app/features/auth/screens/login_screen.dart';
import 'package:eventallinone_app/features/auth/screens/signup_screen.dart';
import 'package:eventallinone_app/features/vendor/screens/vendor_home_screen.dart';
import 'package:eventallinone_app/features/vendor/screens/onboarding/vendor_business_setup_screen.dart';
import 'package:eventallinone_app/features/vendor/screens/profile/vendor_business_profile_screen.dart';

import 'features/vendor/models/viewmodels/vendor_calendar_viewmodel.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(
    MultiProvider(
      providers: [
        /// ✅ REQUIRED — correct
        ChangeNotifierProvider(
          create: (_) => VendorCalendarViewModel()..init(),
        ),
      ],
      child: const EventAllInOneApp(),
    ),
  );
}

class EventAllInOneApp extends StatelessWidget {
  const EventAllInOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'EventAllInOne',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFFFF8F2),
        primaryColor: const Color(0xFFF48C25),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF48C25),
        ),
      ),

      /// ✅ FIX: Splash controls navigation
      home: const SplashScreen(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/vendor/home': (context) => const VendorHomeScreen(),
        '/vendor/business-setup': (context) =>
            const VendorBusinessSetupScreen(),
        '/vendor/profile': (context) =>
            const VendorBusinessProfileScreen(),
      },
    );
  }
}
