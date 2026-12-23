import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/core_deps.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final documents = await getApplicationDocumentsDirectory();
  runApp(
    ProviderScope(
      overrides: [
        CoreDeps.photosDirectory.overrideWithValue(
          Directory(p.join(documents.path, 'photos')),
        ),
      ],
      child: const PhotoZoneApp(),
    ),
  );
}
