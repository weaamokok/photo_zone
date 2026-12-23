import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_zone_app/feature/profile_layout/profile_page.dart';

import '../../deps.dart';
import '../../local_storage/src/photo_local_database_repo.dart';
import '../gallery_layout/src/logic/cubit/gallery_manager_cubit.dart';
import 'logic/cubit/profile_cubit.dart';

class ProfileComposer {
  static Widget makeProfilePage() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProfileCubit>(
          create: (context) =>
              ProfileCubit(localStorage: locator<LocalStorage>())
                ..fetchUserInfo(),
        ),
        BlocProvider<GalleryManagerCubit>(
          create: (context) =>
              GalleryManagerCubit(localRepo: locator<LocalStorage>())
                ..fetchPhotos(),
        ),
      ],
      child: const ProfilePage(),
    );
  }
}
