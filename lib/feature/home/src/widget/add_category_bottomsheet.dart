import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/zone_button.dart';
import '../cubit/add_category_cubit.dart';
import '../cubit/add_category_state.dart';
import '../home_page.dart';

class AddCategoryBottomSheet extends StatefulWidget {
  const AddCategoryBottomSheet({super.key});

  @override
  State<AddCategoryBottomSheet> createState() =>
      _AddCategoryBottomSheetState();
}

class _AddCategoryBottomSheetState extends State<AddCategoryBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: BlocConsumer<AddCategoryCubit, AddCategoryState>(
        listener: (context, state) {
          final bloc = context.read<AddCategoryCubit>();
          if (state.isSuccess) {
            bloc.resetForm();
            Navigator.canPop(context) ? Navigator.pop(context) : null;
            bloc.fetchFolders();
          }
          if (state.isFailure) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Error'),
            ));
          }
        },
        builder: (context, state) {
          final bloc = context.read<AddCategoryCubit>();
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Add Category',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 50),
                    width: double.infinity,
                    height: 50,
                    child: TextFormField(
                        controller: bloc.categoryNameController,
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Category name is required';
                          }
                          return null;
                        },
                        onFieldSubmitted: (_) {
                          if (state.isSubmitting) return;
                          if (_formKey.currentState?.validate() ?? false) {
                            bloc.addCategory();
                          }
                        },
                        decoration: InputDecoration(
                            hintText: 'Category Name..',
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 35),
                            hintStyle: const TextStyle(fontSize: 16),
                            focusedBorder: OutlineInputBorder(
                                borderSide:
                                    const BorderSide(color: Colors.blue),
                                borderRadius: BorderRadius.circular(25)),
                            enabledBorder: OutlineInputBorder(
                                borderSide: const BorderSide(),
                                borderRadius: BorderRadius.circular(25)),
                            border: OutlineInputBorder(
                                borderSide: const BorderSide(),
                                borderRadius: BorderRadius.circular(25)))),
                  ),
                  const SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: colors.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        childAspectRatio: 2, crossAxisCount: 5),
                    itemBuilder: (context, index) => InkWell(
                      onTap: () => bloc.selectFolderColor(
                          color: colors[index], index: index),
                      child: Container(
                        height: 5,
                        width: 30,
                        padding: const EdgeInsets.only(
                            bottom: 5, top: 1, left: 1, right: 1),
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                            border: Border.all(),
                            borderRadius: BorderRadius.circular(20)),
                        child: Container(
                            width: 30,
                            height: 5,
                            decoration: BoxDecoration(
                                color: state.selectedColorIndex == index
                                    ? colors[index].withOpacity(.2)
                                    : colors[index],
                                borderRadius: BorderRadius.circular(20))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ZoneButton(
                    onTap: state.isSubmitting
                        ? null
                        : () {
                            if (_formKey.currentState?.validate() ?? false) {
                              bloc.addCategory();
                            }
                          },
                    isLoading: state.isSubmitting,
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
