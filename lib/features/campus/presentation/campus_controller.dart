import 'package:flutter/foundation.dart';

import '../domain/campus.dart';
import '../domain/campus_repository.dart';

class CampusController extends ChangeNotifier {
  CampusController(this._repository);
  final CampusRepository _repository;
  List<CampusBuilding> buildings = const [];
  CampusIssue? loadIssue;
  bool loading = true;
  bool writing = false;
  bool _disposed = false;

  Future<void> load() async {
    loading = true;
    _notify();
    switch (await _repository.load()) {
      case CampusSuccess(:final value):
        buildings = value;
        loadIssue = null;
      case CampusFailure(:final issue):
        loadIssue = issue;
    }
    loading = false;
    _notify();
  }

  CampusBuilding? find(String code) =>
      buildings.where((item) => item.code == code).firstOrNull;

  Future<bool> toggleFavorite(CampusBuilding building) async {
    if (writing) return false;
    writing = true;
    _notify();
    final result = await _repository.setFavorite(
      building.code,
      !building.favorite,
    );
    if (result case CampusSuccess(:final value)) buildings = value;
    writing = false;
    _notify();
    return result is CampusSuccess<List<CampusBuilding>>;
  }

  List<CampusBuilding> filtered({
    required String search,
    required String language,
    required bool favorites,
    required bool stepFree,
  }) {
    String fold(String input) =>
        input.toLowerCase().replaceAll('i\u0307', 'i').replaceAll('ı', 'i');
    final term = fold(search.trim());
    final results = buildings
        .where(
          (building) =>
              (!favorites || building.favorite) &&
              (!stepFree || building.stepFreeCount > 0) &&
              fold(
                '${building.nameEn} ${building.nameTr} ${building.abbreviation}',
              ).contains(term),
        )
        .toList();
    results.sort(
      (a, b) => fold(a.name(language)).compareTo(fold(b.name(language))),
    );
    return results;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
