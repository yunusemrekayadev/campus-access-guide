import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../features/campus/data/catalog_parser.dart';
import '../features/campus/data/objectbox_campus_repository.dart';
import '../features/campus/domain/campus_repository.dart';
import '../objectbox.g.dart';
import 'preferences.dart';

typedef CampusStartup = ({GetIt services, Store store});

GetIt campusServices(CampusRepository repository, AppPreferences preferences) =>
    GetIt.asNewInstance()
      ..registerSingleton<CampusRepository>(repository)
      ..registerSingleton<AppPreferences>(preferences);

Future<CampusStartup> bootstrapCampus() async {
  final catalog = CatalogParser.parse(
    await rootBundle.loadString('assets/campus.geojson'),
  );
  final preferences = await AppPreferences.load();
  final directory = await getApplicationSupportDirectory();
  await directory.create(recursive: true);
  final store = await openStore(directory: path.join(directory.path, 'campus'));
  try {
    final repository = ObjectBoxCampusRepository(store)..importCatalog(catalog);
    return (services: campusServices(repository, preferences), store: store);
  } catch (_) {
    store.close();
    preferences.dispose();
    rethrow;
  }
}
