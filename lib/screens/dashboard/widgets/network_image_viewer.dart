import 'package:eco_patrol/core/constants/app_strings.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class NetworkImageViewer extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;

  const NetworkImageViewer({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: fit,
      // Loading Builder
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppColors.grey200,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        );
      },
      // Error Builder
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.grey200,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.broken_image,
                size: 40,
                color: AppColors.greyIcon,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.errorLoadImage,
                style: TextStyle(fontSize: 10, color: AppColors.textGrey),
              ),
            ],
          ),
        );
      },
    );
  }
}
