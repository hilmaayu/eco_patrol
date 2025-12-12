import 'package:flutter/material.dart';

class OfficerNote extends StatelessWidget {
  final String note;

  const OfficerNote({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.orange[100]!),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.note, size: 14, color: Colors.orange[800]),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Catatan: $note',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.orange[900],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
