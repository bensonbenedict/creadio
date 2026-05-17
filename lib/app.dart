import 'package:flutter/material.dart';
import 'features/splash/splash_screen.dart';

class CreatorConnectApp extends StatelessWidget {
  const CreatorConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CreatorConnect',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(),
    );
  }
}
