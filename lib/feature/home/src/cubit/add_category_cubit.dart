import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

import '../../../../domain_model/category_model.dart';
import '../../../../domain_model/hive_category.dart';
import '../../../../local_storage/src/photo_local_database_repo.dart';
import '../../../../remote_service/remote_service_api.dart';
import 'add_category_state.dart';

class AddCategoryCubit extends Cubit<AddCategoryState> {
  AddCategoryCubit({required this.localRepo})
      : super(const AddCategoryState(
            folders: [],
            selectedColorIndex: 0,
            isSubmitting: false,
            isSuccess: false,
            isFailure: false));
  static const int defaultFolderColor = 0xffB7C9F2;
  final RemoteServiceApi api = RemoteServiceApi();
  final LocalStorage localRepo;
  final TextEditingController categoryNameController = TextEditingController();
  int? folderColor;
  void addCategory() async {
    final categoryName = categoryNameController.text.trim();
    if (categoryName.isEmpty) {
      return;
    }
    emit(
        state.copyWith(isSubmitting: true, isSuccess: false, isFailure: false));
    //remote
    // final response = await api.createCategory(
    //     categoryName: categoryNameController.text,
    //     folderColor: state.selectedColorIndex == 0 ? 0xffB7C9F2 : folderColor);
    final response = await localRepo.addCategory(
        categoryModel: HiveCategory(
            categoryName: categoryName,
            folderColor: folderColor ?? defaultFolderColor,
            createdAt: DateTime.now()));
    response.fold(
        (l) => emit(state.copyWith(
            isSubmitting: false, isFailure: true, isSuccess: false)),
        (r) => emit(state.copyWith(
            isSubmitting: false, isSuccess: true, isFailure: false)));
  }

  void fetchFolders() async {
    //emit(state.copyWith(isSuccess: false));
    //remote
    // final response = await api.fetchFolders();
    final response = await localRepo.getCategories();
    response.fold((l) => emit(state.copyWith(isFailure: true)), (r) {
      emit(state.copyWith(
          isSuccess: false,
          //remote imp
          // folders:r==null?[] :r
          //     .map((e) => CategoryModel(
          //         categoryName: e.get('category_name'),
          //         folderColor: e.get('folder_color'),
          //         createdAt: e.get('created_at').toString()))
          //     .toList()
          folders: r == null
              ? []
              : r
                  .map((e) => CategoryModel(
                      id: e.key,
                      categoryName: e.categoryName ?? '',
                      folderColor: e.folderColor,
                      createdAt: e.createdAt.toString()))
                  .toList()));
    });
  }

  void selectFolderColor({required Color color, required int index}) {
    folderColor = color.value;
    emit(state.copyWith(selectedColorIndex: index));
  }

  void resetForm() {
    categoryNameController.clear();
    folderColor = null;
    emit(state.copyWith(
        selectedColorIndex: 0,
        isSubmitting: false,
        isSuccess: false,
        isFailure: false));
  }

  @override
  Future<void> close() {
    categoryNameController.dispose();
    return super.close();
  }
}
