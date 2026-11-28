import 'package:flutter/material.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../utils/sticker_catalog.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/snackbar_helper.dart';
import 'digital_polaroid_screen.dart';
import 'memory_form_screen.dart';
import 'scrapbook_studio_screen.dart';
import 'time_capsule_screen.dart';

/// Halaman Buat: pusat kreasi untuk Scrapbook Studio, Tambah Kenangan, Digital Polaroid, dan Time Capsule.
class CreateHubScreen extends StatelessWidget {
  const CreateHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Studio Kreasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Apa yang ingin kamu buat hari ini?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),

          _CreateOptionCard(
            title: 'Scrapbook Studio',
            subtitle:
                'Desain halaman scrapbook multi-halaman dengan foto, teks, stiker, washi tape, dan ekspor PNG.',
            icon: Icons.auto_fix_high_rounded,
            accentColor: AppColors.teal,
            bgColor: AppColors.tealLight,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ScrapbookStudioScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          _CreateOptionCard(
            title: 'Tambah Kenangan Baru',
            subtitle:
                'Simpan beberapa foto dari galeri lengkap dengan cerita, tanggal, kategori, dan lokasi.',
            icon: Icons.add_photo_alternate_rounded,
            accentColor: AppColors.indigo,
            bgColor: AppColors.indigoLight,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const MemoryFormScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          _CreateOptionCard(
            title: 'Digital Polaroid',
            subtitle:
                'Ubah fotomu menjadi kartu polaroid estetik dengan tulisan tangan dan simpan ke galeri.',
            icon: Icons.camera_enhance_rounded,
            accentColor: const Color(0xFF7D65C9),
            bgColor: AppColors.softLavender,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const DigitalPolaroidScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          _CreateOptionCard(
            title: 'Time Capsule',
            subtitle:
                'Tulis surat rahasia untuk dirimu di masa depan yang hanya terbuka pada tanggal pilihanmu.',
            icon: Icons.mark_email_unread_rounded,
            accentColor: const Color(0xFFE07A3F),
            bgColor: const Color(0xFFFFEFE6),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TimeCapsuleScreen(),
                ),
              );
            },
          ),

          if (state.scrapbooks.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text(
              'Lanjutkan Scrapbook (${state.scrapbooks.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ...state.scrapbooks.map((sb) {
              final tpl = StickerCatalog.templateById(sb.templateId);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(sb.coverColorValue),
                    child: Icon(tpl.icon, color: AppColors.indigo, size: 20),
                  ),
                  title: Text(sb.judul),
                  subtitle: Text('${tpl.name} • ${sb.pages.length} halaman'),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                    ),
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context: context,
                        title: 'Hapus Scrapbook?',
                        message:
                            'Scrapbook "${sb.judul}" akan dihapus permanen.',
                      );
                      if (ok && context.mounted) {
                        await state.deleteScrapbook(sb.id);
                        if (context.mounted) {
                          showMemoryBoxSnackBar(context, 'Scrapbook dihapus.');
                        }
                      }
                    },
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ScrapbookStudioScreen(existingScrapbook: sb),
                      ),
                    );
                  },
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _CreateOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _CreateOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: accentColor, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText),
          ],
        ),
      ),
    );
  }
}
