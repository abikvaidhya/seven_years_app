import 'package:hive_flutter/hive_flutter.dart';

import 'app_constants.dart';

Future<void> openHiveBoxes() async {
  await Future.wait([
    Hive.openBox(AppConstants.hiveBoxSettings),
    Hive.openBox(AppConstants.hiveBoxCache),
    Hive.openBox(AppConstants.hiveBoxPrayers),
  ]);
}

Box get settingsBox => Hive.box(AppConstants.hiveBoxSettings);
Box get cacheBox => Hive.box(AppConstants.hiveBoxCache);
Box get prayersBox => Hive.box(AppConstants.hiveBoxPrayers);
