import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Komponen bingkai Polaroid estetik yang dapat digunakan di Digital Polaroid maupun Scrapbook Studio.
class PolaroidFrame extends StatelessWidget {
  final String? imagePath;
  final String caption;
  final String? dateText;
  final Color frameColor;
  final Color textColor;
  final double aspectRatio;
  final bool showTape;

  const PolaroidFrame({
    super.key,
    required this.imagePath,
    this.caption = '',
    this.dateText,
    this.frameColor = AppColors.white,
    this.textColor = AppColors.primaryText,
    this.aspectRatio = 1.0,
    this.showTape = false,
  });

  @override
  Widget build(BuildContext context) {
    final fileExists = imagePath != null &&
        imagePath!.isNotEmpty &&
        File(imagePath!).existsSync();

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          decoration: BoxDecoration(
            color: frameColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: aspectRatio,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.softLavender,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: fileExists
                      ? Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                        )
                      : const Center(
                          child: Icon(
                            Icons.add_a_photo_outlined,
                            size: 42,
                            color: AppColors.indigo,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              if (caption.trim().isNotEmpty)
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.serifTitle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              if (dateText != null && dateText!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  dateText!,
                  style: TextStyle(
                    fontSize: 11,
                    color: textColor.withValues(alpha: 0.65),
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              if (caption.trim().isEmpty && (dateText == null || dateText!.isEmpty))
                const SizedBox(height: 18),
            ],
          ),
        ),
        if (showTape)
          Positioned(
            top: -10,
            child: Transform.rotate(
              angle: -0.05,
              child: Container(
                width: 78,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
