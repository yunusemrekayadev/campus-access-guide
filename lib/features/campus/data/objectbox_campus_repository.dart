import 'package:objectbox/objectbox.dart';

import '../../../objectbox.g.dart' show BuildingRecord_;
import '../domain/campus.dart';
import '../domain/campus_repository.dart';
import 'campus_entities.dart';

class ObjectBoxCampusRepository implements CampusRepository {
  ObjectBoxCampusRepository(this.store)
    : _buildings = store.box<BuildingRecord>(),
      _entrances = store.box<EntranceRecord>(),
      _revision = store.box<CatalogRevision>();

  final Store store;
  final Box<BuildingRecord> _buildings;
  final Box<EntranceRecord> _entrances;
  final Box<CatalogRevision> _revision;

  void importCatalog(CampusCatalog catalog) {
    store.runInTransaction(TxMode.write, () {
      final imported = _revision.getAll().singleOrNull;
      if (imported != null && imported.revision >= catalog.revision) return;
      final previous = {
        for (final item in _buildings.getAll()) item.code: item,
      };
      _entrances.removeAll();
      for (final building in catalog.buildings) {
        final old = previous.remove(building.code);
        final item = BuildingRecord(
          id: old?.id ?? 0,
          code: building.code,
          nameEn: building.nameEn,
          nameTr: building.nameTr,
          abbreviation: building.abbreviation,
          footprint: [
            for (final point in building.footprint) ...[
              point.longitude,
              point.latitude,
            ],
          ],
          favorite: old?.favorite ?? false,
        );
        final target = _buildings.put(item);
        _entrances.putMany([
          for (final entrance in building.entrances)
            EntranceRecord(
              code: entrance.code,
              nameEn: entrance.nameEn,
              nameTr: entrance.nameTr,
              access: entrance.access.name,
              lift: entrance.lift,
              longitude: entrance.point.longitude,
              latitude: entrance.point.latitude,
            )..building.targetId = target,
        ]);
      }
      _buildings.removeMany(previous.values.map((item) => item.id).toList());
      _revision.put(
        CatalogRevision(id: imported?.id ?? 0, revision: catalog.revision),
      );
    });
  }

  @override
  Future<CampusResult<List<CampusBuilding>>> load() async =>
      _guard(() => store.runInTransaction(TxMode.read, _snapshot));

  @override
  Future<CampusResult<List<CampusBuilding>>> setFavorite(
    String code,
    bool value,
  ) async => _guard(
    () => store.runInTransaction(TxMode.write, () {
      final query = _buildings.query(BuildingRecord_.code.equals(code)).build();
      try {
        final item = query.findUnique();
        if (item == null) {
          throw const CampusException(CampusIssue.missingBuilding);
        }
        item.favorite = value;
        _buildings.put(item);
        return _snapshot();
      } finally {
        query.close();
      }
    }),
  );

  List<CampusBuilding> _snapshot() => List.unmodifiable(
    _buildings.getAll().map(
      (building) => CampusBuilding(
        code: building.code,
        nameEn: building.nameEn,
        nameTr: building.nameTr,
        abbreviation: building.abbreviation,
        favorite: building.favorite,
        footprint: List.unmodifiable([
          for (var i = 0; i < building.footprint.length; i += 2)
            CampusPoint(building.footprint[i], building.footprint[i + 1]),
        ]),
        entrances: List.unmodifiable(
          building.entrances.map(
            (entry) => CampusEntrance(
              code: entry.code,
              nameEn: entry.nameEn,
              nameTr: entry.nameTr,
              access: AccessKind.values.byName(entry.access),
              lift: entry.lift,
              point: CampusPoint(entry.longitude, entry.latitude),
            ),
          ),
        ),
      ),
    ),
  );

  CampusResult<T> _guard<T>(T Function() read) {
    try {
      return CampusSuccess(read());
    } on CampusException catch (error) {
      return CampusFailure(error.issue);
    } on Exception {
      return const CampusFailure(CampusIssue.storage);
    }
  }
}
