import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';
import 'screens/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const AdminApp());
}

/// Zingo Admin — operations console (UI/UX demo) — Developed by Israr
class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zingo Admin',
      debugShowCheckedModeBanner: false,
      theme: Z.theme(),
      home: const SplashScreen(),
    );
  }
}
