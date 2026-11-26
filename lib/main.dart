import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicialización de la sesión con la API REST Moodle
  await ApiService.init();

  // Listener para redirigir a Login si se recibe un código 401 Unauthorized
  ApiService.setUnauthorizedListener(() {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Si ya existe una sesión guardada activa, entra directamente al HomeScreen
    final currentUser = ApiService.currentUser;

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'ÍNICIA App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF008CE3),
          primary: const Color(0xFF1E3A8A),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: currentUser != null
          ? HomeScreen(userData: currentUser)
          : const AuthScreen(),
    );
  }
}
