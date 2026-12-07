enum AccessKind { level, ramp, steps }

class CampusPoint {
  const CampusPoint(this.longitude, this.latitude);
  final double longitude;
  final double latitude;
}

class CampusEntrance {
  const CampusEntrance({
    required this.code,
    required this.nameEn,
    required this.nameTr,
    required this.access,
    required this.lift,
    required this.point,
  });
  final String code;
  final String nameEn;
  final String nameTr;
  final AccessKind access;
  final bool lift;
  final CampusPoint point;

  bool get stepFree => access != AccessKind.steps;
  String name(String language) => language == 'tr' ? nameTr : nameEn;
}

class CampusBuilding {
  const CampusBuilding({
    required this.code,
    required this.nameEn,
    required this.nameTr,
    required this.abbreviation,
    required this.footprint,
    required this.entrances,
    this.favorite = false,
  });
  final String code;
  final String nameEn;
  final String nameTr;
  final String abbreviation;
  final List<CampusPoint> footprint;
  final List<CampusEntrance> entrances;
  final bool favorite;

  String name(String language) => language == 'tr' ? nameTr : nameEn;
  int get stepFreeCount => entrances.where((entry) => entry.stepFree).length;
}

class CampusCatalog {
  const CampusCatalog(this.revision, this.buildings);
  final int revision;
  final List<CampusBuilding> buildings;
}
