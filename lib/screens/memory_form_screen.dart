import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/memory.dart';
import '../services/image_storage_service.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../widgets/category_chip.dart';
import '../widgets/snackbar_helper.dart';

/// Formulir untuk menambah kenangan baru atau mengedit kenangan yang sudah ada.
class MemoryFormScreen extends StatefulWidget {
  final Kenangan? existingMemory;

  const MemoryFormScreen({super.key, this.existingMemory});

  @override
  State<MemoryFormScreen> createState() => _MemoryFormScreenState();
}

class _MemoryFormScreenState extends State<MemoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _storyController = TextEditingController();
  final _locationController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  late DateTime _selectedDate;
  late String _selectedCategory;
  late List<String> _photoPaths;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMemory != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMemory;
    if (existing != null) {
      _titleController.text = existing.judul;
      _storyController.text = existing.cerita;
      _locationController.text = existing.lokasi;
      _selectedDate = existing.tanggal;
      _selectedCategory = existing.kategori;
      _photoPaths = List<String>.from(existing.fotoPaths);
    } else {
      _selectedDate = DateTime.now();
      _selectedCategory = MemoryCategories.all.first;
      _photoPaths = [];
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _storyController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 88);
      if (picked.isEmpty) return;
      final persisted = await ImageStorageService.instance
          .persistMultipleImages(picked.map((e) => e.path).toList());
      if (!mounted) return;
      setState(() {
        _photoPaths.addAll(persisted);
      });
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal memilih foto: $e', isError: true);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photoPaths.isEmpty) {
      showMemoryBoxSnackBar(
        context,
        'Pilih minimal satu foto untuk kenangan ini.',
        isError: true,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final existing = widget.existingMemory;
      final memory = Kenangan(
        id: existing?.id ?? const Uuid().v4(),
        judul: _titleController.text.trim(),
        tanggal: _selectedDate,
        cerita: _storyController.text.trim(),
        kategori: _selectedCategory,
        lokasi: _locationController.text.trim(),
        fotoPaths: _photoPaths,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      await MemoryBoxScope.of(context).saveMemory(memory);
      if (!mounted) return;
      showMemoryBoxSnackBar(
        context,
        _isEditing ? 'Kenangan berhasil diperbarui!' : 'Kenangan berhasil disimpan!',
      );
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Kenangan' : 'Tambah Kenangan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          children: [
            Text('Foto Kenangan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SizedBox(
              height: 118,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  GestureDetector(
                    onTap: _pickPhotos,
                    child: Container(
                      width: 106,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: AppColors.softLavender,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.indigo.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_rounded,
                            color: AppColors.indigo,
                            size: 32,
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Pilih Foto',
                            style: TextStyle(
                              color: AppColors.indigo,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ..._photoPaths.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final path = entry.value;
                    return Stack(
                      children: [
                        Container(
                          width: 106,
                          height: 118,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: File(path).existsSync()
                              ? Image.file(File(path), fit: BoxFit.cover)
                              : const Icon(Icons.broken_image_outlined),
                        ),
                        Positioned(
                          top: 6,
                          right: 18,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _photoPaths.removeAt(idx));
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Kenangan',
                hintText: 'Contoh: Sunset di Pantai Parangtritis',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Judul kenangan wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Kejadian',
                  suffixIcon: Icon(Icons.calendar_month_rounded),
                ),
                child: Text(DateFormatter.formatFullDate(_selectedDate)),
              ),
            ),
            const SizedBox(height: 16),

            Text('Kategori', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MemoryCategories.all.map((cat) {
                return CategoryChip(
                  label: cat,
                  selected: _selectedCategory == cat,
                  onTap: () => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Lokasi (Opsional)',
                hintText: 'Contoh: Yogyakarta, Kampus, Rumah',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _storyController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Cerita / Deskripsi',
                hintText: 'Ceritakan apa yang membuat momen ini spesial...',
                alignLabelWithHint: true,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Tuliskan sedikit cerita tentang kenangan ini.';
                }
                return null;
              },
            ),
            const SizedBox(height: 26),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _isEditing ? 'Simpan Perubahan' : 'Simpan Kenangan',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
