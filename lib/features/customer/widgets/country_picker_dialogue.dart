import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_dropdown_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/commons/widgets/custom_textformfiled_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/customer/cubits/get_country_cubit.dart';
import 'package:voltaca/utils/extensions/context_extensions.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';
import 'package:voltaca/utils/extensions/search_extensions.dart';

class CountryPickerDialog extends StatefulWidget {
  const CountryPickerDialog({required this.onSelected, super.key});
  final ValueChanged<AppDropdownItem<String>> onSelected;

  @override
  State<CountryPickerDialog> createState() => _CountryPickerDialogState();
}

class _CountryPickerDialogState extends State<CountryPickerDialog> {
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    _searchController.addDebouncedListener((text) {
      if (!mounted) return;
      context.read<GetCountryCubit>().searchCountries(text);
    });
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (context.read<GetCountryCubit>().state is! GetCountryLoading) {
          context.read<GetCountryCubit>().clearSearch();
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
                  hintText: AppLabels.searchCountry.tr,
                  prefixIcon: Icon(Icons.search, color: context.scheme.onSurfaceVariant),
                  fillColor: context.scheme.surface,
                  borderColor: context.scheme.outline,
                ),
                Flexible(
                  child: BlocBuilder<GetCountryCubit, GetCountryState>(
                    builder: (context, state) {
                      if (state is GetCountrySuccess) {
                        final items = state.searchQuery.isNotEmpty ? state.filterCountries : state.countries;
                        if (state.searchQuery.isNotEmpty && state.filterCountries.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noCountryDataFoundForSearch.tr,
                              color: context.color.onSurfaceVariant,
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (state.countries.isEmpty) {
                          return Center(
                            child: CustomText(
                              AppLabels.noCountryFound.tr,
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
