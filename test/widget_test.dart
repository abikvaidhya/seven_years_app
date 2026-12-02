import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:seven_years/app.dart';
import 'package:seven_years/core/config/env.dart';
import 'package:seven_years/core/constants/hive_boxes.dart';
import 'package:seven_years/data/local/hive_adapters.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    final tempDir = Directory.systemTemp.createTempSync('hive_test_');
    Hive.init(tempDir.path);
    await registerHiveAdapters();
    await openHiveBoxes();

    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabaseAnonKey,
      );
    } catch (_) {}
  });

  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SevenYearsApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SevenYearsApp), findsOneWidget);
  });
}
