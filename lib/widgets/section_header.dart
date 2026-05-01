// lib/widgets/section_header.dart
import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? actionText;
  final String? actionRoute;

  const SectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.actionText,
    this.actionRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 24, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (actionText != null && actionRoute != null)
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, actionRoute!);
            },
            child: Text(actionText!),
          ),
      ],
    );
  }
}
