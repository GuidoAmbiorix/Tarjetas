import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'db/db_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbService.instance.init();
  runApp(const TarjetasApp());
}

class TarjetasApp extends StatelessWidget {
  const TarjetasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Optimizador de Tarjetas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1117),
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF6C63FF),
          secondary: const Color(0xFF43E97B),
          error: const Color(0xFFFF6584),
          surface: const Color(0xFF1A1D27),
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
