import 'dart:convert';

enum ElemenType {
  photo,
  text,
  sticker,
  polaroid,
}

/// Model satu elemen interaktif di atas kanvas halaman scrapbook.
class ElemenScrapbook {
  final String id;
  final String pageId;
  final ElemenType type;
  final String content; // Path foto, teks, atau ID stiker
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation; // Dalam radian
  final double scale;
  final int zIndex;
  final int colorValue;
  final String fontFamily;
  final double fontSize;
  final Map<String, dynamic> extra;

  const ElemenScrapbook({
    required this.id,
    required this.pageId,
    required this.type,
    required this.content,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.zIndex = 0,
    this.colorValue = 0xFF25283A,
    this.fontFamily = 'Poppins',
    this.fontSize = 18.0,
    this.extra = const {},
  });

  ElemenScrapbook copyWith({
    String? id,
    String? pageId,
    ElemenType? type,
    String? content,
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? scale,
    int? zIndex,
    int? colorValue,
    String? fontFamily,
    double? fontSize,
    Map<String, dynamic>? extra,
  }) {
    return ElemenScrapbook(
      id: id ?? this.id,
      pageId: pageId ?? this.pageId,
      type: type ?? this.type,
      content: content ?? this.content,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      zIndex: zIndex ?? this.zIndex,
      colorValue: colorValue ?? this.colorValue,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      extra: extra ?? this.extra,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'page_id': pageId,
      'type': type.name,
      'content': content,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation,
      'scale': scale,
      'z_index': zIndex,
      'color_value': colorValue,
      'font_family': fontFamily,
      'font_size': fontSize,
      'extra_json': jsonEncode(extra),
    };
  }

  factory ElemenScrapbook.fromMap(Map<String, dynamic> map) {
    final rawExtra = map['extra_json'] as String? ?? '{}';
    final decodedExtra = jsonDecode(rawExtra);
    return ElemenScrapbook(
      id: map['id'] as String,
      pageId: map['page_id'] as String,
      type: ElemenType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ElemenType.text,
      ),
      content: map['content'] as String? ?? '',
      x: (map['x'] as num).toDouble(),
      y: (map['y'] as num).toDouble(),
      width: (map['width'] as num).toDouble(),
      height: (map['height'] as num).toDouble(),
      rotation: (map['rotation'] as num?)?.toDouble() ?? 0.0,
      scale: (map['scale'] as num?)?.toDouble() ?? 1.0,
      zIndex: (map['z_index'] as num?)?.toInt() ?? 0,
      colorValue: (map['color_value'] as num?)?.toInt() ?? 0xFF25283A,
      fontFamily: map['font_family'] as String? ?? 'Poppins',
      fontSize: (map['font_size'] as num?)?.toDouble() ?? 18.0,
      extra: decodedExtra is Map<String, dynamic>
          ? decodedExtra
          : <String, dynamic>{},
    );
  }
}

/// Model satu halaman dalam buku scrapbook digital.
class HalamanScrapbook {
  final String id;
  final String scrapbookId;
  final int pageIndex;
  final int backgroundColorValue;
  final String backgroundPattern; // solid, grid, dots, lined, gingham
  final List<ElemenScrapbook> elements;

  const HalamanScrapbook({
    required this.id,
    required this.scrapbookId,
    required this.pageIndex,
    this.backgroundColorValue = 0xFFFFFFFF,
    this.backgroundPattern = 'dots',
    this.elements = const [],
  });

  HalamanScrapbook copyWith({
    String? id,
    String? scrapbookId,
    int? pageIndex,
    int? backgroundColorValue,
    String? backgroundPattern,
    List<ElemenScrapbook>? elements,
  }) {
    return HalamanScrapbook(
      id: id ?? this.id,
      scrapbookId: scrapbookId ?? this.scrapbookId,
      pageIndex: pageIndex ?? this.pageIndex,
      backgroundColorValue: backgroundColorValue ?? this.backgroundColorValue,
      backgroundPattern: backgroundPattern ?? this.backgroundPattern,
      elements: elements ?? this.elements,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scrapbook_id': scrapbookId,
      'page_index': pageIndex,
      'bg_color': backgroundColorValue,
      'bg_pattern': backgroundPattern,
    };
  }

  factory HalamanScrapbook.fromMap(
    Map<String, dynamic> map, {
    List<ElemenScrapbook> elements = const [],
  }) {
    return HalamanScrapbook(
      id: map['id'] as String,
      scrapbookId: map['scrapbook_id'] as String,
      pageIndex: (map['page_index'] as num).toInt(),
      backgroundColorValue: (map['bg_color'] as num?)?.toInt() ?? 0xFFFFFFFF,
      backgroundPattern: map['bg_pattern'] as String? ?? 'dots',
      elements: elements,
    );
  }
}

/// Model buku scrapbook yang dapat memiliki banyak halaman.
class Scrapbook {
  final String id;
  final String judul;
  final String templateId;
  final int coverColorValue;
  final List<HalamanScrapbook> pages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Scrapbook({
    required this.id,
    required this.judul,
    required this.templateId,
    this.coverColorValue = 0xFFEAE5F8,
    this.pages = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Scrapbook copyWith({
    String? id,
    String? judul,
    String? templateId,
    int? coverColorValue,
    List<HalamanScrapbook>? pages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Scrapbook(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      templateId: templateId ?? this.templateId,
      coverColorValue: coverColorValue ?? this.coverColorValue,
      pages: pages ?? this.pages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalPhotos {
    int count = 0;
    for (final page in pages) {
      for (final el in page.elements) {
        if ((el.type == ElemenType.photo || el.type == ElemenType.polaroid) &&
            el.content.isNotEmpty) {
          count++;
        }
      }
    }
    return count;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'template_id': templateId,
      'cover_color': coverColorValue,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Scrapbook.fromMap(
    Map<String, dynamic> map, {
    List<HalamanScrapbook> pages = const [],
  }) {
    return Scrapbook(
      id: map['id'] as String,
      judul: map['judul'] as String,
      templateId: map['template_id'] as String? ?? 'polaroid_memories',
      coverColorValue: (map['cover_color'] as num?)?.toInt() ?? 0xFFEAE5F8,
      pages: pages,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
