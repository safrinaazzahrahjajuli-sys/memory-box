import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/scrapbook.dart';
import '../theme/app_colors.dart';

/// Definisi template scrapbook siap pakai.
class ScrapbookTemplate {
  final String id;
  final String name;
  final String subtitle;
  final int coverColorValue;
  final int defaultBgColorValue;
  final String defaultPattern;
  final IconData icon;

  const ScrapbookTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.coverColorValue,
    required this.defaultBgColorValue,
    required this.defaultPattern,
    required this.icon,
  });
}

class StickerItem {
  final String id;
  final String label;
  final String category;
  final Color defaultColor;

  const StickerItem({
    required this.id,
    required this.label,
    required this.category,
    required this.defaultColor,
  });
}

/// Katalog 6 template scrapbook dan koleksi stiker dekoratif MemoryBox.
class StickerCatalog {
  StickerCatalog._();

  static const List<ScrapbookTemplate> templates = [
    ScrapbookTemplate(
      id: 'polaroid_memories',
      name: 'Polaroid Memories',
      subtitle: 'Bingkai klasik & catatan manis',
      coverColorValue: 0xFFEAE5F8,
      defaultBgColorValue: 0xFFFFFFFF,
      defaultPattern: 'dots',
      icon: Icons.photo_camera_back_rounded,
    ),
    ScrapbookTemplate(
      id: 'travel_diary',
      name: 'Travel Diary',
      subtitle: 'Jejak petualangan & destinasi',
      coverColorValue: 0xFFE4F5F4,
      defaultBgColorValue: 0xFFFBFDFC,
      defaultPattern: 'grid',
      icon: Icons.flight_takeoff_rounded,
    ),
    ScrapbookTemplate(
      id: 'best_friends',
      name: 'Best Friends Forever',
      subtitle: 'Momen seru bareng sahabat',
      coverColorValue: 0xFFFFE8EE,
      defaultBgColorValue: 0xFFFFFBFD,
      defaultPattern: 'dots',
      icon: Icons.favorite_rounded,
    ),
    ScrapbookTemplate(
      id: 'minimalist_journal',
      name: 'Minimalist Journal',
      subtitle: 'Bersih, rapi, dan estetik',
      coverColorValue: 0xFFECECFC,
      defaultBgColorValue: 0xFFFFFFFF,
      defaultPattern: 'solid',
      icon: Icons.auto_awesome_mosaic_rounded,
    ),
    ScrapbookTemplate(
      id: 'campus_memories',
      name: 'Campus Memories',
      subtitle: 'Kisah kuliah, tugas, & wisuda',
      coverColorValue: 0xFFE6F0FF,
      defaultBgColorValue: 0xFFFCFDFF,
      defaultPattern: 'lined',
      icon: Icons.school_rounded,
    ),
    ScrapbookTemplate(
      id: 'vintage_scrapbook',
      name: 'Vintage Scrapbook',
      subtitle: 'Nuansa hangat & nostalgia kertas lama',
      coverColorValue: 0xFFF6EAD7,
      defaultBgColorValue: 0xFFFDF8F0,
      defaultPattern: 'gingham',
      icon: Icons.history_edu_rounded,
    ),
  ];

  static const List<int> backgroundColors = [
    0xFFFFFFFF,
    0xFFF7F8FC,
    0xFFEAE5F8,
    0xFFE4F5F4,
    0xFFFFF4E6,
    0xFFFFEBF0,
    0xFFFDF8F0,
    0xFF25283A,
  ];

  static const List<String> backgroundPatterns = [
    'solid',
    'dots',
    'grid',
    'lined',
    'gingham',
  ];

  static const List<StickerItem> stickers = [
    // Washi Tape
    StickerItem(id: 'washi_lavender', label: 'Washi Lavender', category: 'Washi Tape', defaultColor: AppColors.lavender),
    StickerItem(id: 'washi_teal', label: 'Washi Teal', category: 'Washi Tape', defaultColor: AppColors.teal),
    StickerItem(id: 'washi_indigo', label: 'Washi Indigo', category: 'Washi Tape', defaultColor: AppColors.indigo),
    StickerItem(id: 'washi_coral', label: 'Washi Coral', category: 'Washi Tape', defaultColor: AppColors.coral),
    // Bintang & Sparkle
    StickerItem(id: 'star_sparkle', label: 'Sparkle', category: 'Bintang', defaultColor: AppColors.amber),
    StickerItem(id: 'star_outline', label: 'Bintang', category: 'Bintang', defaultColor: AppColors.indigo),
    StickerItem(id: 'star_shooting', label: 'Bintang Jatuh', category: 'Bintang', defaultColor: AppColors.teal),
    // Hati
    StickerItem(id: 'heart_solid', label: 'Hati', category: 'Hati', defaultColor: AppColors.coral),
    StickerItem(id: 'heart_double', label: 'Dua Hati', category: 'Hati', defaultColor: AppColors.lavender),
    // Bunga
    StickerItem(id: 'flower_daisy', label: 'Daisy', category: 'Bunga', defaultColor: AppColors.amber),
    StickerItem(id: 'flower_tulip', label: 'Tulip', category: 'Bunga', defaultColor: AppColors.coral),
    StickerItem(id: 'flower_clover', label: 'Daun', category: 'Bunga', defaultColor: AppColors.teal),
    // Doodle & Lucu
    StickerItem(id: 'doodle_smile', label: 'Senyum', category: 'Doodle', defaultColor: AppColors.amber),
    StickerItem(id: 'doodle_cloud', label: 'Awan', category: 'Doodle', defaultColor: AppColors.lavender),
    StickerItem(id: 'doodle_rainbow', label: 'Pelangi', category: 'Doodle', defaultColor: AppColors.coral),
    StickerItem(id: 'doodle_camera', label: 'Kamera', category: 'Doodle', defaultColor: AppColors.indigo),
    StickerItem(id: 'doodle_ticket', label: 'Tiket', category: 'Ornamen', defaultColor: AppColors.teal),
    StickerItem(id: 'doodle_stamp', label: 'Perangko', category: 'Ornamen', defaultColor: AppColors.indigo),
    StickerItem(id: 'ornament_ribbon', label: 'Pita', category: 'Ornamen', defaultColor: AppColors.coral),
    StickerItem(id: 'ornament_crown', label: 'Mahkota', category: 'Ornamen', defaultColor: AppColors.amber),
  ];

