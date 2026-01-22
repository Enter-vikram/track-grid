import 'package:flutter/material.dart';

class AppRow extends StatelessWidget {
  final String name;
  final String time;

  const AppRow(this.name, this.time, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name),
          Text(time, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
