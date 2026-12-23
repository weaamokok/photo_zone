import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_zone_app/feature/photo/photo_page.dart';

import '../../deps.dart';
import '../../local_storage/src/photo_local_database_repo.dart';
import '../home/src/cubit/add_category_cubit.dart';
import 'logic/photo_cubit.dart';

class PhotoMaker {
  static Widget makePhotoPage(
      {required String photoPath, required int photoKey}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AddCategoryCubit>(
          create: (context) =>
              AddCategoryCubit(localRepo: locator<LocalStorage>())
                ..fetchFolders(),
        ),
        BlocProvider(
          create: (context) =>
              PhotoCubit(localRepo: locator<LocalStorage>(), photoKey: photoKey)
                ..getCategories(),
        )
      ],
      child: PhotoPage(photoPath: photoPath),
    );
  }
}
