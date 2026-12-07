import 'dart:convert';
import 'dart:io';

import 'package:campus_access_guide/features/campus/data/catalog_parser.dart';
import 'package:campus_access_guide/features/campus/domain/campus.dart';
import 'package:campus_access_guide/features/campus/domain/campus_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('assets/campus.geojson').readAsStringSync();
  Matcher invalid() => throwsA(
    isA<CampusException>().having(
      (error) => error.issue,
      'issue',
      CampusIssue.invalidCatalog,
    ),
  );

  test('loads four fictional buildings and connects six entrances by code', () {
    final catalog = CatalogParser.parse(source);
    expect(catalog.revision, 1);
    expect(catalog.buildings.length, 4);
    expect(catalog.buildings.expand((item) => item.entrances).length, 6);
    final library = catalog.buildings.singleWhere(
      (item) => item.code == 'library',
    );
    expect(library.name('tr'), 'Kütüphane');
    expect(library.stepFreeCount, 1);
    expect(library.entrances.first.access, AccessKind.ramp);
    expect(library.entrances.first.lift, isTrue);
    expect(library.footprint.first.longitude, closeTo(-25.00279, 0.000001));
  });

  test('rejects malformed JSON, empty features, and duplicate IDs', () {
    expect(() => CatalogParser.parse('{'), invalid());
    expect(
      () => CatalogParser.parse(
        '{"type":"FeatureCollection","revision":1,"features":[]}',
      ),
      invalid(),
    );
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final features = decoded['features'] as List<dynamic>;
    features.add(features.first);
    expect(() => CatalogParser.parse(jsonEncode(decoded)), invalid());
  });

  test('rejects an unknown parent and an unsupported access type', () {
    expect(
      () => CatalogParser.parse(
        source.replaceFirst('"building": "library"', '"building": "absent"'),
      ),
      invalid(),
    );
    expect(
      () => CatalogParser.parse(
        source.replaceFirst('"access": "ramp"', '"access": "unknown"'),
      ),
      invalid(),
    );
  });

  test('rejects out-of-range coordinates and open or degenerate rings', () {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final features = decoded['features'] as List<dynamic>;
    final building = features.first as Map<String, dynamic>;
    final geometry = building['geometry'] as Map<String, dynamic>;
    geometry['coordinates'] = [
      [
        [181, 0],
        [0, 1],
        [1, 0],
        [181, 0],
      ],
    ];
    expect(() => CatalogParser.parse(jsonEncode(decoded)), invalid());
    geometry['coordinates'] = [
      [
        [0, 0],
        [0, 1],
        [1, 0],
        [1, 1],
      ],
    ];
    expect(() => CatalogParser.parse(jsonEncode(decoded)), invalid());
    geometry['coordinates'] = [
      [
        [0, 0],
        [1, 0],
        [2, 0],
        [0, 0],
      ],
    ];
    expect(() => CatalogParser.parse(jsonEncode(decoded)), invalid());
  });

  test('accepts entrance features preceding their building', () {
    final decoded = jsonDecode(source) as Map<String, dynamic>;
    final features = decoded['features'] as List<dynamic>;
    decoded['features'] = features.reversed.toList();
    final catalog = CatalogParser.parse(jsonEncode(decoded));
    expect(
      catalog.buildings
          .singleWhere((item) => item.code == 'library')
          .entrances
          .length,
      2,
    );
  });
}
