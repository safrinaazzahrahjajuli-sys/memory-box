# MEMORYBOX — Every Moment Deserves a Place

Aplikasi Android **digital scrapbook dan jurnal kenangan pribadi** untuk Gen Z, dibangun dengan Flutter & Dart.

---

## Fitur Utama

| Fitur | Deskripsi |
|---|---|
| **Beranda** | Dashboard dengan sapaan, statistik, kenangan terbaru, scrapbook terbaru, akses cepat |
| **Kenangan** | Galeri grid, tambah/edit/hapus foto & cerita, pencarian, filter kategori + bulan/tahun |
| **Scrapbook Studio** | Editor multi-halaman interaktif: drag/scale/rotate elemen, 6 template, stiker vektor, latar berpola, ekspor PNG |
| **Digital Polaroid** | Ubah foto menjadi kartu polaroid estetik, simpan ke galeri / bagikan |
| **Time Capsule** | Tulis surat untuk diri sendiri, kunci hingga tanggal pembukaan |
| **Linimasa** | Kenangan terkelompok per bulan & tahun, tampilan jurnal vertikal |
| **Profil** | Nama, foto profil, bio, statistik, tema gelap/terang, warna aksen |

---

## Teknologi

- **Flutter 3.50+** / **Dart 3.14+**
- **SQLite** (sqflite) — database lokal permanen
- **SharedPreferences** — pengaturan ringan & profil
- **image_picker** — memilih foto dari galeri
- **gal** — simpan PNG ke galeri Android
- **share_plus** — bagikan gambar/file
- **google_fonts** — Poppins, Inter, Playfair Display
- **path_provider** — direktori internal aplikasi

---

## Struktur Proyek

```
lib/
├── main.dart
├── database/
│   └── database_helper.dart        # SQLite CRUD (kenangan, scrapbook, time capsule)
├── models/
│   ├── memory.dart                 # Kenangan + MemoryCategories
│   ├── scrapbook.dart              # Scrapbook + HalamanScrapbook + ElemenScrapbook
│   ├── time_capsule_letter.dart    # SuratMasaDepan
│   └── user_profile.dart          # ProfilPengguna
├── screens/
│   ├── main_shell.dart             # Navigasi 5 tab bawah
│   ├── home_screen.dart            # Beranda (dashboard)
│   ├── memories_screen.dart        # Daftar & cari kenangan
│   ├── memory_form_screen.dart     # Tambah / edit kenangan
│   ├── memory_detail_screen.dart   # Detail kenangan + galeri
│   ├── create_hub_screen.dart      # Studio kreasi (hub)
│   ├── scrapbook_studio_screen.dart # Editor scrapbook interaktif
│   ├── timeline_screen.dart        # Linimasa vertikal
│   ├── digital_polaroid_screen.dart # Pembuat polaroid digital
│   ├── time_capsule_screen.dart    # Time Capsule
│   └── profile_screen.dart        # Profil & pengaturan
├── services/
│   ├── memory_box_state.dart       # State management (ChangeNotifier + InheritedNotifier)
│   ├── image_storage_service.dart  # Simpan foto permanen + ekspor PNG
│   └── preferences_service.dart   # SharedPreferences
├── theme/
│   ├── app_colors.dart             # Palet warna resmi
│   └── app_theme.dart             # Material 3 light + dark theme
├── utils/
│   ├── date_formatter.dart        # Format tanggal Indonesia
│   └── sticker_catalog.dart       # 6 template + 20 stiker + warna latar
└── widgets/
    ├── category_chip.dart
    ├── confirm_dialog.dart
    ├── empty_state_view.dart
    ├── memory_card.dart
    ├── polaroid_frame.dart
    ├── snackbar_helper.dart
    └── sticker_renderer.dart      # Render stiker vektor (CustomPainter)
```

---

## Panduan Build APK

### Prasyarat

1. **Android SDK** — Install [Android Studio](https://developer.android.com/studio) atau Command Line Tools
2. Set variabel lingkungan `ANDROID_HOME` ke path SDK
3. Flutter SDK sudah ada di `c:\Memory Box\flutter` (v3.50.1)
4. Jalankan `flutter doctor` pastikan Android toolchain ✓

### Langkah Build

```powershell
cd "c:\Memory Box\memorybox_app"

# Build APK debug (cepat, untuk testing)
& "c:\Memory Box\flutter\bin\flutter.bat" build apk --debug

# Build APK release
& "c:\Memory Box\flutter\bin\flutter.bat" build apk --release

# APK tersedia di:
# build\app\outputs\flutter-apk\app-release.apk
```

### Setup Android SDK

```powershell
# Setelah install Android Studio:
& "c:\Memory Box\flutter\bin\flutter.bat" config --android-sdk "C:\Users\<nama>\AppData\Local\Android\Sdk"
& "c:\Memory Box\flutter\bin\flutter.bat" doctor --android-licenses
& "c:\Memory Box\flutter\bin\flutter.bat" doctor -v
```

---

## Palet Warna

| Nama | Hex | Kegunaan |
|---|---|---|
| Teal | `#159E9A` | Tombol utama, aksen positif |
| Indigo | `#4546A6` | Navigasi, judul, penekanan |
| Lavender | `#BBA8E9` | Dekorasi, stiker washi |
| Soft Lavender | `#EAE5F8` | Latar chip, background sekunder |
| Background | `#F7F8FC` | Latar halaman utama |

---

## Catatan Teknis

- Seluruh data tersimpan **lokal di perangkat** — tidak perlu internet atau akun.
- Foto di-copy ke `ApplicationDocumentsDirectory/memorybox_images/` agar tidak hilang saat app restart.
- Ekspor PNG tersimpan di folder `memorybox_exports/` dan opsional ke Galeri Android.
- SQLite dengan CASCADE delete — hapus scrapbook otomatis hapus halaman dan elemen.
- State management: `ChangeNotifier` + `InheritedNotifier` tanpa package tambahan.
