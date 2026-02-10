import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/home.dart';

// Entry point
void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Lock app in landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);

    // Sets the screen to true fullscreen
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    return MaterialApp(
      title: 'Roulette',
      theme: ThemeData(
        fontFamily: 'RobotoMono',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Removes the debug banner in Android Studio
      debugShowCheckedModeBanner: false,
      // Initial Screen
      home: const HomePage()
    );
  }
}
