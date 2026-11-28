import 'dart:io';
import 'package:flutter/material.dart';
import '../models/memory.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state_view.dart';
import 'memory_detail_screen.dart';
import 'memory_form_screen.dart';

/// Halaman Linimasa: mengelompokkan kenangan secara vertikal berdasarkan bulan & tahun dengan lompat cepat.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String? _selectedMonthKey;

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final memories = List<Kenangan>.from(state.memories)
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    // Kelompokkan berdasarkan "YYYY-MM"
    final Map<String, List<Kenangan>> grouped = {};
    for (final m in memories) {
      final key = '${m.tanggal.year}-${m.tanggal.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(m);
    }

    final monthKeys = grouped.keys.toList();
    final activeKeys = _selectedMonthKey != null && grouped.containsKey(_selectedMonthKey)
        ? [_selectedMonthKey!]
        : monthKeys;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Linimasa'),
      ),
      body: memories.isEmpty
          ? EmptyStateView(
              icon: Icons.timeline_rounded,
              title: 'Linimasa Masih Kosong',
              subtitle:
                  'Setiap kenangan yang kamu simpan akan tersusun rapi seperti jurnal perjalanan hidup.',
              actionLabel: 'Tambah Kenangan',
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MemoryFormScreen()),
                );
              },
            )
          : Column(
              children: [
                // Navigasi berdasarkan bulan
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CategoryChip(
                          label: 'Semua Bulan',
                          selected: _selectedMonthKey == null,
                          onTap: () => setState(() => _selectedMonthKey = null),
                        ),
                      ),
                      ...monthKeys.map((key) {
                        final sample = grouped[key]!.first.tanggal;
                        final label = DateFormatter.formatMonthYear(sample);
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            label: label,
                            selected: _selectedMonthKey == key,
                            onTap: () => setState(() => _selectedMonthKey = key),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    itemCount: activeKeys.length,
                    itemBuilder: (context, groupIdx) {
                      final key = activeKeys[groupIdx];
                      final items = grouped[key]!;
                      final headerLabel =
                          DateFormatter.formatMonthYear(items.first.tanggal);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.indigo,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    headerLabel,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${items.length} momen',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          ...items.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final m = entry.value;
                            final isLast = idx == items.length - 1;
                            return _TimelineRow(
                              memory: m,
                              isLast: isLast,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MemoryDetailScreen(memoryId: m.id),
                                  ),
                                );
                              },
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final Kenangan memory;
  final bool isLast;
  final VoidCallback onTap;

  const _TimelineRow({
    required this.memory,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = memory.fotoPaths.isNotEmpty &&
        File(memory.fotoPaths.first).existsSync();

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 18),
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.teal.withValues(alpha: 0.3),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.lavender.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: hasPhoto
                          ? Image.file(
                              File(memory.fotoPaths.first),
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 72,
                              height: 72,
                              color: AppColors.softLavender,
                              child: const Icon(
                                Icons.photo_outlined,
                                color: AppColors.indigo,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormatter.formatFullDate(memory.tanggal),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.teal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            memory.judul,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            memory.cerita,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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
          ),
        ],
      ),
    );
  }
}
