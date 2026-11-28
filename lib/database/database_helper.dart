import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/memory.dart';
import '../models/scrapbook.dart';
import '../models/time_capsule_letter.dart';

/// Pengelola database SQLite lokal untuk MemoryBox.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'memorybox.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE memories (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            cerita TEXT NOT NULL,
            kategori TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            foto_paths TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE scrapbooks (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            template_id TEXT NOT NULL,
            cover_color INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE scrapbook_pages (
            id TEXT PRIMARY KEY,
            scrapbook_id TEXT NOT NULL,
            page_index INTEGER NOT NULL,
            bg_color INTEGER NOT NULL,
            bg_pattern TEXT NOT NULL,
            FOREIGN KEY (scrapbook_id) REFERENCES scrapbooks (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE scrapbook_elements (
            id TEXT PRIMARY KEY,
            page_id TEXT NOT NULL,
            type TEXT NOT NULL,
            content TEXT NOT NULL,
            x REAL NOT NULL,
            y REAL NOT NULL,
            width REAL NOT NULL,
            height REAL NOT NULL,
            rotation REAL NOT NULL,
            scale REAL NOT NULL,
            z_index INTEGER NOT NULL,
            color_value INTEGER NOT NULL,
            font_family TEXT NOT NULL,
            font_size REAL NOT NULL,
            extra_json TEXT NOT NULL,
            FOREIGN KEY (page_id) REFERENCES scrapbook_pages (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE time_capsules (
            id TEXT PRIMARY KEY,
            judul TEXT NOT NULL,
            isi TEXT NOT NULL,
            tanggal_buat TEXT NOT NULL,
            tanggal_buka TEXT NOT NULL,
            sudah_dibuka INTEGER NOT NULL,
            amplop_color INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // ==================== KENANGAN ====================

  Future<List<Kenangan>> getAllMemories() async {
    final db = await database;
    final rows = await db.query('memories', orderBy: 'tanggal DESC, created_at DESC');
    return rows.map(Kenangan.fromMap).toList();
  }

  Future<void> upsertMemory(Kenangan memory) async {
    final db = await database;
    await db.insert(
      'memories',
      memory.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMemory(String id) async {
    final db = await database;
    await db.delete('memories', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== SCRAPBOOK ====================

  Future<List<Scrapbook>> getAllScrapbooks() async {
    final db = await database;
    final sbRows = await db.query('scrapbooks', orderBy: 'updated_at DESC');
    final List<Scrapbook> result = [];

    for (final sbMap in sbRows) {
      final sbId = sbMap['id'] as String;
      final pageRows = await db.query(
        'scrapbook_pages',
        where: 'scrapbook_id = ?',
        whereArgs: [sbId],
        orderBy: 'page_index ASC',
      );

      final List<HalamanScrapbook> pages = [];
      for (final pageMap in pageRows) {
        final pageId = pageMap['id'] as String;
        final elemRows = await db.query(
          'scrapbook_elements',
          where: 'page_id = ?',
          whereArgs: [pageId],
          orderBy: 'z_index ASC',
        );
        final elements = elemRows.map(ElemenScrapbook.fromMap).toList();
        pages.add(HalamanScrapbook.fromMap(pageMap, elements: elements));
      }

      result.add(Scrapbook.fromMap(sbMap, pages: pages));
    }

    return result;
  }

  Future<void> saveScrapbook(Scrapbook scrapbook) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'scrapbooks',
        scrapbook.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Hapus halaman lama agar sinkron penuh dengan halaman saat ini (CASCADE hapus elemen)
      await txn.delete(
        'scrapbook_pages',
        where: 'scrapbook_id = ?',
        whereArgs: [scrapbook.id],
      );

      for (int i = 0; i < scrapbook.pages.length; i++) {
        final page = scrapbook.pages[i].copyWith(
          scrapbookId: scrapbook.id,
          pageIndex: i,
        );
        await txn.insert(
          'scrapbook_pages',
          page.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (int j = 0; j < page.elements.length; j++) {
          final elem = page.elements[j].copyWith(
            pageId: page.id,
            zIndex: j,
          );
          await txn.insert(
            'scrapbook_elements',
            elem.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }

  Future<void> deleteScrapbook(String id) async {
    final db = await database;
    await db.delete('scrapbooks', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== TIME CAPSULE ====================

  Future<List<SuratMasaDepan>> getAllLetters() async {
    final db = await database;
    final rows = await db.query('time_capsules', orderBy: 'tanggal_buka ASC');
    return rows.map(SuratMasaDepan.fromMap).toList();
  }

  Future<void> upsertLetter(SuratMasaDepan letter) async {
    final db = await database;
    await db.insert(
      'time_capsules',
      letter.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLetter(String id) async {
    final db = await database;
    await db.delete('time_capsules', where: 'id = ?', whereArgs: [id]);
  }
}
