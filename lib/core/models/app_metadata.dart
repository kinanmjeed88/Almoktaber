import 'package:isar/isar.dart';

part 'app_metadata.g.dart';

@collection
class AppMetadata {
  Id id = 1;

  int schemaVersion = 1;
  DateTime updatedAt = DateTime.now();

  AppMetadata({this.schemaVersion = 1});

  AppMetadata.empty();
}
