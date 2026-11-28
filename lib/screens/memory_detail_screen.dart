import 'dart:io';
import 'package:flutter/material.dart';
import '../models/memory.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/snackbar_helper.dart';
import 'memory_form_screen.dart';

/// Halaman detail satu kenangan lengkap dengan galeri foto, cerita, edit, dan hapus.
class MemoryDetailScreen extends StatefulWidget {
  final String memoryId;

  const MemoryDetailScreen({super.key, required this.memoryId});

  @override
  State<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends State<MemoryDetailScreen> {
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final index = state.memories.indexWhere((m) => m.id == widget.memoryId);
    if (index == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Kenangan')),
        body: const Center(child: Text('Kenangan tidak ditemukan.')),
      );
    }

    final Kenangan memory = state.memories[index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kenangan'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MemoryFormScreen(existingMemory: memory),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                context: context,
                title: 'Hapus Kenangan?',
                message:
                    'Kenangan "${memory.judul}" akan dihapus permanen dari kotak kenanganmu.',
              );
              if (!confirmed || !context.mounted) return;
              await state.deleteMemory(memory.id);
              if (!context.mounted) return;
              showMemoryBoxSnackBar(context, 'Kenangan berhasil dihapus.');
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (memory.fotoPaths.isNotEmpty) ...[
            AspectRatio(
              aspectRatio: 1.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: PageView.builder(
                  itemCount: memory.fotoPaths.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, i) {
                    final path = memory.fotoPaths[i];
                    if (File(path).existsSync()) {
                      return InteractiveViewer(
                        child: Image.file(File(path), fit: BoxFit.cover),
                      );
                    }
                    return Container(
                      color: AppColors.softLavender,
                      child: const Icon(Icons.broken_image_outlined, size: 48),
                    );
                  },
                ),
              ),
            ),
            if (memory.fotoPaths.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  memory.fotoPaths.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppColors.teal
                          : AppColors.lavender.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
          ],

          Row(
            children: [
              CategoryChip(label: memory.kategori),
              const SizedBox(width: 10),
              Text(
                DateFormatter.formatFullDate(memory.tanggal),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            memory.judul,
            style: AppTheme.serifTitle(
              fontSize: 26,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),

          if (memory.lokasi.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 16,
                  color: AppColors.teal,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    memory.lokasi,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              memory.cerita,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.65),
            ),
          ),
        ],
      ),
    );
  }
}
