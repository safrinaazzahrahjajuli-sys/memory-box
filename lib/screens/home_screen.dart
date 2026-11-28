import 'dart:io';
import 'package:flutter/material.dart';
import '../models/memory.dart';
import '../models/scrapbook.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/sticker_catalog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/memory_card.dart';
import 'digital_polaroid_screen.dart';
import 'memory_detail_screen.dart';
import 'memory_form_screen.dart';
import 'scrapbook_studio_screen.dart';
import 'time_capsule_screen.dart';

/// Halaman Beranda (Dashboard utama MemoryBox).
class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final profile = state.profile;
    final greeting = DateFormatter.greetingForHour(DateTime.now().hour);
    final recentMemories = state.memories.take(6).toList();
    final myScrapbooks = state.scrapbooks.take(6).toList();
    final onThisDay = state.memoriesOnThisDay;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$greeting, ${profile.nama} ✨',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Every moment deserves a place.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onNavigateTab(4),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.softLavender,
                        backgroundImage: profile.fotoProfilPath != null &&
                                File(profile.fotoProfilPath!).existsSync()
                            ? FileImage(File(profile.fotoProfilPath!))
                            : null,
                        child: profile.fotoProfilPath == null ||
                                !File(profile.fotoProfilPath!).existsSync()
                            ? const Icon(
                                Icons.person_rounded,
                                color: AppColors.indigo,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Kartu Ringkasan & CTA Utama "Buat Scrapbook"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.indigo, Color(0xFF5D5EC2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.indigo.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _SummaryBadge(
                            count: '${state.memories.length}',
                            label: 'Kenangan',
                          ),
                          const SizedBox(width: 12),
                          _SummaryBadge(
                            count: '${state.scrapbooks.length}',
                            label: 'Scrapbook',
                          ),
                          const SizedBox(width: 12),
                          _SummaryBadge(
                            count: '${state.letters.length}',
                            label: 'Kapsul',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Abadikan cerita hari ini ke dalam halaman scrapbook estetik.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ScrapbookStudioScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.auto_fix_high_rounded),
                          label: const Text('Buat Scrapbook'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Akses Cepat ke Fitur Utama
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Akses Cepat',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.add_photo_alternate_rounded,
                            label: 'Tambah\nKenangan',
                            bgColor: AppColors.tealLight,
                            iconColor: AppColors.teal,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const MemoryFormScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.camera_enhance_rounded,
                            label: 'Digital\nPolaroid',
                            bgColor: AppColors.softLavender,
                            iconColor: AppColors.indigo,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const DigitalPolaroidScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.mark_email_unread_rounded,
                            label: 'Time\nCapsule',
                            bgColor: const Color(0xFFFFEFE6),
                            iconColor: const Color(0xFFE07A3F),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const TimeCapsuleScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bagian "Kenangan Hari Ini"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kenangan Hari Ini',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    if (onThisDay.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.softLavender.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: AppColors.indigo,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Belum ada kenangan tercatat di tanggal ${DateFormatter.formatShortDate(DateTime.now())}. Yuk buat satu hari ini!',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...onThisDay.map((m) => _OnThisDayCard(memory: m)),
                  ],
                ),
              ),
            ),

            // Bagian "Kenangan Terbaru"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kenangan Terbaru',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (state.memories.isNotEmpty)
                      TextButton(
                        onPressed: () => onNavigateTab(1),
                        child: const Text('Lihat Semua'),
                      ),
                  ],
                ),
              ),
            ),
            if (recentMemories.isEmpty)
              SliverToBoxAdapter(
                child: EmptyStateView(
                  icon: Icons.photo_album_outlined,
                  title: 'Belum Ada Kenangan',
                  subtitle:
                      'Simpan foto dan cerita berhargamu agar selalu bisa dikenang kembali.',
                  actionLabel: 'Tambah Kenangan',
                  onAction: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MemoryFormScreen()),
                    );
                  },
                ),
              )
            else
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 228,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: recentMemories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final memory = recentMemories[index];
                      return SizedBox(
                        width: 170,
                        child: MemoryCard(
                          memory: memory,
                          compact: true,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MemoryDetailScreen(memoryId: memory.id),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),

            // Bagian "Scrapbook Saya"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Scrapbook Saya',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ScrapbookStudioScreen(),
                          ),
                        );
                      },
                      child: const Text('+ Baru'),
                    ),
                  ],
                ),
              ),
            ),
            if (myScrapbooks.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.softLavender,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.indigo,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Belum ada scrapbook',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Coba 6 template siap pakai di Scrapbook Studio!',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final sb = myScrapbooks[index];
                      return _ScrapbookMiniCard(scrapbook: sb);
                    },
                    childCount: myScrapbooks.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final String count;
  final String label;

  const _SummaryBadge({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnThisDayCard extends StatelessWidget {
  final Kenangan memory;
  const _OnThisDayCard({required this.memory});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        tileColor: Theme.of(context).cardColor,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: memory.fotoPaths.isNotEmpty &&
                  File(memory.fotoPaths.first).existsSync()
              ? Image.file(
                  File(memory.fotoPaths.first),
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                )
              : Container(
                  width: 52,
                  height: 52,
                  color: AppColors.softLavender,
                  child: const Icon(Icons.photo, color: AppColors.indigo),
                ),
        ),
        title: Text(
          memory.judul,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(DateFormatter.formatFullDate(memory.tanggal)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MemoryDetailScreen(memoryId: memory.id),
            ),
          );
        },
      ),
    );
  }
}

class _ScrapbookMiniCard extends StatelessWidget {
  final Scrapbook scrapbook;
  const _ScrapbookMiniCard({required this.scrapbook});

  @override
  Widget build(BuildContext context) {
    final template = StickerCatalog.templateById(scrapbook.templateId);
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ScrapbookStudioScreen(existingScrapbook: scrapbook),
          ),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Color(scrapbook.coverColorValue),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  child: Icon(template.icon, color: AppColors.indigo, size: 18),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${scrapbook.pages.length} hal',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.indigo,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              scrapbook.judul,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.serifTitle(
                fontSize: 16,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
