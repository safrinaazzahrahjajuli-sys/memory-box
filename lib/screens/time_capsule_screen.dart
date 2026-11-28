import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/time_capsule_letter.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/snackbar_helper.dart';

/// Fitur Time Capsule: tulis surat untuk diri sendiri di masa depan yang terkunci hingga tanggal pembukaan.
class TimeCapsuleScreen extends StatelessWidget {
  const TimeCapsuleScreen({super.key});

  Future<void> _openCreateDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    DateTime openDate = DateTime.now().add(const Duration(days: 30));
    int envelopeColor = 0xFFEAE5F8;

    final colors = [
      0xFFEAE5F8,
      0xFFE4F5F4,
      0xFFFFE8EE,
      0xFFFDF6E9,
    ];

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tulis Surat Time Capsule',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Surat',
                    hintText: 'Contoh: Untuk Diriku di Tahun 2027',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Isi Surat',
                    hintText: 'Tulis harapan, doa, atau pesan untuk dirimu nanti...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: openDate,
                      firstDate: now,
                      lastDate: DateTime(now.year + 20),
                    );
                    if (picked != null) {
                      setModalState(() => openDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Pembukaan',
                      suffixIcon: Icon(Icons.lock_clock_rounded),
                    ),
                    child: Text(DateFormatter.formatFullDate(openDate)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Warna Amplop',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: colors.map((c) {
                    return GestureDetector(
                      onTap: () => setModalState(() => envelopeColor = c),
                      child: Container(
                        width: 34,
                        height: 34,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: envelopeColor == c
                                ? AppColors.indigo
                                : AppColors.border,
                            width: envelopeColor == c ? 2.5 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (titleController.text.trim().isEmpty ||
                          bodyController.text.trim().isEmpty) {
                        showMemoryBoxSnackBar(
                          ctx,
                          'Judul dan isi surat wajib diisi.',
                          isError: true,
                        );
                        return;
                      }
                      Navigator.pop(ctx, true);
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Segel & Simpan Surat'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true && context.mounted) {
      final letter = SuratMasaDepan(
        id: const Uuid().v4(),
        judul: titleController.text.trim(),
        isi: bodyController.text.trim(),
        tanggalBuat: DateTime.now(),
        tanggalBuka: openDate,
        amplopColorValue: envelopeColor,
      );
      await MemoryBoxScope.of(context).saveLetter(letter);
      if (!context.mounted) return;
      showMemoryBoxSnackBar(context, 'Surat Time Capsule disegel!');
    }
  }

  Future<void> _handleOpenLetter(
    BuildContext context,
    SuratMasaDepan letter,
  ) async {
    if (!letter.isUnlocked) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.lock_rounded, color: AppColors.indigo),
              SizedBox(width: 8),
              Text('Masih Terkunci'),
            ],
          ),
          content: Text(
            'Surat "${letter.judul}" baru dapat dibuka pada ${DateFormatter.formatFullDate(letter.tanggalBuka)} (${letter.daysRemaining} hari lagi).',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Oke, Aku Tunggu'),
            ),
          ],
        ),
      );
      return;
    }

    await MemoryBoxScope.of(context).markLetterOpened(letter);
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          letter.judul,
          style: AppTheme.serifTitle(fontSize: 22),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Ditulis pada ${DateFormatter.formatFullDate(letter.tanggalBuat)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const Divider(height: 20),
              Text(
                letter.isi,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final letters = state.letters;

    return Scaffold(
      appBar: AppBar(title: const Text('Time Capsule')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateDialog(context),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Tulis Surat'),
      ),
      body: letters.isEmpty
          ? EmptyStateView(
              icon: Icons.mark_email_unread_outlined,
              title: 'Belum Ada Surat Masa Depan',
              subtitle:
                  'Tulis surat untuk dirimu di masa depan dan kunci hingga tanggal spesial pilihanmu.',
              actionLabel: 'Tulis Surat Pertama',
              onAction: () => _openCreateDialog(context),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
              itemCount: letters.length,
              itemBuilder: (context, index) {
                final letter = letters[index];
                final unlocked = letter.isUnlocked;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Color(letter.amplopColorValue),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(
                        unlocked
                            ? Icons.mark_email_read_rounded
                            : Icons.lock_rounded,
                        color: unlocked ? AppColors.teal : AppColors.indigo,
                      ),
                    ),
                    title: Text(
                      letter.judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryText,
                      ),
                    ),
                    subtitle: Text(
                      unlocked
                          ? 'Terbuka! Ketuk untuk membaca surat'
                          : 'Dibuka ${DateFormatter.formatFullDate(letter.tanggalBuka)} (${letter.daysRemaining} hari lagi)',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                      ),
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context: context,
                          title: 'Hapus Surat?',
                          message:
                              'Surat "${letter.judul}" akan dihapus permanen.',
                        );
                        if (ok && context.mounted) {
                          await state.deleteLetter(letter.id);
                          if (context.mounted) {
                            showMemoryBoxSnackBar(context, 'Surat dihapus.');
                          }
                        }
                      },
                    ),
                    onTap: () => _handleOpenLetter(context, letter),
                  ),
                );
              },
            ),
    );
  }
}
