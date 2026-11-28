import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memorybox/main.dart';
import 'package:memorybox/models/memory.dart';
import 'package:memorybox/models/scrapbook.dart';
import 'package:memorybox/models/time_capsule_letter.dart';
import 'package:memorybox/services/memory_box_state.dart';
import 'package:memorybox/utils/date_formatter.dart';
import 'package:memorybox/utils/sticker_catalog.dart';

void main() {
  group('DateFormatter', () {
    test('returns accurate Indonesian greeting by hour', () {
      expect(DateFormatter.greetingForHour(7), 'Selamat pagi');
      expect(DateFormatter.greetingForHour(12), 'Selamat siang');
      expect(DateFormatter.greetingForHour(16), 'Selamat sore');
      expect(DateFormatter.greetingForHour(21), 'Selamat malam');
    });

    test('formats dates in Indonesian', () {
      final date = DateTime(2026, 8, 17);
      expect(DateFormatter.formatFullDate(date), '17 Agustus 2026');
      expect(DateFormatter.formatShortDate(date), '17 Agu 2026');
      expect(DateFormatter.formatMonthYear(date), 'Agustus 2026');
    });
  });

  group('Data Models', () {
    test('Kenangan serializes and deserializes cleanly', () {
      final now = DateTime(2026, 11, 28, 10, 30);
      final memory = Kenangan(
        id: 'm1',
        judul: 'Wisuda Kampus',
        tanggal: DateTime(2026, 11, 20),
        cerita: 'Hari paling membanggakan.',
        kategori: 'Kampus',
        lokasi: 'Yogyakarta',
        fotoPaths: const ['/tmp/a.jpg', '/tmp/b.jpg'],
        createdAt: now,
        updatedAt: now,
      );

      final restored = Kenangan.fromMap(memory.toMap());
      expect(restored.id, 'm1');
      expect(restored.judul, 'Wisuda Kampus');
      expect(restored.fotoPaths.length, 2);
      expect(restored.kategori, 'Kampus');
    });

    test('SuratMasaDepan lock status follows device date', () {
      final locked = SuratMasaDepan(
        id: 'l1',
        judul: 'Masa Depan',
        isi: 'Tetap semangat!',
        tanggalBuat: DateTime.now(),
        tanggalBuka: DateTime.now().add(const Duration(days: 5)),
      );
      expect(locked.isUnlocked, isFalse);
      expect(locked.daysRemaining, greaterThanOrEqualTo(4));

      final unlocked = SuratMasaDepan(
        id: 'l2',
        judul: 'Sudah Terbuka',
        isi: 'Halo!',
        tanggalBuat: DateTime.now().subtract(const Duration(days: 10)),
        tanggalBuka: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(unlocked.isUnlocked, isTrue);
      expect(unlocked.daysRemaining, 0);
    });

    test('StickerCatalog provides 6 templates and starter pages', () {
      expect(StickerCatalog.templates.length, 6);
      for (final tpl in StickerCatalog.templates) {
        final page = StickerCatalog.buildStarterPage(
          scrapbookId: 'sb1',
          templateId: tpl.id,
        );
        expect(page.elements, isNotEmpty);
        expect(page.scrapbookId, 'sb1');
      }
    });

    test('ElemenScrapbook roundtrip preserves transform and extra', () {
      const elem = ElemenScrapbook(
        id: 'e1',
        pageId: 'p1',
        type: ElemenType.polaroid,
        content: '/tmp/photo.jpg',
        x: 40,
        y: 80,
        width: 170,
        height: 210,
        rotation: 0.25,
        scale: 1.2,
        extra: {'caption': 'Sunset'},
      );

      final restored = ElemenScrapbook.fromMap(elem.toMap());
      expect(restored.type, ElemenType.polaroid);
      expect(restored.rotation, 0.25);
      expect(restored.scale, 1.2);
      expect(restored.extra['caption'], 'Sunset');
    });
  });

  group('MemoryBoxApp Navigation', () {
    testWidgets('renders 5 bottom navigation tabs and switches cleanly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = MemoryBoxState();
      await tester.pumpWidget(MemoryBoxApp(state: state));
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is NavigationDestination && widget.label == 'Beranda',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is NavigationDestination && widget.label == 'Kenangan',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is NavigationDestination && widget.label == 'Buat',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is NavigationDestination && widget.label == 'Linimasa',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is NavigationDestination && widget.label == 'Profil',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.photo_library_outlined),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kotak Kenangan Masih Kosong'), findsOneWidget);

      await tester.tap(find.text('Buat'));
      await tester.pumpAndSettle();
      expect(find.text('Studio Kreasi'), findsOneWidget);
      expect(find.text('Scrapbook Studio'), findsOneWidget);

      await tester.tap(find.text('Linimasa'));
      await tester.pumpAndSettle();
      expect(find.text('Linimasa Masih Kosong'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Profil'),
        ),
        findsOneWidget,
      );
    });
  });
}
