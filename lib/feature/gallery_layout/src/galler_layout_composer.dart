import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_zone_app/deps.dart';
import 'package:photo_zone_app/local_storage/src/photo_local_database_repo.dart';

import 'gallery_layout_page.dart';
import 'logic/cubit/gallery_manager_cubit.dart';

class GalleryComposer {
  static Widget makeGallery({int? categoryId}) {
    return BlocProvider<GalleryManagerCubit>(
      create: (context) {
        return GalleryManagerCubit(localRepo: locator<LocalStorage>())
          ..fetchPhotos(categoryId: categoryId);
      },
      child: const GalleryLayoutPage(),
    );
  }
}
