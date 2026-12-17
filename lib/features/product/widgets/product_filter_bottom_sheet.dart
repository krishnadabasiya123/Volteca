import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/commons/widgets/custom_bottom_sheet.dart';
import 'package:voltaca/commons/widgets/custom_button.dart';
import 'package:voltaca/commons/widgets/custom_error_widget.dart';
import 'package:voltaca/commons/widgets/custom_text_widget.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/core/theme/theme_context.dart';
import 'package:voltaca/features/product/cubits/get_brand_cubit.dart';
import 'package:voltaca/features/product/cubits/get_category_cubit.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

Future<Map<String, dynamic>?> showProductFilterBottomSheet(
  BuildContext context, {
  List<int> initialCategoryIds = const [],
  List<int> initialBrandIds = const [],
}) {
  final categoryCubit = context.read<GetCategoryCubit>();
  final brandCubit = context.read<GetBrandCubit>();

  return showCustomBottomSheet<Map<String, dynamic>>(
    context: context,
    title: AppLabels.filters.tr,
    builder: (ctx, setSheetState) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<GetCategoryCubit>.value(value: categoryCubit),
          BlocProvider<GetBrandCubit>.value(value: brandCubit),
        ],
        child: _FilterBottomSheetContent(
          initialCategoryIds: initialCategoryIds,
          initialBrandIds: initialBrandIds,
        ),
      );
    },
  );
}

enum _FilterTab { category, brand }

class _FilterBottomSheetContent extends StatefulWidget {
  const _FilterBottomSheetContent({
    required this.initialCategoryIds,
    required this.initialBrandIds,
  });

  final List<int> initialCategoryIds;
  final List<int> initialBrandIds;

  @override
  State<_FilterBottomSheetContent> createState() => _FilterBottomSheetContentState();
}

class _FilterBottomSheetContentState extends State<_FilterBottomSheetContent> {
  late Set<int> selectedCategoryIds;
  late Set<int> selectedBrandIds;
  _FilterTab activeTab = _FilterTab.category;

  final ScrollController _categoryScroll = ScrollController();
  final ScrollController _brandScroll = ScrollController();

  @override
  void initState() {
    super.initState();

    selectedCategoryIds = Set<int>.from(widget.initialCategoryIds);
    selectedBrandIds = Set<int>.from(widget.initialBrandIds);

    final categoryCubit = context.read<GetCategoryCubit>();
    if (categoryCubit.state is GetCategoryInitial || categoryCubit.state is GetCategoryFailure) {
      categoryCubit.getCategories();
    }

    final brandCubit = context.read<GetBrandCubit>();
    if (brandCubit.state is GetBrandInitial || brandCubit.state is GetBrandFailure) {
      brandCubit.getBrand();
    }
  }

  @override
  void dispose() {
    _categoryScroll.dispose();
    _brandScroll.dispose();
    super.dispose();
  }

  bool get _hasSelection => selectedCategoryIds.isNotEmpty || selectedBrandIds.isNotEmpty;

  bool get _hasChanges => !_sameSet(selectedCategoryIds, widget.initialCategoryIds) || !_sameSet(selectedBrandIds, widget.initialBrandIds);

  bool _sameSet(Set<int> a, List<int> b) => a.length == b.length && a.containsAll(b);

  void _toggleCategory(int id) {
    setState(() {
      if (!selectedCategoryIds.add(id)) selectedCategoryIds.remove(id);
    });
  }

  void _toggleBrand(int id) {
    setState(() {
      if (!selectedBrandIds.add(id)) selectedBrandIds.remove(id);
    });
  }

  void _resetFilters() {
    Get.back<Map<String, dynamic>>(
      result: {
        'categoryIds': <int>[],
        'brandIds': <int>[],
      },
    );
  }

