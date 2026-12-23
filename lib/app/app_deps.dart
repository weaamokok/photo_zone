import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_router.dart';

abstract final class AppDeps {
  static final router = Provider<GoRouter>((ref) {
    final router = buildAppRouter();
    ref.onDispose(router.dispose);
    return router;
  }, name: 'router');
}