  static ScrapbookTemplate templateById(String id) {
    return templates.firstWhere(
      (t) => t.id == id,
      orElse: () => templates.first,
    );
  }

  /// Menghasilkan halaman awal lengkap dengan dekorasi & tata letak sesuai template yang dipilih.
  static HalamanScrapbook buildStarterPage({
    required String scrapbookId,
    required String templateId,
    int pageIndex = 0,
  }) {
    const uuid = Uuid();
    final template = templateById(templateId);
    final pageId = uuid.v4();

    final List<ElemenScrapbook> elements = [];

    switch (templateId) {
      case 'travel_diary':
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Travel Diary ✈️',
            x: 28,
            y: 26,
            width: 240,
            height: 44,
            fontFamily: 'Playfair',
            fontSize: 24,
            colorValue: AppColors.indigo.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'doodle_ticket',
            x: 245,
            y: 22,
            width: 72,
            height: 48,
            rotation: 0.12,
            colorValue: AppColors.teal.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'washi_teal',
            x: 110,
            y: 84,
            width: 110,
            height: 28,
            rotation: -0.05,
            colorValue: AppColors.teal.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Ketuk + Foto untuk menambahkan momen perjalananmu',
            x: 32,
            y: 350,
            width: 260,
            height: 54,
            fontFamily: 'Inter',
            fontSize: 13,
            colorValue: AppColors.secondaryText.toARGB32(),
          ),
        ]);
        break;
      case 'best_friends':
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Best Friends Forever',
            x: 28,
            y: 28,
            width: 250,
            height: 44,
            fontFamily: 'Playfair',
            fontSize: 23,
            colorValue: AppColors.coral.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'heart_double',
            x: 258,
            y: 26,
            width: 56,
            height: 56,
            rotation: 0.1,
            colorValue: AppColors.coral.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'flower_daisy',
            x: 24,
            y: 340,
            width: 58,
            height: 58,
            colorValue: AppColors.amber.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'star_sparkle',
            x: 250,
            y: 336,
            width: 56,
            height: 56,
            colorValue: AppColors.lavender.toARGB32(),
          ),
        ]);
        break;
      case 'minimalist_journal':
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'DAILY JOURNAL',
            x: 32,
            y: 34,
            width: 220,
            height: 36,
            fontFamily: 'Poppins',
            fontSize: 18,
            colorValue: AppColors.primaryText.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Catatan singkat hari ini...',
            x: 32,
            y: 340,
            width: 240,
            height: 44,
            fontFamily: 'Inter',
            fontSize: 14,
            colorValue: AppColors.secondaryText.toARGB32(),
          ),
        ]);
        break;
      case 'campus_memories':
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Campus Memories 🎓',
            x: 28,
            y: 28,
            width: 250,
            height: 42,
            fontFamily: 'Poppins',
            fontSize: 21,
            colorValue: AppColors.indigo.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'washi_indigo',
            x: 105,
            y: 86,
            width: 115,
            height: 28,
            colorValue: AppColors.indigo.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'star_sparkle',
            x: 260,
            y: 340,
            width: 54,
            height: 54,
            colorValue: AppColors.amber.toARGB32(),
          ),
        ]);
        break;
      case 'vintage_scrapbook':
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Nostalgia',
            x: 32,
            y: 28,
            width: 220,
            height: 44,
            fontFamily: 'Playfair',
            fontSize: 26,
            colorValue: 0xFF5D4632,
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'doodle_stamp',
            x: 250,
            y: 24,
            width: 64,
            height: 64,
            rotation: 0.14,
            colorValue: 0xFF8C5E3C,
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'ornament_ribbon',
            x: 28,
            y: 345,
            width: 72,
            height: 48,
            colorValue: 0xFFB66A50,
          ),
        ]);
        break;
      case 'polaroid_memories':
      default:
        elements.addAll([
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.text,
            content: 'Polaroid Memories',
            x: 28,
            y: 26,
            width: 240,
            height: 44,
            fontFamily: 'Playfair',
            fontSize: 24,
            colorValue: AppColors.primaryText.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'washi_lavender',
            x: 108,
            y: 82,
            width: 112,
            height: 28,
            rotation: -0.06,
            colorValue: AppColors.lavender.toARGB32(),
          ),
          ElemenScrapbook(
            id: uuid.v4(),
            pageId: pageId,
            type: ElemenType.sticker,
            content: 'doodle_camera',
            x: 256,
            y: 342,
            width: 56,
            height: 56,
            rotation: -0.1,
            colorValue: AppColors.teal.toARGB32(),
          ),
        ]);
        break;
    }

    return HalamanScrapbook(
      id: pageId,
      scrapbookId: scrapbookId,
      pageIndex: pageIndex,
      backgroundColorValue: template.defaultBgColorValue,
      backgroundPattern: template.defaultPattern,
      elements: elements,
    );
  }
}
