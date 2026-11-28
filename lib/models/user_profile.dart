/// Model profil pengguna lokal MemoryBox.
class ProfilPengguna {
  final String nama;
  final String? fotoProfilPath;
  final String bio;
  final bool isDarkMode;
  final int accentColorValue;

  const ProfilPengguna({
    required this.nama,
    this.fotoProfilPath,
    this.bio = 'Menyimpan setiap momen kecil yang berarti ✨',
    this.isDarkMode = false,
    this.accentColorValue = 0xFF159E9A,
  });

  ProfilPengguna copyWith({
    String? nama,
    String? fotoProfilPath,
    bool clearFotoProfil = false,
    String? bio,
    bool? isDarkMode,
    int? accentColorValue,
  }) {
    return ProfilPengguna(
      nama: nama ?? this.nama,
      fotoProfilPath:
          clearFotoProfil ? null : (fotoProfilPath ?? this.fotoProfilPath),
      bio: bio ?? this.bio,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      accentColorValue: accentColorValue ?? this.accentColorValue,
    );
  }
}
