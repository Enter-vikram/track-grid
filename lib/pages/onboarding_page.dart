import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  final VoidCallback onDone;

  const OnboardingPage({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: onDone,
          child: const Text("Finish Onboarding"),
        ),
      ),
    );
  }
}
