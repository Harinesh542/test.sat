import 'package:flutter/material.dart';
import 'screens/station_list_screen.dart';

void main() {
  runApp(const ElectricTrackApp());
}

class ElectricTrackApp extends StatelessWidget {
  const ElectricTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF177A56);
    return MaterialApp(
      title: 'Electric Track',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
        useMaterial3: true,
      ),
      home: const StationListScreen(),
    );
  }
}