  void _applyFilters() {
    Get.back<Map<String, dynamic>>(
      result: {
        'categoryIds': selectedCategoryIds.toList(),
        'brandIds': selectedBrandIds.toList(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = context.scheme.outlineVariant.withValues(alpha: 0.5);

    // Sheet no content area: screen na 50% fix
    final contentHeight = MediaQuery.of(context).size.height * 0.4;

    return SizedBox(
      height: contentHeight,
      child: Column(
        children: [
          // TWO PANE CARD (bachelu badhu space le)
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: context.scheme.surface,
                borderRadius: BorderRadius.circular(16.rh(context)),
                border: Border.all(color: border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // LEFT MENU
                  SizedBox(
                    width: 120.rw(context),
                    child: ListView(
                      children: [
                        _buildLeftTab(
                          context,
                          tab: _FilterTab.category,
                          title: AppLabels.category.tr,
                          selectedCount: selectedCategoryIds.length,
                        ),
                        _buildLeftTab(
                          context,
                          tab: _FilterTab.brand,
                          title: AppLabels.brand.tr,
                          selectedCount: selectedBrandIds.length,
                        ),
                      ],
                    ),
                  ),

                  VerticalDivider(width: 1, thickness: 1, color: border),

                  // RIGHT CONTENT
                  Expanded(
                    child: activeTab == _FilterTab.category ? _buildCategoryPane(context) : _buildBrandPane(context),
                  ),
                ],
              ),
            ),
          ),

          16.rhSizedBox(context),

          // ACTION BUTTONS
          Row(
            children: [
              Expanded(
                child: _Disabled(
                  disabled: !_hasSelection,
                  child: CustomButton.outline(
                    onPressed: _resetFilters,
                    text: AppLabels.reset.tr,
                  ),
                ),
              ),
              12.rwSizedBox(context),
              Expanded(
                child: _Disabled(
                  disabled: !_hasChanges,
                  child: CustomButton.filled(
                    onPressed: _applyFilters,
                    text: AppLabels.applyFilters.tr,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- LEFT TAB ----------------

  Widget _buildLeftTab(
    BuildContext context, {
    required _FilterTab tab,
    required String title,
    required int selectedCount,
  }) {
    final isActive = activeTab == tab;
    final primary = context.scheme.primary;

    return InkWell(
      onTap: () => setState(() => activeTab = tab),
      child: Container(
        height: 52.rh(context),
        decoration: BoxDecoration(
          color: isActive ? primary.withValues(alpha: 0.08) : Colors.transparent,
          border: Border(
            right: BorderSide(
              color: isActive ? primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 14.rw(context)),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                title,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? primary : context.scheme.onSurface,
              ),
            ),
            if (selectedCount > 0)
              CustomText(
                selectedCount.toString(),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- RIGHT PANES ----------------

  Widget _buildCategoryPane(BuildContext context) {
    return BlocBuilder<GetCategoryCubit, GetCategoryState>(
      builder: (context, state) {
        if (state is GetCategoryLoading || state is GetCategoryInitial) {
          return _buildLoader(context);
        }

        if (state is GetCategoryFailure) {
          return _buildError(
            context,
            message: state.error.errorMessageKey.tr,
            onRetry: () => context.read<GetCategoryCubit>().getCategories(),
          );
        }

        if (state is GetCategorySuccess) {
          if (state.categories.isEmpty) return _buildEmpty(context);

          return _buildOptionList(
            context,
            controller: _categoryScroll,
            options: state.categories.map((c) => _FilterOption(id: c.id, name: c.name)).toList(),
            selectedIds: selectedCategoryIds,
            onTap: _toggleCategory,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildBrandPane(BuildContext context) {
    return BlocBuilder<GetBrandCubit, GetBrandState>(
      builder: (context, state) {
        if (state is GetBrandLoading || state is GetBrandInitial) {
          return _buildLoader(context);
        }

        if (state is GetBrandFailure) {
          return _buildError(
            context,
            message: state.error.errorMessageKey.tr,
            onRetry: () => context.read<GetBrandCubit>().getBrand(),
          );
        }

        if (state is GetBrandSuccess) {
          if (state.brands.isEmpty) return _buildEmpty(context);

          return _buildOptionList(
            context,
            controller: _brandScroll,
            options: state.brands.map((b) => _FilterOption(id: b.id, name: b.name)).toList(),
            selectedIds: selectedBrandIds,
            onTap: _toggleBrand,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildOptionList(
    BuildContext context, {
    required ScrollController controller,
    required List<_FilterOption> options,
    required Set<int> selectedIds,
    required ValueChanged<int> onTap,
  }) {
    return Scrollbar(
      controller: controller,
      thumbVisibility: true,
      thickness: 4,
      radius: const Radius.circular(4),
      child: ListView.builder(
        controller: controller,
        itemCount: options.length,
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = selectedIds.contains(option.id);

          return InkWell(
            onTap: () => onTap(option.id),
            child: SizedBox(
              height: 48.rh(context),
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16.rw(context),
                  right: 12.rw(context),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomText(
                        option.name,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: context.scheme.onSurface,
                      ),
                    ),
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) => onTap(option.id),
                      activeColor: context.scheme.primary,
                      checkColor: context.scheme.onPrimary,
                      side: BorderSide(color: context.scheme.outline, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.rh(context)),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- STATES ----------------

  Widget _buildLoader(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 22.rh(context),
        height: 22.rh(context),
        child: CircularProgressIndicator(
          strokeWidth: 2.4,
          color: context.scheme.primary,
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: CustomText(
        AppLabels.noDataFound.tr,
        fontSize: 13,
        color: context.textSecondary,
      ),
    );
  }

  Widget _buildError(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: CustomErrorWidget(
        subtitle: message,
        spacing: 8,
        retry: ErrorRetry(onRetry: onRetry, width: 130),
      ),
    );
  }
}

/// Button ne disabled look aape (opacity + tap block)
class _Disabled extends StatelessWidget {
  const _Disabled({required this.disabled, required this.child});

  final bool disabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: disabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: disabled ? 0.45 : 1,
        child: child,
      ),
    );
  }
}

class _FilterOption {
  const _FilterOption({required this.id, required this.name});

  final int id;
  final String name;
}
