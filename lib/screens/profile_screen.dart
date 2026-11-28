import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_storage_service.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../widgets/snackbar_helper.dart';

/// Halaman Profil pengguna: edit nama, foto profil, statistik, tema aplikasi, dan info aplikasi.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  static const List<int> _accentChoices = [
    0xFF159E9A, // Teal
    0xFF4546A6, // Indigo
    0xFF9B7EE0, // Lavender Deep
    0xFFF06C7D, // Coral
  ];

  Future<void> _changeProfilePhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final savedPath =
          await ImageStorageService.instance.persistImageFile(picked.path);
      if (!mounted) return;
      final state = MemoryBoxScope.of(context);
      await state.updateProfile(
        state.profile.copyWith(fotoProfilPath: savedPath),
      );
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Foto profil diperbarui!');
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal mengganti foto: $e', isError: true);
    }
  }

  Future<void> _editNameAndBio() async {
    final state = MemoryBoxScope.of(context);
    final nameController = TextEditingController(text: state.profile.nama);
    final bioController = TextEditingController(text: state.profile.bio);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Edit Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Pengguna'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bioController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Bio Singkat'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      final newName = nameController.text.trim();
      if (newName.isEmpty) {
        showMemoryBoxSnackBar(context, 'Nama tidak boleh kosong.', isError: true);
        return;
      }
      await state.updateProfile(
        state.profile.copyWith(
          nama: newName,
          bio: bioController.text.trim(),
        ),
      );
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Profil berhasil disimpan!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = MemoryBoxScope.of(context);
    final profile = state.profile;
    final hasPhoto = profile.fotoProfilPath != null &&
        File(profile.fotoProfilPath!).existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          // Kartu Profil
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.softLavender,
                      backgroundImage:
                          hasPhoto ? FileImage(File(profile.fotoProfilPath!)) : null,
                      child: !hasPhoto
                          ? const Icon(
                              Icons.person_rounded,
                              size: 44,
                              color: AppColors.indigo,
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _changeProfilePhoto,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  profile.nama,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  profile.bio,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _editNameAndBio,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Ubah Nama & Bio'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Statistik
          Row(
            children: [
              _StatCard(
                value: '${state.memories.length}',
                label: 'Kenangan',
                icon: Icons.favorite_rounded,
                color: AppColors.coral,
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '${state.scrapbooks.length}',
                label: 'Scrapbook',
                icon: Icons.auto_stories_rounded,
                color: AppColors.indigo,
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '${state.totalPhotos}',
                label: 'Foto',
                icon: Icons.photo_library_rounded,
                color: AppColors.teal,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Pengaturan Tema
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tampilan Aplikasi',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mode Gelap'),
                    subtitle: const Text('Mode terang aktif secara default'),
                    value: profile.isDarkMode,
                    onChanged: (val) {
                      state.updateProfile(profile.copyWith(isDarkMode: val));
                    },
                  ),
                ),
                const Divider(height: 20),
                const Text(
                  'Warna Aksen Tombol',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
                const SizedBox(height: 10),
                Row(
                  children: _accentChoices.map((colorVal) {
                    final selected = profile.accentColorValue == colorVal;
                    return GestureDetector(
                      onTap: () {
                        state.updateProfile(
                          profile.copyWith(accentColorValue: colorVal),
                        );
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryText
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: selected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Info Aplikasi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentang MemoryBox',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'MEMORYBOX — Every Moment Deserves a Place.\nVersi 1.0.0\n\nSeluruh foto, kenangan, scrapbook, dan surat Time Capsule tersimpan aman secara lokal di perangkatmu tanpa memerlukan akun atau koneksi internet.',
                  style: TextStyle(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
