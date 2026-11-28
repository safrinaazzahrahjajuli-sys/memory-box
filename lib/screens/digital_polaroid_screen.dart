import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import '../services/image_storage_service.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../widgets/polaroid_frame.dart';
import '../widgets/snackbar_helper.dart';

/// Fitur Digital Polaroid: ubah foto menjadi kartu polaroid estetik dan ekspor sebagai PNG.
class DigitalPolaroidScreen extends StatefulWidget {
  const DigitalPolaroidScreen({super.key});

  @override
  State<DigitalPolaroidScreen> createState() => _DigitalPolaroidScreenState();
}

class _DigitalPolaroidScreenState extends State<DigitalPolaroidScreen> {
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _polaroidKey = GlobalKey();
  final _captionController = TextEditingController();

  String? _imagePath;
  DateTime _date = DateTime.now();
  bool _showDate = true;
  bool _showTape = true;
  int _frameColor = 0xFFFFFFFF;
  int _bgColor = 0xFFEAE5F8;
  bool _isSaving = false;

  static const List<int> _frameColors = [
    0xFFFFFFFF,
    0xFFFDF6E9,
    0xFFEAE5F8,
    0xFFE4F5F4,
    0xFF25283A,
  ];

  static const List<int> _bgColors = [
    0xFFEAE5F8,
    0xFFE4F5F4,
    0xFFF7F8FC,
    0xFFFFE8EE,
    0xFFF6EAD7,
    0xFF4546A6,
  ];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;
      final saved =
          await ImageStorageService.instance.persistImageFile(picked.path);
      if (!mounted) return;
      setState(() => _imagePath = saved);
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal memilih foto: $e', isError: true);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _exportPng({bool shareAfter = false}) async {
    if (_imagePath == null) {
      showMemoryBoxSnackBar(
        context,
        'Pilih foto terlebih dahulu sebelum menyimpan.',
        isError: true,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final boundary =
          _polaroidKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final result = await ImageStorageService.instance.savePngToDevice(
        pngBytes: byteData.buffer.asUint8List(),
        prefix: 'polaroid',
      );
      if (!mounted) return;

      if (shareAfter) {
        await ImageStorageService.instance.shareImageFile(
          result.internalPath,
          text: 'Kenangan Polaroid dari MemoryBox ✨',
        );
      } else {
        showMemoryBoxSnackBar(
          context,
          result.savedToGallery
              ? 'Kartu Polaroid disimpan ke Galeri!'
              : 'Kartu Polaroid disimpan di perangkat.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal menyimpan: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkFrame = Color(_frameColor).computeLuminance() < 0.3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Polaroid'),
        actions: [
          IconButton(
            tooltip: 'Bagikan',
            onPressed: _isSaving ? null : () => _exportPng(shareAfter: true),
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          // Pratinjau Polaroid yang akan dirender ke PNG
          Center(
            child: RepaintBoundary(
              key: _polaroidKey,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
                decoration: BoxDecoration(
                  color: Color(_bgColor),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: PolaroidFrame(
                    imagePath: _imagePath,
                    caption: _captionController.text,
                    dateText:
                        _showDate ? DateFormatter.formatShortDate(_date) : null,
                    frameColor: Color(_frameColor),
                    textColor:
                        isDarkFrame ? Colors.white : AppColors.primaryText,
                    showTape: _showTape,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.add_photo_alternate_rounded),
            label: Text(_imagePath == null ? 'Pilih Foto' : 'Ganti Foto'),
          ),
          const SizedBox(height: 14),

          TextField(
            controller: _captionController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Keterangan Polaroid',
              hintText: 'Contoh: Sore paling tenang di bulan ini',
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tampilkan Tanggal'),
                  value: _showDate,
                  onChanged: (v) => setState(() => _showDate = v),
                ),
              ),
              if (_showDate)
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(DateFormatter.formatShortDate(_date)),
                ),
            ],
          ),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tambahkan Washi Tape'),
            value: _showTape,
            onChanged: (v) => setState(() => _showTape = v),
          ),

          const SizedBox(height: 10),
          Text('Warna Bingkai Polaroid',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: _frameColors.map((c) {
              return _ColorDot(
                color: Color(c),
                selected: _frameColor == c,
                onTap: () => setState(() => _frameColor = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          Text('Warna Latar Belakang',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: _bgColors.map((c) {
              return _ColorDot(
                color: Color(c),
                selected: _bgColor == c,
                onTap: () => setState(() => _bgColor = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : () => _exportPng(shareAfter: false),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              label: const Text('Simpan Gambar ke Galeri'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.border,
            width: selected ? 3 : 1.2,
          ),
        ),
      ),
    );
  }
}
