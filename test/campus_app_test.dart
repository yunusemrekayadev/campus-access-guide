import 'dart:io';

import 'package:campus_access_guide/features/campus/data/catalog_parser.dart';
import 'package:campus_access_guide/features/campus/presentation/campus_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fixtures.dart';

Future<void> select(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      150,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  final catalog = CatalogParser.parse(
    File('assets/campus.geojson').readAsStringSync(),
  );

  testWidgets(
    'map buttons select a building and open matching entrance details',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(testApp(MemoryCatalog(catalog.buildings)));
      await tester.pumpAndSettle();
      expect(
        find.text('Fictional campus • demonstration data'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Library'), findsOneWidget);
      await select(tester, find.text('LIB'));
      expect(
        tester.widget<CampusMap>(find.byType(CampusMap)).selected.code,
        'library',
      );
      await select(tester, find.text('Library'));
      expect(find.text('South entrance'), findsOneWidget);
      expect(
        find.text('Step-free entrance · Ramp · Lift inside'),
        findsOneWidget,
      );
      expect(find.text('Entrance with steps'), findsOneWidget);
      await select(tester, find.text('Show on map'));
      expect(
        tester.widget<CampusMap>(find.byType(CampusMap)).selected.code,
        'library',
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets('combines step-free filtering, bilingual search, and favorites', (
    tester,
  ) async {
    final repository = MemoryCatalog(catalog.buildings);
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    await select(tester, find.text('Building list'));
    expect(find.text('Auditorium'), findsOneWidget);
    await select(tester, find.text('Step-free only'));
    expect(find.text('Auditorium'), findsNothing);
    await tester.enterText(find.byType(TextField), 'kütüphane');
    await tester.pumpAndSettle();
    expect(find.text('Student Center'), findsNothing);
    await select(tester, find.text('Library'));
    await select(tester, find.text('Add favorite'));
    expect(find.text('Remove favorite'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await select(tester, find.text('Favorites'));
    expect(find.text('Library'), findsOneWidget);
    expect(
      repository.buildings.where((item) => item.favorite).single.code,
      'library',
    );
    await tester.enterText(find.byType(TextField), 'unavailable');
    await tester.pumpAndSettle();
    expect(find.text('No matching buildings'), findsOneWidget);
    await select(tester, find.text('Clear filters'));
    expect(find.text('No matching buildings'), findsNothing);
  });

  testWidgets(
    'retries loading and changes the interface language and appearance',
    (tester) async {
      final repository = MemoryCatalog(catalog.buildings)..failRead = true;
      await tester.pumpWidget(testApp(repository));
      await tester.pumpAndSettle();
      expect(
        find.text('The campus guide could not be loaded.'),
        findsOneWidget,
      );
      repository.failRead = false;
      await select(tester, find.text('Try again'));
      expect(find.byType(CampusMap), findsOneWidget);
      await select(tester, find.text('Settings'));
      await select(tester, find.text('Dark'));
      await select(tester, find.text('Türkçe'));
      final title = find.text('Ayarlar');
      expect(title, findsOneWidget);
      expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
      await select(tester, find.text('English'));
      await select(tester, find.text('Light'));
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.light,
      );
    },
  );

  testWidgets('failed favorite writes leave the existing state intact', (
    tester,
  ) async {
    final repository = MemoryCatalog(catalog.buildings)..failWrite = true;
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    await select(tester, find.text('Building list'));
    await select(tester, find.text('Library'));
    await select(tester, find.text('Add favorite'));
    expect(find.text('The favorite could not be saved.'), findsOneWidget);
    expect(repository.buildings.any((item) => item.favorite), isFalse);
  });
}
