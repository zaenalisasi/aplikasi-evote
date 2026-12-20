import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config.dart';
import 'ui.dart';
import 'screens/landing.dart';
import 'screens/leaderboard.dart';
import 'screens/login.dart';
import 'screens/tv.dart';

void main() => runApp(const EVoteApp());

class EVoteApp extends StatelessWidget {
  const EVoteApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'E-Vote Lomba',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: C.bg0,
          colorScheme: ColorScheme.fromSeed(seedColor: C.blue, brightness: Brightness.dark),
          textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        ),
        home: switch (AppConfig.startScreen) {
          'tv' => const TvScreen(),
          'leaderboard' => const LeaderboardScreen(),
          'login' => const LoginScreen(),
          _ => const LandingScreen(),
        },
      );
}
