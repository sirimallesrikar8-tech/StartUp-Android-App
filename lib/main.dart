import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/splash_screen.dart';
import 'screens/main_nav.dart'; // MainShell
import 'screens/welcome_screen.dart'; // For new users
import 'utils/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Retrieve saved token (if user already logged in)
  String? token;
  try {
    token = await TokenStorage.getToken();
    debugPrint("🔹 Retrieved token: $token");
  } catch (e) {
    debugPrint("❌ Error fetching token: $e");
    token = null;
  }

  runApp(EventAllInOneApp(initialToken: token));
}

class EventAllInOneApp extends StatelessWidget {
  final String? initialToken;

  const EventAllInOneApp({super.key, this.initialToken});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event All In One',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFF47321),
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.poppinsTextTheme(),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF47321),
            foregroundColor: Colors.white,
            textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),

      /// SplashScreen always shows first
      home: SplashScreenWrapper(initialToken: initialToken),
      routes: {
        '/welcome': (_) => const WelcomeScreen(),
      },
    );
  }
}

/// ✅ Wrapper to handle navigation after splash
class SplashScreenWrapper extends StatelessWidget {
  final String? initialToken;

  const SplashScreenWrapper({super.key, this.initialToken});

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      // Only the onCompleted callback is required
      onCompleted: () {
        if (initialToken != null) {
          // Returning user → navigate to MainShell
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const MainShell(
                userId: 0, // Replace with saved userId if available
                userEmail: "",
                userLocation: "Hyderabad",
              ),
            ),
          );
        } else {
          // New user → navigate to WelcomeScreen
          Navigator.pushReplacementNamed(context, '/welcome');
        }
      },
    );
  }
}
