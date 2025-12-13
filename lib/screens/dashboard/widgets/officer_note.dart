import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class OfficerNote extends StatelessWidget {
  final String note;

  const OfficerNote({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.noteBackground,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.noteBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.note, size: 14, color: AppColors.noteIcon),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Catatan: $note',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.noteIcon,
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
