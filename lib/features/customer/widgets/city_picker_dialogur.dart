import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_dropdown_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/get_city_cubit.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class CityPickerDialogue extends StatefulWidget {
  const CityPickerDialogue({required this.onSelected, required this.selectedStateId, super.key});
  final ValueChanged<AppDropdownItem<String>> onSelected;
  final ValueNotifier<int> selectedStateId;

  @override
  State<CityPickerDialogue> createState() => _CityPickerDialogueState();
}

class _CityPickerDialogueState extends State<CityPickerDialogue> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    _searchController.addDebouncedListener((text) {
      if (!mounted) return;
      context.read<GetCityCubit>().searchCities(text);
    });
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<GetCityCubit, bool>((c) => c.state is GetCityLoading);

    return PopScope(
      canPop: !isLoading,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<GetCityCubit>().clearSearch();
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.rh(context))),
        backgroundColor: context.scheme.surface,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            maxWidth: context.width * (context.isTablet ? 0.7 : 0.85),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.rw(context)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: _searchController,
                  hintText: AppLabels.searchCity.tr,
                  prefixIcon: Icon(Icons.search, color: context.scheme.onSurfaceVariant),
                  fillColor: context.scheme.surface,
                  borderColor: context.scheme.outline,
                ),
                Flexible(
                  child: BlocBuilder<GetCityCubit, GetCityState>(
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
                      //         onRetry: () => context.read<FetchCitiesCubit>().fetchCities(districtId: widget.selectedStateId.value),
                      //       ),
                      //     ),
                      //   );
                      // }

                      if (state is GetCityLoaded) {
                        final items = state.searchQuery.isNotEmpty ? state.filterCity : state.cities;
                        if (state.searchQuery.isNotEmpty && state.filterCity.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noCityDataFoundForSearch.tr,
                              color: context.color.onSurfaceVariant,
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (state.cities.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noCityFound.tr,
                              color: context.color.onSurfaceVariant,
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return ScrollbarTheme(
                          data: ScrollbarThemeData(
                            thickness: const WidgetStatePropertyAll(3.5),
                            radius: const Radius.circular(8),
                            thumbColor: WidgetStatePropertyAll(
                              context.scheme.onSurfaceVariant.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Scrollbar(
                            controller: _scrollController,
                            child: ListView.builder(
                              controller: _scrollController,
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
                                    Navigator.of(context).pop();
                                  },
                                );
                              },
                            ),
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
