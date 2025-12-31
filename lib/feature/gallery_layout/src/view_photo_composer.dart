import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_zone_app/feature/gallery_layout/src/widget/view_photo.dart';

import '../../../deps.dart';
import '../../../domain_model/hive_image_model.dart';
import '../../../local_storage/src/photo_local_database_repo.dart';
import 'logic/cubit/gallery_manager_cubit.dart';

class ViewPhotoComposer {
  static Widget makePhoto(
      {required List<HivePhoto> photos, required int photoIndex}) {
    return BlocProvider<GalleryManagerCubit>(
      create: (context) =>
          GalleryManagerCubit(localRepo: locator<LocalStorage>()),
      child: ViewPhoto(
        photoIndex: photoIndex,
        photos: photos,
      ),
    );
  }
}
