import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Label kategori kenangan dengan warna lembut yang konsisten.
class CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool small;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.label,
    this.selected = false,
    this.small = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = selected ? AppColors.indigo : AppColors.softLavender;
    final fgColor = selected ? AppColors.white : AppColors.indigo;

    final chip = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.symmetric(
        horizontal: small ? 9 : 14,
        vertical: small ? 4 : 8,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fgColor,
          fontSize: small ? 11 : 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}
