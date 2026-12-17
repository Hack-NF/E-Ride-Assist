import 'package:material_ui/material_ui.dart';

import 'screens/splash/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Ride Assist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0288D1),
          primary: const Color(0xFF0288D1),
          surface: const Color(0xFFF4FAFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4FAFF),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
