import 'package:bloc/bloc.dart';
import 'package:photo_zone_app/feature/profile_layout/logic/cubit/profile_state.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../domain_model/generic_state.dart';
import '../../../../domain_model/user_model.dart';
import '../../../../local_storage/src/photo_local_database_repo.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required this.localStorage})
      : super(const ProfileState(
            user: GenericState.initial(), navigateBack: false));
  final LocalStorage localStorage;

  void registertUser({required UserHive user}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final response = await localStorage.addUser(userHive: user);
    response.fold(
      (l) {
        return;
      },
      (r) {
        prefs.setInt('userId', r);
        emit(state.copyWith(navigateBack: true));
      },
    );
  }

  void updateUserProfileImage({required String image}) async {
    emit(state.copyWith(imageFile: image));
    final loadedUser = state.user.maybeWhen(
      orElse: () => null,
      loaded: (data) => data,
    );
    if (loadedUser != null) {
      final updatedUser = loadedUser.copyWith(image: image);
      updateUserInfo(user: updatedUser, navigateBack: false);
      return;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) return;

    final response = await localStorage.fetchUserInfo(userId: userId);
    response.fold(
      (l) => emit(state.copyWith(user: const GenericState.failedProcess())),
      (user) {
        if (user == null) {
          emit(state.copyWith(user: const GenericState.emptyPage()));
          return;
        }
        final updatedUser = user.copyWith(image: image, id: userId);
        updateUserInfo(user: updatedUser, navigateBack: false);
      },
    );
  }

  void fetchUserInfo() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    if (userId == null) {
      emit(state.copyWith(user: const GenericState.emptyPage()));

      return;
    }
    emit(state.copyWith(user: const GenericState.loading()));

    final response = await localStorage.fetchUserInfo(userId: userId);
    response.fold(
      (l) => emit(state.copyWith(user: const GenericState.failedProcess())),
      (r) {
        if (r == null) {
          emit(state.copyWith(user: const GenericState.emptyPage()));
          return;
        }
        emit(state.copyWith(user: GenericState.loaded(r)));
      },
    );
  }

  updateUserInfo({required UserHive user, bool navigateBack = true}) async {
    emit(state.copyWith(user: const GenericState.loading()));

    final response = await localStorage.updateUserInfo(user: user);
    response.fold(
      (l) => emit(state.copyWith(
          user: const GenericState.failedProcess(), navigateBack: false)),
      (r) => emit(state.copyWith(
          user: GenericState.loaded(r), navigateBack: navigateBack)),
    );
  }
}
