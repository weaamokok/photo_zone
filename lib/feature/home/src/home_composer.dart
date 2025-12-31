import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../deps.dart';
import '../../../local_storage/src/photo_local_database_repo.dart';
import '../../profile_layout/logic/cubit/profile_cubit.dart';
import 'cubit/add_category_cubit.dart';
import 'home_page.dart';

class HomeComposer {
  static Widget makeHomePage() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AddCategoryCubit>(
          create: (context) =>
              AddCategoryCubit(localRepo: locator<LocalStorage>())
                ..fetchFolders(),
        ),
        BlocProvider<ProfileCubit>(
          create: (context) =>
              ProfileCubit(localStorage: locator<LocalStorage>())
                ..fetchUserInfo(),
        ),
      ],
      child: const HomePage(),
    );
  }
}
