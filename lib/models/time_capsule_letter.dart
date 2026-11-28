/// Model surat Time Capsule untuk diri sendiri di masa depan.
class SuratMasaDepan {
  final String id;
  final String judul;
  final String isi;
  final DateTime tanggalBuat;
  final DateTime tanggalBuka;
  final bool sudahDibuka;
  final int amplopColorValue;

  const SuratMasaDepan({
    required this.id,
    required this.judul,
    required this.isi,
    required this.tanggalBuat,
    required this.tanggalBuka,
    this.sudahDibuka = false,
    this.amplopColorValue = 0xFFEAE5F8,
  });

  bool get isUnlocked {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final openDay = DateTime(tanggalBuka.year, tanggalBuka.month, tanggalBuka.day);
    return !today.isBefore(openDay);
  }

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final openDay = DateTime(tanggalBuka.year, tanggalBuka.month, tanggalBuka.day);
    final diff = openDay.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  SuratMasaDepan copyWith({
    String? id,
    String? judul,
    String? isi,
    DateTime? tanggalBuat,
    DateTime? tanggalBuka,
    bool? sudahDibuka,
    int? amplopColorValue,
  }) {
    return SuratMasaDepan(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      tanggalBuat: tanggalBuat ?? this.tanggalBuat,
      tanggalBuka: tanggalBuka ?? this.tanggalBuka,
      sudahDibuka: sudahDibuka ?? this.sudahDibuka,
      amplopColorValue: amplopColorValue ?? this.amplopColorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'isi': isi,
      'tanggal_buat': tanggalBuat.toIso8601String(),
      'tanggal_buka': tanggalBuka.toIso8601String(),
      'sudah_dibuka': sudahDibuka ? 1 : 0,
      'amplop_color': amplopColorValue,
    };
  }

  factory SuratMasaDepan.fromMap(Map<String, dynamic> map) {
    return SuratMasaDepan(
      id: map['id'] as String,
      judul: map['judul'] as String,
      isi: map['isi'] as String,
      tanggalBuat: DateTime.parse(map['tanggal_buat'] as String),
      tanggalBuka: DateTime.parse(map['tanggal_buka'] as String),
      sudahDibuka: (map['sudah_dibuka'] as num?)?.toInt() == 1,
      amplopColorValue: (map['amplop_color'] as num?)?.toInt() ?? 0xFFEAE5F8,
    );
  }
}
