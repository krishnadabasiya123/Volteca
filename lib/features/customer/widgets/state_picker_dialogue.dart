import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_dropdown_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/get_state_cubit.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class StatePickerDialog extends StatefulWidget {
  const StatePickerDialog({required this.onSelected, required this.selectedCountryId, super.key});
  final ValueChanged<AppDropdownItem<String>> onSelected;
  final ValueNotifier<int> selectedCountryId;

  @override
  State<StatePickerDialog> createState() => _StatePickerDialogState();
}

class _StatePickerDialogState extends State<StatePickerDialog> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    _searchController.addDebouncedListener((text) {
      if (!mounted) return;
      context.read<GetStateCubit>().searchStates(text);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.read<GetStateCubit>().state is! GetStateLoaded) {
          context.read<GetStateCubit>().clearSearch();
          Get.back<void>();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.rh(context))),
        backgroundColor: context.scheme.surface,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7, maxWidth: context.isTablet ? context.width * 0.7 : 0.8),
          child: Padding(
            padding: EdgeInsets.all(16.rw(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: _searchController,
                  hintText: AppLabels.searchState.tr,
                  prefixIcon: Icon(Icons.search, color: context.scheme.onSurfaceVariant),
                  fillColor: context.scheme.surface,
                  borderColor: context.scheme.outline,
                ),
                Flexible(
                  child: BlocBuilder<GetStateCubit, GetStateState>(
                    builder: (context, state) {
                      // if (state is FetchCitiesLoading) {
                      //   return Padding(
                      //     padding: EdgeInsets.all(24.rh(context)),
                      //     child: const Center(child: CircularProgressIndicator()),
                      //   );
                      // }

                      // if (state is FetchCitiesError) {
                      //   return Padding(
                      //     padding: EdgeInsets.all(24.rh(context)),
                      //     child: CustomErrorWidget(
                      //       errorType: state.exception.type,
                      //       retry: ErrorRetry(
                      //         onRetry: () => context.read<GetStateCubit>().fetchCities(districtId: widget.selectedCountryId.value),
                      //       ),
                      //     ),
                      //   );
                      // }

                      if (state is GetStateLoaded) {
                        final items = state.searchQuery.isNotEmpty ? state.filterState : state.states;
                        if (state.searchQuery.isNotEmpty && state.filterState.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noStateDataFoundForSearch.tr,
                              color: context.color.onSurfaceVariant,
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (state.states.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noStateFound.tr,
                              color: context.color.onSurfaceVariant,
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return Scrollbar(
                          thumbVisibility: true,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                visualDensity: const VisualDensity(vertical: -4),
                                dense: true,
                                title: CustomText(
                                  item.name,
                                  color: context.scheme.onSurface,
                                  fontSize: 12,
                                ),
                                onTap: () {
                                  widget.onSelected(AppDropdownItem(value: item.id.toString(), label: item.name));
                                  Get.back<void>();
                                },
                              );
                            },
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
