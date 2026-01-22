import 'package:flutter/material.dart';

class PermissionRequired extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onAction;
  final String actionText;

  const PermissionRequired({
    super.key,
    required this.title,
    required this.description,
    required this.onAction,
    required this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 12),
            Text(description, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onAction,
              child: Text(actionText),
            ),
          ],
        ),
      ),
    );
  }
}
