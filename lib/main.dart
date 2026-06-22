import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/data_service.dart';
import 'services/auth_service.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services (singletons)
  final authService = AuthService();
  await authService.init();

  final dataService = DataService();
  await dataService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider.value(value: dataService),
      ],
      child: const RafiqApp(),
    ),
  );
}

class RafiqApp extends StatelessWidget {
  const RafiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF004A23);
    const Color secondaryColor = Color(0xFF735C00);

    return MaterialApp(
      title: 'Rafiq - Hajj & Umrah Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: secondaryColor,
          surface: const Color(0xFFF9F9FC),
        ),
        textTheme: GoogleFonts.lexendTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryGreen,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
        ),
      ),
      home: Consumer<AuthService>(
        builder: (context, auth, _) {
          return auth.isSignedIn ? const MainDashboard() : const WelcomeScreen();
        },
      ),
    );
  }
}
