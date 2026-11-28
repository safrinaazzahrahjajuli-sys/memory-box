import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/scrapbook.dart';
import '../services/image_storage_service.dart';
import '../services/memory_box_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/sticker_catalog.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/polaroid_frame.dart';
import '../widgets/snackbar_helper.dart';
import '../widgets/sticker_renderer.dart';

/// Editor Scrapbook Studio interaktif: multi-halaman, 6 template, drag/resize/rotate elemen,
/// stiker dekoratif, latar belakang berpola, tata letak foto otomatis, simpan SQLite, dan ekspor PNG.
class ScrapbookStudioScreen extends StatefulWidget {
  final Scrapbook? existingScrapbook;

  const ScrapbookStudioScreen({super.key, this.existingScrapbook});

  @override
  State<ScrapbookStudioScreen> createState() => _ScrapbookStudioScreenState();
}

class _ScrapbookStudioScreenState extends State<ScrapbookStudioScreen> {
  final Uuid _uuid = const Uuid();
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _canvasKey = GlobalKey();

  Scrapbook? _scrapbook;
  int _currentPageIndex = 0;
  String? _selectedElementId;
  bool _isSaving = false;
  bool _isExporting = false;

  // Untuk gestur geser/cubit/putar langsung di kanvas
  Offset _startFocal = Offset.zero;
  double _startX = 0;
  double _startY = 0;
  double _startScale = 1.0;
  double _startRotation = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.existingScrapbook != null) {
      _scrapbook = widget.existingScrapbook;
    }
  }

  HalamanScrapbook get _currentPage => _scrapbook!.pages[_currentPageIndex];

  ElemenScrapbook? get _selectedElement {
    if (_selectedElementId == null || _scrapbook == null) return null;
    final idx =
        _currentPage.elements.indexWhere((e) => e.id == _selectedElementId);
    return idx == -1 ? null : _currentPage.elements[idx];
  }

  void _createFromTemplate(ScrapbookTemplate template, String customTitle) {
    final sbId = _uuid.v4();
    final now = DateTime.now();
    final firstPage = StickerCatalog.buildStarterPage(
      scrapbookId: sbId,
      templateId: template.id,
      pageIndex: 0,
    );
    setState(() {
      _scrapbook = Scrapbook(
        id: sbId,
        judul: customTitle.trim().isEmpty ? template.name : customTitle.trim(),
        templateId: template.id,
        coverColorValue: template.coverColorValue,
        pages: [firstPage],
        createdAt: now,
        updatedAt: now,
      );
      _currentPageIndex = 0;
      _selectedElementId = null;
    });
  }

  void _updateCurrentPage(HalamanScrapbook updatedPage) {
    final pages = List<HalamanScrapbook>.from(_scrapbook!.pages);
    pages[_currentPageIndex] = updatedPage;
    setState(() {
      _scrapbook = _scrapbook!.copyWith(
        pages: pages,
        updatedAt: DateTime.now(),
      );
    });
  }

  void _updateElement(ElemenScrapbook updated) {
    final elements = List<ElemenScrapbook>.from(_currentPage.elements);
    final idx = elements.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      elements[idx] = updated;
      _updateCurrentPage(_currentPage.copyWith(elements: elements));
    }
  }

  void _addElement(ElemenScrapbook element) {
    final elements = List<ElemenScrapbook>.from(_currentPage.elements)
      ..add(element);
    _updateCurrentPage(_currentPage.copyWith(elements: elements));
    setState(() => _selectedElementId = element.id);
  }

  void _deleteSelectedElement() {
    if (_selectedElementId == null) return;
    final elements = List<ElemenScrapbook>.from(_currentPage.elements)
      ..removeWhere((e) => e.id == _selectedElementId);
    _updateCurrentPage(_currentPage.copyWith(elements: elements));
    setState(() => _selectedElementId = null);
  }

  void _addNewPage() {
    final newPage = HalamanScrapbook(
      id: _uuid.v4(),
      scrapbookId: _scrapbook!.id,
      pageIndex: _scrapbook!.pages.length,
      backgroundColorValue: _currentPage.backgroundColorValue,
      backgroundPattern: _currentPage.backgroundPattern,
      elements: const [],
    );
    final pages = List<HalamanScrapbook>.from(_scrapbook!.pages)..add(newPage);
    setState(() {
      _scrapbook = _scrapbook!.copyWith(pages: pages, updatedAt: DateTime.now());
      _currentPageIndex = pages.length - 1;
      _selectedElementId = null;
    });
  }

  Future<void> _deleteCurrentPage() async {
    if (_scrapbook!.pages.length <= 1) {
      showMemoryBoxSnackBar(context, 'Minimal harus ada 1 halaman.', isError: true);
      return;
    }
    final ok = await showConfirmDialog(
      context: context,
      title: 'Hapus Halaman Ini?',
      message: 'Seluruh elemen pada halaman ${_currentPageIndex + 1} akan dihapus.',
    );
    if (!ok) return;
    final pages = List<HalamanScrapbook>.from(_scrapbook!.pages)
      ..removeAt(_currentPageIndex);
    setState(() {
      _scrapbook = _scrapbook!.copyWith(pages: pages, updatedAt: DateTime.now());
      _currentPageIndex =
          _currentPageIndex >= pages.length ? pages.length - 1 : _currentPageIndex;
      _selectedElementId = null;
    });
  }

  Future<void> _addPhoto({required bool asPolaroid}) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
      );
      if (picked == null || !mounted) return;
      final savedPath =
          await ImageStorageService.instance.persistImageFile(picked.path);
      if (!mounted) return;

      _addElement(
        ElemenScrapbook(
          id: _uuid.v4(),
          pageId: _currentPage.id,
          type: asPolaroid ? ElemenType.polaroid : ElemenType.photo,
          content: savedPath,
          x: 65,
          y: 120,
          width: asPolaroid ? 170 : 165,
          height: asPolaroid ? 210 : 165,
          zIndex: _currentPage.elements.length,
          extra: asPolaroid ? {'caption': 'Momen manis'} : const {},
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal menambah foto: $e', isError: true);
    }
  }

  void _showAddPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Tambahkan Foto', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.photo_rounded, color: AppColors.teal),
                title: const Text('Foto Biasa (Sudut Membulat)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _addPhoto(asPolaroid: false);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_camera_back_rounded, color: AppColors.indigo),
                title: const Text('Bingkai Polaroid Klasik'),
                onTap: () {
                  Navigator.pop(ctx);
                  _addPhoto(asPolaroid: true);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showTextEditor({ElemenScrapbook? existing}) async {
    final controller = TextEditingController(text: existing?.content ?? '');
    String font = existing?.fontFamily ?? 'Poppins';
    int colorVal = existing?.colorValue ?? AppColors.primaryText.toARGB32();
    double fontSize = existing?.fontSize ?? 20.0;

    final colors = [
      AppColors.primaryText.toARGB32(),
      AppColors.indigo.toARGB32(),
      AppColors.teal.toARGB32(),
      AppColors.coral.toARGB32(),
      0xFF7D65C9,
      0xFFFFFFFF,
    ];

    final confirmed = await showModalBottomSheet<bool>(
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Tambah Teks' : 'Edit Teks',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Tulis catatan atau kutipan kenangan...',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: ['Poppins', 'Inter', 'Playfair'].map((f) {
                  final selected = font == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      onSelected: (_) => setModalState(() => font = f),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Ukuran:', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: fontSize,
                      min: 12,
                      max: 34,
                      onChanged: (v) => setModalState(() => fontSize = v),
                    ),
                  ),
                ],
              ),
              Row(
                children: colors.map((c) {
                  return GestureDetector(
                    onTap: () => setModalState(() => colorVal = c),
                    child: Container(
                      width: 30,
                      height: 30,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorVal == c
                              ? AppColors.teal
                              : AppColors.border,
                          width: colorVal == c ? 2.5 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Terapkan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true && controller.text.trim().isNotEmpty) {
      if (existing != null) {
        _updateElement(
          existing.copyWith(
            content: controller.text.trim(),
            fontFamily: font,
            fontSize: fontSize,
            colorValue: colorVal,
          ),
        );
      } else {
        _addElement(
          ElemenScrapbook(
            id: _uuid.v4(),
            pageId: _currentPage.id,
            type: ElemenType.text,
            content: controller.text.trim(),
            x: 50,
            y: 170,
            width: 220,
            height: 60,
            fontFamily: font,
            fontSize: fontSize,
            colorValue: colorVal,
            zIndex: _currentPage.elements.length,
          ),
        );
      }
    }
  }

  void _showStickerPicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pilih Stiker & Dekorasi',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              SizedBox(
                height: 280,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: StickerCatalog.stickers.length,
                  itemBuilder: (_, index) {
                    final item = StickerCatalog.stickers[index];
                    final isWashi = item.id.startsWith('washi_');
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        _addElement(
                          ElemenScrapbook(
                            id: _uuid.v4(),
                            pageId: _currentPage.id,
                            type: ElemenType.sticker,
                            content: item.id,
                            x: 110,
                            y: 160,
                            width: isWashi ? 120 : 68,
                            height: isWashi ? 30 : 68,
                            colorValue: item.defaultColor.toARGB32(),
                            zIndex: _currentPage.elements.length,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Center(
                                child: StickerRenderer(
                                  stickerId: item.id,
                                  color: item.defaultColor,
                                  width: isWashi ? 56 : 36,
                                  height: isWashi ? 18 : 36,
                                ),
                              ),
                            ),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBackgroundPicker() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Latar Belakang Halaman',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              const Text('Warna Kertas', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: StickerCatalog.backgroundColors.map((c) {
                  final selected = _currentPage.backgroundColorValue == c;
                  return GestureDetector(
                    onTap: () {
                      _updateCurrentPage(
                        _currentPage.copyWith(backgroundColorValue: c),
                      );
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? AppColors.teal : AppColors.border,
                          width: selected ? 3 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              const Text('Pola Kertas', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: StickerCatalog.backgroundPatterns.map((pat) {
                  final selected = _currentPage.backgroundPattern == pat;
                  return ChoiceChip(
                    label: Text(pat.toUpperCase()),
                    selected: selected,
                    onSelected: (_) {
                      _updateCurrentPage(
                        _currentPage.copyWith(backgroundPattern: pat),
                      );
                      Navigator.pop(ctx);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Mengatur ulang tata letak foto di halaman saat ini secara rapi (Grid / Kolase).
  void _arrangePhotosLayout() {
    final photos = _currentPage.elements
        .where((e) => e.type == ElemenType.photo || e.type == ElemenType.polaroid)
        .toList();
    if (photos.isEmpty) {
      showMemoryBoxSnackBar(
        context,
        'Tambahkan minimal 1 foto terlebih dahulu untuk mengatur tata letak.',
        isError: true,
      );
      return;
    }

    final others = _currentPage.elements
        .where((e) => e.type != ElemenType.photo && e.type != ElemenType.polaroid)
        .toList();

    final List<ElemenScrapbook> arranged = [...others];
    for (int i = 0; i < photos.length; i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final angle = (i.isEven ? -0.04 : 0.04);
      arranged.add(
        photos[i].copyWith(
          x: 20.0 + col * 155.0,
          y: 85.0 + row * 165.0,
          width: 142,
          height: photos[i].type == ElemenType.polaroid ? 176 : 142,
          rotation: angle,
          scale: 1.0,
        ),
      );
    }

    _updateCurrentPage(_currentPage.copyWith(elements: arranged));
    showMemoryBoxSnackBar(context, 'Tata letak foto dirapikan!');
  }

  Future<void> _saveScrapbook() async {
    if (_scrapbook == null) return;
    setState(() => _isSaving = true);
    try {
      await MemoryBoxScope.of(context).saveScrapbook(_scrapbook!);
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Scrapbook tersimpan permanen!');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _exportCurrentPagePng() async {
    setState(() {
      _selectedElementId = null;
      _isExporting = true;
    });
    // Beri 1 frame agar border seleksi hilang sebelum dirender ke PNG
    await Future<void>.delayed(const Duration(milliseconds: 60));

    try {
      final boundary =
          _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final result = await ImageStorageService.instance.savePngToDevice(
        pngBytes: byteData.buffer.asUint8List(),
        prefix: 'scrapbook_hal${_currentPageIndex + 1}',
      );
      if (!mounted) return;
      showMemoryBoxSnackBar(
        context,
        result.savedToGallery
            ? 'Halaman diekspor sebagai PNG ke Galeri!'
            : 'PNG disimpan di penyimpanan aplikasi.',
      );
    } catch (e) {
      if (!mounted) return;
      showMemoryBoxSnackBar(context, 'Gagal mengekspor PNG: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _renameScrapbook() async {
    final controller = TextEditingController(text: _scrapbook!.judul);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Judul Scrapbook'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Masukkan judul scrapbook'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok == true && controller.text.trim().isNotEmpty) {
      setState(() {
        _scrapbook = _scrapbook!.copyWith(judul: controller.text.trim());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_scrapbook == null) {
      return _TemplateSelectionView(onSelectTemplate: _createFromTemplate);
    }

    final selected = _selectedElement;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _renameScrapbook,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  _scrapbook!.judul,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.edit_outlined, size: 16),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Ekspor PNG',
            onPressed: _isExporting ? null : _exportCurrentPagePng,
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onPressed: _isSaving ? null : _saveScrapbook,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('Simpan'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Navigasi Multi-Halaman
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ...List.generate(_scrapbook!.pages.length, (i) {
                  final active = i == _currentPageIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('Hal ${i + 1}'),
                      selected: active,
                      onSelected: (_) {
                        setState(() {
                          _currentPageIndex = i;
                          _selectedElementId = null;
                        });
                      },
                    ),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Halaman'),
                  onPressed: _addNewPage,
                ),
                if (_scrapbook!.pages.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: IconButton(
                      tooltip: 'Hapus Halaman Ini',
                      icon: const Icon(Icons.delete_sweep_outlined,
                          color: AppColors.danger, size: 20),
                      onPressed: _deleteCurrentPage,
                    ),
                  ),
              ],
            ),
          ),

          // Kanvas Scrapbook Interaktif
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: RepaintBoundary(
                    key: _canvasKey,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedElementId = null),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(_currentPage.backgroundColorValue),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border, width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _PagePatternPainter(
                                  pattern: _currentPage.backgroundPattern,
                                  baseColor: Color(_currentPage.backgroundColorValue),
                                ),
                              ),
                            ),
                            ..._currentPage.elements.map((el) {
                              final isSelected = el.id == _selectedElementId;
                              return Positioned(
                                left: el.x,
                                top: el.y,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() => _selectedElementId = el.id);
                                  },
                                  onDoubleTap: () {
                                    if (el.type == ElemenType.text) {
                                      _showTextEditor(existing: el);
                                    }
                                  },
                                  onScaleStart: (details) {
                                    setState(() => _selectedElementId = el.id);
                                    _startFocal = details.focalPoint;
                                    _startX = el.x;
                                    _startY = el.y;
                                    _startScale = el.scale;
                                    _startRotation = el.rotation;
                                  },
                                  onScaleUpdate: (details) {
                                    final delta = details.focalPoint - _startFocal;
                                    _updateElement(
                                      el.copyWith(
                                        x: _startX + delta.dx,
                                        y: _startY + delta.dy,
                                        scale: (_startScale * details.scale)
                                            .clamp(0.45, 2.6),
                                        rotation: _startRotation + details.rotation,
                                      ),
                                    );
                                  },
                                  child: Transform.rotate(
                                    angle: el.rotation,
                                    child: Transform.scale(
                                      scale: el.scale,
                                      child: Container(
                                        width: el.width,
                                        height: el.height,
                                        decoration: isSelected
                                            ? BoxDecoration(
                                                border: Border.all(
                                                  color: AppColors.teal,
                                                  width: 2,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              )
                                            : null,
                                        child: _buildElementContent(el),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Kontrol Cepat Elemen Terpilih (Ukuran, Putar, Edit, Hapus)
          if (selected != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.zoom_out_map_rounded, size: 18),
                  Expanded(
                    child: Slider(
                      value: selected.scale.clamp(0.45, 2.5),
                      min: 0.45,
                      max: 2.5,
                      onChanged: (v) => _updateElement(selected.copyWith(scale: v)),
                    ),
                  ),
                  const Icon(Icons.rotate_right_rounded, size: 18),
                  Expanded(
                    child: Slider(
                      value: selected.rotation.clamp(-3.14, 3.14),
                      min: -3.14,
                      max: 3.14,
                      onChanged: (v) =>
                          _updateElement(selected.copyWith(rotation: v)),
                    ),
                  ),
                  if (selected.type == ElemenType.text)
                    IconButton(
                      tooltip: 'Edit Teks',
                      icon: const Icon(Icons.edit_rounded, color: AppColors.indigo),
                      onPressed: () => _showTextEditor(existing: selected),
                    ),
                  IconButton(
                    tooltip: 'Hapus Elemen',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.danger),
                    onPressed: _deleteSelectedElement,
                  ),
                ],
              ),
            ),

          // Toolbar Utama Studio
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _StudioToolButton(
                      icon: Icons.add_photo_alternate_rounded,
                      label: 'Foto',
                      onTap: _showAddPhotoOptions,
                    ),
                    _StudioToolButton(
                      icon: Icons.text_fields_rounded,
                      label: 'Teks',
                      onTap: () => _showTextEditor(),
                    ),
                    _StudioToolButton(
                      icon: Icons.emoji_emotions_outlined,
                      label: 'Stiker',
                      onTap: _showStickerPicker,
                    ),
                    _StudioToolButton(
                      icon: Icons.palette_outlined,
                      label: 'Latar',
                      onTap: _showBackgroundPicker,
                    ),
                    _StudioToolButton(
                      icon: Icons.grid_view_rounded,
                      label: 'Tata Letak',
                      onTap: _arrangePhotosLayout,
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

  Widget _buildElementContent(ElemenScrapbook el) {
    switch (el.type) {
      case ElemenType.photo:
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: File(el.content).existsSync()
              ? Image.file(File(el.content), fit: BoxFit.cover)
              : Container(
                  color: AppColors.softLavender,
                  child: const Icon(Icons.photo, color: AppColors.indigo),
                ),
        );
      case ElemenType.polaroid:
        return PolaroidFrame(
          imagePath: el.content,
          caption: (el.extra['caption'] as String?) ?? '',
        );
      case ElemenType.text:
        TextStyle style;
        if (el.fontFamily == 'Playfair') {
          style = AppTheme.serifTitle(
            fontSize: el.fontSize,
            color: Color(el.colorValue),
          );
        } else {
          style = TextStyle(
            fontSize: el.fontSize,
            fontWeight: FontWeight.w600,
            color: Color(el.colorValue),
          );
        }
        return Center(
          child: Text(
            el.content,
            textAlign: TextAlign.center,
            style: style,
          ),
        );
      case ElemenType.sticker:
        return StickerRenderer(
          stickerId: el.content,
          color: Color(el.colorValue),
          width: el.width,
          height: el.height,
        );
    }
  }
}

class _TemplateSelectionView extends StatefulWidget {
  final void Function(ScrapbookTemplate template, String title) onSelectTemplate;

  const _TemplateSelectionView({required this.onSelectTemplate});

  @override
  State<_TemplateSelectionView> createState() => _TemplateSelectionViewState();
}

class _TemplateSelectionViewState extends State<_TemplateSelectionView> {
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Template Scrapbook')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Nama Scrapbook (Opsional)',
              hintText: 'Contoh: Liburan Bali 2026',
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '6 Template Pilihan',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.96,
            ),
            itemCount: StickerCatalog.templates.length,
            itemBuilder: (context, index) {
              final tpl = StickerCatalog.templates[index];
              return InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => widget.onSelectTemplate(tpl, _titleController.text),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(tpl.coverColorValue),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(tpl.icon, color: AppColors.indigo),
                      ),
                      const Spacer(),
                      Text(
                        tpl.name,
                        style: AppTheme.serifTitle(
                          fontSize: 17,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tpl.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StudioToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StudioToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.indigo, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _PagePatternPainter extends CustomPainter {
  final String pattern;
  final Color baseColor;

  _PagePatternPainter({required this.pattern, required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (pattern == 'solid') return;

    final isDarkBg = baseColor.computeLuminance() < 0.3;
    final lineColor = isDarkBg
        ? Colors.white.withValues(alpha: 0.12)
        : AppColors.indigo.withValues(alpha: 0.10);
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    switch (pattern) {
      case 'dots':
        for (double y = 16; y < size.height; y += 22) {
          for (double x = 16; x < size.width; x += 22) {
            canvas.drawCircle(Offset(x, y), 1.4, paint);
          }
        }
        break;
      case 'grid':
        for (double x = 22; x < size.width; x += 22) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
        for (double y = 22; y < size.height; y += 22) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
        break;
      case 'lined':
        for (double y = 28; y < size.height; y += 24) {
          canvas.drawLine(Offset(14, y), Offset(size.width - 14, y), paint);
        }
        break;
      case 'gingham':
        final bandPaint = Paint()
          ..color = AppColors.lavender.withValues(alpha: 0.14);
        for (double x = 0; x < size.width; x += 36) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 18, size.height), bandPaint);
        }
        for (double y = 0; y < size.height; y += 36) {
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, 18), bandPaint);
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _PagePatternPainter oldDelegate) =>
      oldDelegate.pattern != pattern || oldDelegate.baseColor != baseColor;
}
