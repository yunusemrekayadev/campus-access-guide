import 'package:objectbox/objectbox.dart';

@Entity()
class BuildingRecord {
  BuildingRecord({
    this.id = 0,
    required this.code,
    required this.nameEn,
    required this.nameTr,
    required this.abbreviation,
    required this.footprint,
    this.favorite = false,
  });

  @Id()
  int id;
  @Unique()
  String code;
  String nameEn;
  String nameTr;
  String abbreviation;
  List<double> footprint;
  bool favorite;

  @Backlink('building')
  final entrances = ToMany<EntranceRecord>();
}

@Entity()
class EntranceRecord {
  EntranceRecord({
    this.id = 0,
    required this.code,
    required this.nameEn,
    required this.nameTr,
    required this.access,
    required this.lift,
    required this.longitude,
    required this.latitude,
  });

  @Id()
  int id;
  @Unique()
  String code;
  String nameEn;
  String nameTr;
  String access;
  bool lift;
  double longitude;
  double latitude;
  final building = ToOne<BuildingRecord>();
}

@Entity()
class CatalogRevision {
  CatalogRevision({this.id = 0, required this.revision});
  @Id()
  int id;
  int revision;
}
