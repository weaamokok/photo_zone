import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../deps.dart';
import '../../../local_storage/src/photo_local_database_repo.dart';
import 'logic/cubit/main_layout_cubit.dart';
import 'main_layout_page.dart';

class MainLayoutComposer {
  static Widget makeMainLayoutPage() {
    return BlocProvider(
      create: (context) =>
          MainLayoutCubit(localStorage: locator<LocalStorage>()),
      child: const MainLayoutPage(),
    );
  }
}
