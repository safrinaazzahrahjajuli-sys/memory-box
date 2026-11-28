import 'dart:io';
import 'package:flutter/material.dart';
import '../models/memory.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import 'category_chip.dart';

/// Kartu kenangan dengan foto, tanggal, label kategori, dan animasi tekan halus.
class MemoryCard extends StatefulWidget {
  final Kenangan memory;
  final VoidCallback onTap;
  final bool compact;

  const MemoryCard({
    super.key,
    required this.memory,
    required this.onTap,
    this.compact = false,
  });

  @override
  State<MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<MemoryCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = widget.memory.fotoPaths.isNotEmpty;
    final firstPhoto = hasPhoto ? widget.memory.fotoPaths.first : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.indigo.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: widget.compact ? 1.25 : 1.15,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (firstPhoto != null && File(firstPhoto).existsSync())
                      Image.file(
                        File(firstPhoto),
                        fit: BoxFit.cover,
                      )
                    else
                      Container(
                        color: AppColors.softLavender,
                        child: const Icon(
                          Icons.photo_library_outlined,
                          size: 38,
                          color: AppColors.indigo,
                        ),
                      ),
                    if (widget.memory.fotoPaths.length > 1)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.58),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.collections_rounded,
                                color: Colors.white,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.memory.fotoPaths.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryChip(label: widget.memory.kategori, small: true),
                    const SizedBox(height: 6),
                    Text(
                      widget.memory.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormatter.formatShortDate(widget.memory.tanggal),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
