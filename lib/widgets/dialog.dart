import 'package:flutter/material.dart';

Future<bool?> showConfirmationDialog(
  BuildContext context,
  String title,
  String content,
) async {
  return showDialog<bool>(
    context: context,
    // Prevents closing the dialog by tapping outside
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: <Widget>[
          // Button to dismiss/cancel the action
          TextButton(
            onPressed: () {
              // Dismisses the dialog and returns 'false'
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancel'),
          ),

          // Button to confirm the action
          ElevatedButton(
            onPressed: () {
              // Dismisses the dialog and returns 'true'
              Navigator.of(dialogContext).pop(true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 108, 7, 0),
            ),
            child: const Text('Confirm', style: TextStyle(color: Colors.white70)),
          ),
        ],
      );
    },
  );
}
