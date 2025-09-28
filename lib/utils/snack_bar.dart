// snackbar_utility.dart
import 'package:flutter/material.dart';

void showSnackBar(
  BuildContext context,
  Text content, {
  Color color = Colors.green,
}) {
  // Use ScafforldMessenger to show the SnackBar
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: content,
      backgroundColor: color,
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating, // Common style
    ),
  );
}
