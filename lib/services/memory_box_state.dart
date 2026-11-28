import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/memory.dart';
import '../models/scrapbook.dart';
import '../models/time_capsule_letter.dart';
import '../models/user_profile.dart';
import 'preferences_service.dart';

/// State utama aplikasi MemoryBox yang reaktif untuk seluruh halaman.
class MemoryBoxState extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final PreferencesService _prefs = PreferencesService.instance;

  bool _isLoading = true;
  ProfilPengguna _profile = const ProfilPengguna(nama: 'Sahabat MemoryBox');
  List<Kenangan> _memories = [];
  List<Scrapbook> _scrapbooks = [];
  List<SuratMasaDepan> _letters = [];

  bool get isLoading => _isLoading;
  ProfilPengguna get profile => _profile;
  List<Kenangan> get memories => List.unmodifiable(_memories);
  List<Scrapbook> get scrapbooks => List.unmodifiable(_scrapbooks);
  List<SuratMasaDepan> get letters => List.unmodifiable(_letters);

  int get totalPhotos {
    final Set<String> uniquePaths = {};
    for (final m in _memories) {
      uniquePaths.addAll(m.fotoPaths);
    }
    for (final sb in _scrapbooks) {
      for (final page in sb.pages) {
        for (final el in page.elements) {
          if ((el.type == ElemenType.photo || el.type == ElemenType.polaroid) &&
              el.content.isNotEmpty) {
            uniquePaths.add(el.content);
          }
        }
      }
    }
    return uniquePaths.length;
  }

  /// Kenangan yang terjadi pada tanggal & bulan yang sama dengan hari ini (On This Day).
  List<Kenangan> get memoriesOnThisDay {
    final now = DateTime.now();
    return _memories
        .where((m) => m.tanggal.month == now.month && m.tanggal.day == now.day)
        .toList();
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _profile = await _prefs.loadProfile();
      _memories = await _db.getAllMemories();
      _scrapbooks = await _db.getAllScrapbooks();
      _letters = await _db.getAllLetters();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(ProfilPengguna updated) async {
    _profile = updated;
    notifyListeners();
    await _prefs.saveProfile(updated);
  }

  Future<void> saveMemory(Kenangan memory) async {
    await _db.upsertMemory(memory);
    _memories = await _db.getAllMemories();
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    await _db.deleteMemory(id);
    _memories.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  Future<void> saveScrapbook(Scrapbook scrapbook) async {
    await _db.saveScrapbook(scrapbook);
    _scrapbooks = await _db.getAllScrapbooks();
    notifyListeners();
  }

  Future<void> deleteScrapbook(String id) async {
    await _db.deleteScrapbook(id);
    _scrapbooks.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<void> saveLetter(SuratMasaDepan letter) async {
    await _db.upsertLetter(letter);
    _letters = await _db.getAllLetters();
    notifyListeners();
  }

  Future<void> markLetterOpened(SuratMasaDepan letter) async {
    final updated = letter.copyWith(sudahDibuka: true);
    await saveLetter(updated);
  }

  Future<void> deleteLetter(String id) async {
    await _db.deleteLetter(id);
    _letters.removeWhere((l) => l.id == id);
    notifyListeners();
  }
}

/// InheritedNotifier agar halaman dapat mengakses MemoryBoxState tanpa package tambahan.
class MemoryBoxScope extends InheritedNotifier<MemoryBoxState> {
  const MemoryBoxScope({
    super.key,
    required MemoryBoxState state,
    required super.child,
  }) : super(notifier: state);

  static MemoryBoxState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MemoryBoxScope>();
    assert(scope != null, 'MemoryBoxScope tidak ditemukan dalam widget tree.');
    return scope!.notifier!;
  }
}
