import 'dart:io';
import 'dart:typed_data';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

/// Mengelola penyimpanan file foto permanen di direktori internal aplikasi serta ekspor PNG ke galeri.
class ImageStorageService {
  ImageStorageService._();
  static final ImageStorageService instance = ImageStorageService._();

  final Uuid _uuid = const Uuid();

  Future<Directory> _getImagesDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'memorybox_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  Future<Directory> _getExportsDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final exportsDir = Directory(p.join(appDir.path, 'memorybox_exports'));
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }
    return exportsDir;
  }

  /// Menyalin foto yang dipilih dari galeri ke folder permanen aplikasi agar tidak hilang saat aplikasi ditutup.
  Future<String> persistImageFile(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      return sourcePath;
    }
    final imagesDir = await _getImagesDir();
    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName = 'img_${_uuid.v4()}$ext';
    final targetPath = p.join(imagesDir.path, fileName);
    final copied = await source.copy(targetPath);
    return copied.path;
  }

  Future<List<String>> persistMultipleImages(List<String> sourcePaths) async {
    final List<String> saved = [];
    for (final path in sourcePaths) {
      saved.add(await persistImageFile(path));
    }
    return saved;
  }

  /// Menyimpan gambar PNG hasil render kanvas ke penyimpanan internal dan galeri perangkat.
  Future<ExportResult> savePngToDevice({
    required Uint8List pngBytes,
    required String prefix,
    bool saveToGallery = true,
  }) async {
    final exportsDir = await _getExportsDir();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = p.join(exportsDir.path, '${prefix}_$timestamp.png');
    final file = File(filePath);
    await file.writeAsBytes(pngBytes, flush: true);

    bool gallerySaved = false;
    String? galleryError;
    if (saveToGallery) {
      try {
        final hasAccess = await Gal.hasAccess(toAlbum: true);
        if (!hasAccess) {
          await Gal.requestAccess(toAlbum: true);
        }
        await Gal.putImage(filePath, album: 'MemoryBox');
        gallerySaved = true;
      } catch (e) {
        galleryError = e.toString();
      }
    }

    return ExportResult(
      internalPath: filePath,
      savedToGallery: gallerySaved,
      galleryError: galleryError,
    );
  }

  Future<void> shareImageFile(String filePath, {String? text}) async {
    await Share.shareXFiles([XFile(filePath)], text: text);
  }
}

class ExportResult {
  final String internalPath;
  final bool savedToGallery;
  final String? galleryError;

  const ExportResult({
    required this.internalPath,
    required this.savedToGallery,
    this.galleryError,
  });
}
