import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class AppRow extends StatelessWidget {
  final String name;
  final String time;

  const AppRow(this.name, this.time, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 13,
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
