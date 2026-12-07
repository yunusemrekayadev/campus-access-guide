import 'package:campus_access_guide/campus_app.dart';
import 'package:campus_access_guide/core/bootstrap.dart';
import 'package:campus_access_guide/core/preferences.dart';
import 'package:campus_access_guide/features/campus/domain/campus.dart';
import 'package:campus_access_guide/features/campus/domain/campus_repository.dart';
import 'package:flutter/widgets.dart';

Widget testApp(CampusRepository repository) =>
    CampusApp(services: campusServices(repository, AppPreferences(null)));

class MemoryCatalog implements CampusRepository {
  MemoryCatalog(this.buildings);
  List<CampusBuilding> buildings;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<CampusResult<List<CampusBuilding>>> load() async => failRead
      ? const CampusFailure(CampusIssue.storage)
      : CampusSuccess(buildings);

  @override
  Future<CampusResult<List<CampusBuilding>>> setFavorite(
    String code,
    bool value,
  ) async {
    if (failWrite) return const CampusFailure(CampusIssue.storage);
    buildings = [
      for (final item in buildings)
        if (item.code == code)
          CampusBuilding(
            code: item.code,
            nameEn: item.nameEn,
            nameTr: item.nameTr,
            abbreviation: item.abbreviation,
            footprint: item.footprint,
            entrances: item.entrances,
            favorite: value,
          )
        else
          item,
    ];
    return CampusSuccess(buildings);
  }
}
