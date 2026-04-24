import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/auth_gate.dart';
import 'widgets/global_ai_assistant.dart';

class StartupCollabApp extends StatelessWidget {
  const StartupCollabApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6C63FF);
    const primaryDark = Color(0xFF4F46E5);
    const accentColor = Color(0xFF00D4FF);
    const bgColor = Color(0xFF0A0E1A);
    const surfaceColor = Color(0xFF131929);
    const cardColor = Color(0xFF1A2235);

    final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'InnovateHub',
      builder: (context, child) {
        return GlobalAiAssistantOverlay(
          child: child ?? const SizedBox(),
        );
      },
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          primaryContainer: primaryDark,
          secondary: accentColor,
          surface: surfaceColor,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
          error: Color(0xFFEF4444),
        ),
        textTheme: baseTextTheme.copyWith(
          displayLarge: baseTextTheme.displayLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
          displayMedium: baseTextTheme.displayMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          displaySmall: baseTextTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          headlineLarge: baseTextTheme.headlineLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          titleLarge: baseTextTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          titleMedium: baseTextTheme.titleMedium?.copyWith(color: Colors.white),
          titleSmall: baseTextTheme.titleSmall?.copyWith(color: Color(0xFFB0BAD3)),
          bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: Color(0xFFE2E8F0)),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: Color(0xFFB0BAD3)),
          bodySmall: baseTextTheme.bodySmall?.copyWith(color: Color(0xFF8896A9)),
          labelLarge: baseTextTheme.labelLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w600, letterSpacing: 0.3),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: cardColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.06), width: 1),
          ),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A2235),
          hintStyle: TextStyle(color: const Color(0xFF8896A9), fontSize: 14),
          labelStyle: const TextStyle(color: Color(0xFF8896A9), fontSize: 14),
          prefixIconColor: const Color(0xFF6C63FF),
          suffixIconColor: const Color(0xFF8896A9),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFF1A2235),
          selectedColor: primaryColor.withValues(alpha: 0.2),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
          labelStyle: const TextStyle(color: Color(0xFFB0BAD3), fontSize: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        dividerTheme: DividerThemeData(
          color: Colors.white.withValues(alpha: 0.08),
          thickness: 1,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF0F1626),
          selectedItemColor: Color(0xFF6C63FF),
          unselectedItemColor: Color(0xFF4A5568),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontSize: 11),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF8896A9)),
        progressIndicatorTheme: const ProgressIndicatorThemeData(color: Color(0xFF6C63FF)),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
      ),
      home: const AuthGate(),
    );
  }
}
