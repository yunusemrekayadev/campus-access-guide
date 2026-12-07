import 'dart:io';

import 'package:campus_access_guide/features/campus/data/catalog_parser.dart';
import 'package:campus_access_guide/features/campus/data/objectbox_campus_repository.dart';
import 'package:campus_access_guide/features/campus/domain/campus.dart';
import 'package:campus_access_guide/features/campus/domain/campus_repository.dart';
import 'package:campus_access_guide/main.dart' as app;
import 'package:campus_access_guide/objectbox.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/fixtures.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final timeout = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      timeout.elapsed < const Duration(seconds: 12)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      150,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await waitFor(tester, target.hitTestable());
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

Future<List<CampusBuilding>> snapshot(CampusRepository repository) async =>
    (await repository.load() as CampusSuccess<List<CampusBuilding>>).value;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens the installed app with the offline catalog', (
    tester,
  ) async {
    app.main();
    await waitFor(tester, find.text('Alder Campus'));
    expect(find.text('Fictional campus • demonstration data'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'reopens ObjectBox with related entrances and preserves favorites on catalog refresh',
    (tester) async {
      final temp = await Directory.systemTemp.createTemp('campus-flow-');
      var store = await openStore(directory: temp.path);
      addTearDown(() async {
        store.close();
        await temp.delete(recursive: true);
      });
      final catalog = CatalogParser.parse(
        await rootBundle.loadString('assets/campus.geojson'),
      );
      var repository = ObjectBoxCampusRepository(store)..importCatalog(catalog);
      await tester.pumpWidget(testApp(repository));
      await waitFor(tester, find.text('Alder Campus'));
      await tap(tester, 'Building list');
      await tap(tester, 'Library');
      await tap(tester, 'Add favorite');
      await waitFor(tester, find.text('Remove favorite'));
      expect(
        find.text('Step-free entrance · Ramp · Lift inside'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();

      store.close();
      store = await openStore(directory: temp.path);
      repository = ObjectBoxCampusRepository(store)..importCatalog(catalog);
      final afterReopen = await snapshot(repository);
      final saved = afterReopen.singleWhere((building) => building.favorite);
      expect(saved.code, 'library');
      expect(
        saved.entrances.map((entry) => entry.code),
        unorderedEquals(['south-door', 'north-steps']),
      );
      expect(afterReopen.length, 4);
      final revised = CampusCatalog(2, [
        for (final item in catalog.buildings)
          if (item.code == 'library')
            CampusBuilding(
              code: item.code,
              nameEn: 'Learning Commons',
              nameTr: item.nameTr,
              abbreviation: item.abbreviation,
              footprint: item.footprint,
              entrances: item.entrances.take(1).toList(),
            )
          else if (item.code != 'auditorium')
            item,
      ]);
      repository.importCatalog(revised);
      repository.importCatalog(catalog);
      final current = await snapshot(repository);
      expect(current.length, 3);
      final preserved = current.singleWhere((building) => building.favorite);
      expect(preserved.nameEn, 'Learning Commons');
      expect(preserved.entrances.single.code, 'south-door');
      expect(
        (await repository.setFavorite(
          'auditorium',
          true,
        ) as CampusFailure<List<CampusBuilding>>).issue,
        CampusIssue.missingBuilding,
      );
      expect(
        await repository.setFavorite('library', false),
        isA<CampusSuccess<List<CampusBuilding>>>(),
      );
      expect(
        (await snapshot(repository)).any((building) => building.favorite),
        isFalse,
      );
    },
  );
}
