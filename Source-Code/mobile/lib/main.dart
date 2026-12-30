import 'package:material_ui/material_ui.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(const ElectricTrackApp());
}

class ElectricTrackApp extends StatelessWidget {
  const ElectricTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16845B);
    const navy = Color(0xFF102A43);
    return MaterialApp(
      title: 'Electric Track',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green).copyWith(
          primary: green,
          secondary: navy,
          surface: Colors.white,
          onSurface: navy,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F8F6),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE7EEEA)),
          ),
        ),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
