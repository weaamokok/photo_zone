import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photo_zone_app/app/app.dart';
import 'package:photo_zone_app/data/data_deps.dart';

import 'support/test_env.dart';

/// Drift answers queries on real time, which widget tests fake. Let real
/// time pass, then render what arrived.
Future<void> settleData(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Unmounts the app so database streams close, then lets drift's delayed
/// stream cleanup run.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('first launch invites you to create an album', (tester) async {
    final env = await tester.runAsync(TestEnv.create);

    await tester.pumpWidget(
      ProviderScope(overrides: env!.overrides, child: const PhotoZoneApp()),
    );
    await settleData(tester);

    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('Create your first album'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('a new album shows up as a folder', (tester) async {
    final env = await tester.runAsync(TestEnv.create);
    final container = ProviderContainer(overrides: env!.overrides);
    addTearDown(container.dispose);
    await tester.runAsync(() => container
        .read(DataDeps.albumRepository)
        .create(name: 'Balcony garden', color: 0xffBFD8AF));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PhotoZoneApp(),
      ),
    );
    await settleData(tester);

    expect(find.text('Balcony garden'), findsOneWidget);
    expect(find.text('No photos yet'), findsOneWidget);

    await unmount(tester);
  });
}
