import 'dart:convert';

import '../domain/campus.dart';
import '../domain/campus_repository.dart';

class CatalogParser {
  static final _slug = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static final _abbreviation = RegExp(r'^[A-Z][A-Z0-9]{0,3}$');

  static CampusCatalog parse(String source) {
    try {
      final Object? decoded = jsonDecode(source);
      if (decoded
          case {
            'type': 'FeatureCollection',
            'revision': final int revision,
            'features': final List<dynamic> features,
          }
          when revision > 0 && features.isNotEmpty && features.length <= 300) {
        final buildings = <String, CampusBuilding>{};
        final entrances = <String, List<CampusEntrance>>{};
        final featureIds = <String>{};
        for (final feature in features) {
          if (feature
              case {
                'type': 'Feature',
                'id': final String id,
                'geometry': final Map<String, dynamic> geometry,
                'properties': final Map<String, dynamic> properties,
              }
              when _validCode(id) && featureIds.add(id)) {
            if (properties
                case {
                  'kind': final String kind,
                  'en': final String en,
                  'tr': final String tr,
                }
                when _validLabel(en) && _validLabel(tr)) {
              switch ((kind, geometry['type'])) {
                case ('building', 'Polygon'):
                  final abbr = properties['abbreviation'];
                  if (abbr is! String || !_abbreviation.hasMatch(abbr)) {
                    _invalid();
                  }
                  buildings[id] = CampusBuilding(
                    code: id,
                    nameEn: en,
                    nameTr: tr,
                    abbreviation: abbr,
                    footprint: _ring(geometry['coordinates']),
                    entrances: const [],
                  );
                case ('entrance', 'Point'):
                  final building = properties['building'];
                  final lift = properties['lift'];
                  final access = AccessKind.values
                      .where((value) => value.name == properties['access'])
                      .firstOrNull;
                  if (building is! String ||
                      lift is! bool ||
                      !_validCode(building) ||
                      access == null) {
                    _invalid();
                  }
                  (entrances[building] ??= []).add(
                    CampusEntrance(
                      code: id,
                      nameEn: en,
                      nameTr: tr,
                      access: access,
                      lift: lift,
                      point: _point(geometry['coordinates']),
                    ),
                  );
                default:
                  _invalid();
              }
            } else {
              _invalid();
            }
          } else {
            _invalid();
          }
        }
        if (buildings.isEmpty ||
            entrances.keys.any((id) => !buildings.containsKey(id))) {
          _invalid();
        }
        return CampusCatalog(
          revision,
          List.unmodifiable([
            for (final building in buildings.values)
              CampusBuilding(
                code: building.code,
                nameEn: building.nameEn,
                nameTr: building.nameTr,
                abbreviation: building.abbreviation,
                footprint: building.footprint,
                entrances: List.unmodifiable(entrances[building.code] ?? []),
              ),
          ]),
        );
      }
    } on FormatException {
      _invalid();
    }
    _invalid();
  }

  static bool _validCode(String value) =>
      value.length <= 48 && _slug.hasMatch(value);
  static bool _validLabel(String value) =>
      value.trim().isNotEmpty && value.length <= 80;

  static CampusPoint _point(Object? input) {
    if (input case [final num x, final num y]
        when x.isFinite &&
            y.isFinite &&
            x >= -180 &&
            x <= 180 &&
            y >= -90 &&
            y <= 90) {
      return CampusPoint(x.toDouble(), y.toDouble());
    }
    _invalid();
  }

  static List<CampusPoint> _ring(Object? coordinates) {
    if (coordinates case [final List<dynamic> positions]
        when positions.length >= 4 && positions.length <= 100) {
      final ring = positions.map(_point).toList(growable: false);
      final first = ring.first;
      final last = ring.last;
      if (first.longitude != last.longitude ||
          first.latitude != last.latitude) {
        _invalid();
      }
      var area = 0.0;
      for (var i = 1; i < ring.length; i++) {
        final a = ring[i - 1];
        final b = ring[i];
        area +=
            (a.longitude - first.longitude) * (b.latitude - first.latitude) -
            (b.longitude - first.longitude) * (a.latitude - first.latitude);
      }
      if (area == 0) _invalid();
      return List.unmodifiable(ring);
    }
    _invalid();
  }

  static Never _invalid() =>
      throw const CampusException(CampusIssue.invalidCatalog);
}
