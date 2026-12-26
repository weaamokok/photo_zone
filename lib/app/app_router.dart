import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/state_message.dart';
import '../domain/domain.dart';
import '../features/albums/albums_page.dart';
import '../features/camera/camera_page.dart';
import '../features/capture/file_photo_page.dart';
import '../features/compare/compare_controller.dart';
import '../features/compare/compare_page.dart';
import '../features/timelapse/timelapse_page.dart';
import '../features/gallery/gallery_page.dart';
import '../features/shell/shell_page.dart';
import '../features/viewer/viewer_page.dart';
import 'app_routes.dart';

/// Builds the app's router. [AppDeps.router] owns the instance.
GoRouter buildAppRouter({String initialLocation = AppRoutes.albums}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => const _NotFoundPage(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellPage(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.albums,
                builder: (context, state) => const AlbumsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.allPhotos,
                builder: (context, state) =>
                    const GalleryPage(scope: PhotoScope.all),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/gallery/:scope',
        builder: (context, state) =>
            switch (PhotoScope.tryParse(state.pathParameters['scope']!)) {
              final scope? => GalleryPage(scope: scope),
              null => const _NotFoundPage(),
            },
      ),
      GoRoute(
        path: '/view/:scope/:photoId',
        builder: (context, state) => switch ((
          PhotoScope.tryParse(state.pathParameters['scope']!),
          int.tryParse(state.pathParameters['photoId']!),
        )) {
          (final scope?, final photoId?) => ViewerPage(
            scope: scope,
            initialPhotoId: photoId,
          ),
          _ => const _NotFoundPage(),
        },
      ),
      GoRoute(
        path: '/compare/:scope',
        builder: (context, state) => switch (PhotoScope.tryParse(
          state.pathParameters['scope']!,
        )) {
          final scope? => ComparePage(
            request: CompareRequest(
              scope,
              beforeId: int.tryParse(state.uri.queryParameters['before'] ?? ''),
              afterId: int.tryParse(state.uri.queryParameters['after'] ?? ''),
            ),
          ),
          null => const _NotFoundPage(),
        },
      ),
      GoRoute(
        path: '/play/:scope',
        builder: (context, state) =>
            switch (PhotoScope.tryParse(state.pathParameters['scope']!)) {
              final scope? => TimelapsePage(scope: scope),
              null => const _NotFoundPage(),
            },
      ),
      GoRoute(
        path: '/camera/:albumId',
        builder: (context, state) =>
            switch (int.tryParse(state.pathParameters['albumId']!)) {
              final albumId? => CameraPage(albumId: albumId),
              null => const _NotFoundPage(),
            },
      ),
      GoRoute(
        path: '/file/:photoId',
        builder: (context, state) =>
            switch (int.tryParse(state.pathParameters['photoId']!)) {
              final photoId? => FilePhotoPage(photoId: photoId),
              null => const _NotFoundPage(),
            },
      ),
    ],
  );
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: StateMessage(
        icon: EneftyIcons.danger_outline,
        message: "This page doesn't exist.",
        action: TextButton(
          onPressed: () => context.go(AppRoutes.albums),
          child: const Text('Back to albums'),
        ),
      ),
    );
  }
}
