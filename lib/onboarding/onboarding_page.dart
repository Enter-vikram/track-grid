import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  final VoidCallback onDone;

  const OnboardingPage({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        children: [
          _page(
            icon: Icons.grid_on,
            title: "Track your days",
            text: "See your fitness and screen time as a yearly activity grid.",
          ),
          _page(
            icon: Icons.fitness_center,
            title: "Move more",
            text: "Steps and activity increase your daily score.",
          ),
          _page(
            icon: Icons.phone_android,
            title: "Be aware",
            text: "Screen time reduces your score. Awareness is the point.",
            button: ElevatedButton(
              onPressed: onDone,
              child: const Text("Get Started"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _page({
    required IconData icon,
    required String title,
    required String text,
    Widget? button,
  }) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72),
          const SizedBox(height: 24),
          Text(title, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (button != null) ...[
            const SizedBox(height: 32),
            button,
          ],
        ],
      ),
    );
  }
}
