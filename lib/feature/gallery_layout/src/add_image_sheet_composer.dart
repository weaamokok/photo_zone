import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_zone_app/deps.dart';
import 'package:photo_zone_app/feature/gallery_layout/src/widget/add_image_sheet.dart';

import '../../../local_storage/src/photo_local_database_repo.dart';
import 'logic/cubit/gallery_manager_cubit.dart';

class AddImageComposer {
  static Widget makeAddImageSheet() {
    return BlocProvider<GalleryManagerCubit>(
      create: (context) =>
          GalleryManagerCubit(localRepo: locator<LocalStorage>())
            ..fetchPhotos(),
      child: const AddImageSheet(),
    );
  }
}
