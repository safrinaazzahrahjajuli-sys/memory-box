import 'dart:convert';

/// Daftar kategori kenangan resmi MemoryBox.
class MemoryCategories {
  MemoryCategories._();

  static const List<String> all = [
    'Teman',
    'Keluarga',
    'Perjalanan',
    'Kampus',
    'Ulang Tahun',
    'Momen Spesial',
    'Lainnya',
  ];
}

/// Model data kenangan pribadi pengguna.
class Kenangan {
  final String id;
  final String judul;
  final DateTime tanggal;
  final String cerita;
  final String kategori;
  final String lokasi;
  final List<String> fotoPaths;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Kenangan({
    required this.id,
    required this.judul,
    required this.tanggal,
    required this.cerita,
    required this.kategori,
    this.lokasi = '',
    required this.fotoPaths,
    required this.createdAt,
    required this.updatedAt,
  });

  Kenangan copyWith({
    String? id,
    String? judul,
    DateTime? tanggal,
    String? cerita,
    String? kategori,
    String? lokasi,
    List<String>? fotoPaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Kenangan(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      tanggal: tanggal ?? this.tanggal,
      cerita: cerita ?? this.cerita,
      kategori: kategori ?? this.kategori,
      lokasi: lokasi ?? this.lokasi,
      fotoPaths: fotoPaths ?? this.fotoPaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'tanggal': tanggal.toIso8601String(),
      'cerita': cerita,
      'kategori': kategori,
      'lokasi': lokasi,
      'foto_paths': jsonEncode(fotoPaths),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Kenangan.fromMap(Map<String, dynamic> map) {
    final rawPaths = map['foto_paths'] as String? ?? '[]';
    final decoded = jsonDecode(rawPaths);
    final paths = decoded is List ? decoded.map((e) => e.toString()).toList() : <String>[];

    return Kenangan(
      id: map['id'] as String,
      judul: map['judul'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
      cerita: map['cerita'] as String? ?? '',
      kategori: map['kategori'] as String? ?? 'Lainnya',
      lokasi: map['lokasi'] as String? ?? '',
      fotoPaths: paths,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
