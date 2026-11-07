import 'package:flutter/material.dart';

/// Shown while the saved token is read at start-up; the router leaves it on its own.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
