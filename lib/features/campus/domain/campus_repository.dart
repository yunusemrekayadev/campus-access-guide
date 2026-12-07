import 'campus.dart';

enum CampusIssue { invalidCatalog, missingBuilding, storage }

sealed class CampusResult<T> {
  const CampusResult();
}

final class CampusSuccess<T> extends CampusResult<T> {
  const CampusSuccess(this.value);
  final T value;
}

final class CampusFailure<T> extends CampusResult<T> {
  const CampusFailure(this.issue);
  final CampusIssue issue;
}

class CampusException implements Exception {
  const CampusException(this.issue);
  final CampusIssue issue;
}

abstract interface class CampusRepository {
  Future<CampusResult<List<CampusBuilding>>> load();
  Future<CampusResult<List<CampusBuilding>>> setFavorite(
    String code,
    bool value,
  );
}
