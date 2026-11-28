import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

/// Menyimpan pengaturan ringan dan profil pengguna menggunakan SharedPreferences.
class PreferencesService {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  static const String _keyName = 'profile_name';
  static const String _keyAvatar = 'profile_avatar';
  static const String _keyBio = 'profile_bio';
  static const String _keyDarkMode = 'theme_dark_mode';
  static const String _keyAccentColor = 'theme_accent_color';

  Future<ProfilPengguna> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return ProfilPengguna(
      nama: prefs.getString(_keyName) ?? 'Sahabat MemoryBox',
      fotoProfilPath: prefs.getString(_keyAvatar),
      bio: prefs.getString(_keyBio) ??
          'Menyimpan setiap momen kecil yang berarti ✨',
      isDarkMode: prefs.getBool(_keyDarkMode) ?? false,
      accentColorValue: prefs.getInt(_keyAccentColor) ?? 0xFF159E9A,
    );
  }

  Future<void> saveProfile(ProfilPengguna profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, profile.nama);
    await prefs.setString(_keyBio, profile.bio);
    await prefs.setBool(_keyDarkMode, profile.isDarkMode);
    await prefs.setInt(_keyAccentColor, profile.accentColorValue);
    if (profile.fotoProfilPath != null && profile.fotoProfilPath!.isNotEmpty) {
      await prefs.setString(_keyAvatar, profile.fotoProfilPath!);
    } else {
      await prefs.remove(_keyAvatar);
    }
  }
}
