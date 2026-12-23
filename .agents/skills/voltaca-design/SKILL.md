---
name: voltaca-design
description: Responsive design system, theme tokens, number/spacing extensions, and reusable custom widgets for the Voltaca Flutter app. Use whenever building, editing, or reviewing screens, cards, dialogs, bottom sheets, or UI components in this project.
---

# Voltaca Responsive Design & UI System

Follow these conventions for every screen, widget, dialog, and bottom sheet in Voltaca so layouts stay consistent, responsive across phone/tablet sizes, localized (English & Gujarati), and theme-aware.

---

## 1. Responsive Sizing (`lib/utils/extensions/responsive_size.dart`)

Device class is determined by `MediaQuery.sizeOf(context).shortestSide` (orientation-proof):

| `DeviceType` | `shortestSide` | `.rh` / `.rw` | `.rs` (banners/images) | `.rf` (fonts) |
| --- | --- | --- | --- | --- |
| `smallPhone` | `< 360` | `0.9x` | `0.9x` | `0.75x` |
| `largePhone` | `360 – 599` | `1.0x` | `1.0x` | `1.0x` |
| `tablet` | `600 – 899` | `1.3x` | `1.5x` | `1.2x` |
| `largeTablet` | `>= 900` | `1.5x` | `2.5x` | `1.3x` |

**Rules:**
- Scale heights/vertical paddings with `.rh(context)`.
- Scale widths/horizontal paddings with `.rw(context)`.
- Scale font sizes with `.rf(context)`.
- Reserve `.rs(context)` only for large banners or hero images.
- Use `ResponsiveHelper.isSmallPhone(c)`, `isPhone(c)`, `isTablet(c)`, `isLargeTablet(c)`, `isLandscape(c)` for layout branching.

## 2. Spacing & Number Extensions (`lib/utils/extensions/sized_box_extension.dart`)

```dart
12.rhSizedBox(context)                        // SizedBox(height: 12.rh(context))
8.rwSizedBox(context)                         // SizedBox(width: 8.rw(context))
amount.formatAmount()                         // Strips trailing zeros (max 2 decimals)
amount.formatIndianCompact(symbol: '₹')       // 1Cr, 1.5L, 12.5K (use in reports & charts)
```

**Rules:**
- Prefer `12.rhSizedBox(context)` and `8.rwSizedBox(context)` over raw `SizedBox(height: 12)`.
- Use `formatIndianCompact(symbol: currencySymbol)` for large report/KPI/chart-axis amounts to prevent overflow (`Cr`, `L`, `K`).
- Use `formatAmount()` for exact line-item prices, discounts, tax rates, and quantities.

---

## 3. Theme & Color Tokens

Never hardcode colors for backgrounds, text, borders, or status pills. Always read from `ThemeContext` (`lib/core/theme/theme_context.dart`), backed by `AppPalette` (`lib/core/theme/app_palette.dart`):

| Token | Purpose | Light (`AppPalette`) | Dark (`AppPalette`) |
| --- | --- | --- | --- |
| `context.primary` | Brand primary / active accents | `#4338CA` | Theme primary |
| `context.secondary` / `context.tertiary` | Secondary / gradient stops | `#312E81` / `#4338CA` | Theme colors |
| `context.onPrimary` | Text/icons on primary | White | White |
| `context.bg` / `context.scaffold` | Screen scaffold background | `#F6F7FF` | `#0B0D17` |
| `context.card` / `context.surface` | Cards, sheets, surfaces | `#FFFFFF` | `#151826` |
| `context.border` / `context.outline` | Card & input borders | `#E2E8F0` | `#262B40` |
| `context.textPrimary` | Primary headings/titles | `#000000` | `#FFFFFF` |
| `context.textSecondary` | Subtitles / body text | `#374151` | `#E2E8F0` |
| `context.textHint` | Hints / muted labels | `#64748B` | `#94A3B8` |
| `context.success` / `context.successBg` | Positive / completed / discount | `#047857` | Theme container |
| `context.warning` / `context.warningBg` | Warning / pending | `#92400E` | Theme container |
| `context.error` / `context.errorBg` | Destructive / error / tax tag | `#B91C1C` | Theme container |
| `context.info` / `context.infoBg` | Info states | `#0369A1` | Theme container |
| `context.isDark` | Brightness check | `false` | `true` |

**Gradients:**
- `context.heroGradientBg`: `[#1E1B4B, #312E81, #4338CA]` (hero summary cards on reports).
- `context.gradientButtonBg`: `[colors.primary, colors.tertiary]`.
- `context.linearProgressBarGradient`: `[colors.primary, colors.tertiary]`.

**Default Theme:** Light (`ThemeMode.light` in `lib/app.dart`).

---

## 4. Core Reusable Widgets (`lib/commons/widgets/`)

Always reuse these widgets instead of raw Material equivalents:

| Widget | File | Notes |
| --- | --- | --- |
| `AppScaffold` | `app_scaffold.dart` | Screen shell with safe area, background color, `bottomNavigation`, and overlay style. |
| `CustomAppBar` | `custom_appbar.dart` | Supports `String` or `Widget` `title`, `roundedAppBar`, `usePrimaryColor`, `centerTitle`, `onTapBackButton`. |
| `CustomText` | `custom_text_widget.dart` | Default text widget. Supports `CustomText(...)`, `CustomText.rich(...)`, `CustomText.marquee(...)`, `showLineThrough`, `showUnderline`, `maxLines`, `overflow`. |
| `CustomButton` | `custom_button.dart` | Variants: `CustomButton.filled`, `.tonal`, `.outline`, `.ghost`. Sizes: `AppButtonSize.small`, `.medium`, `.large`. Built-in `isLoading`, `stretch`, haptic feedback. |
| `CustomTextField` | `custom_textformfiled_widget.dart` | Label-above, required `*`, shake validation, `isDropdown`, `isPassword`, `allowOnlySingleDecimalPoint`, `borderRadius`, `height`. |
| `CustomImage` | `custom_images_widget.dart` | Unified SVG / asset / cached network image loader. |
| `showCustomBottomSheet` | `custom_bottom_sheet.dart` | Standard modal sheet with drag handle, title, `maxHeightRatio`, `loadingListenable`, `isFixedAction`, keyboard inset handling. |
| `showCustomDialog` | `custom_dialog.dart` | Standard confirmation/alert modal dialog. |
| `CustomErrorWidget` | `custom_error_widget.dart` | Error/empty state with `errorType`, `title`, `image`, and `ErrorRetry`. |
| `context.showSnack(...)` / `context.snackbar(...)` | `app_snackbar.dart` | Standard toast/snackbar with `AppSnackType.success` / `error`. |
| `FilterIcon` | `filter_icon.dart` | Standard filter button icon. |
| `ThemeToggleWidget` | `theme_toggle_widget.dart` | Theme switcher control. |

---

## 5. Layout & Interaction Patterns

### Cards
```dart
Container(
  padding: EdgeInsets.all(14.rw(context)),
  decoration: BoxDecoration(
    color: context.card,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: context.border.withValues(alpha: context.isDark ? 0.30 : 0.60),
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: context.isDark ? 0.20 : 0.03),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ],
  ),
  child: ...,
)
```

### Full-Screen Scrollable Body
Always wrap short/form `SingleChildScrollView` screens in `SizedBox.expand` with `AlwaysScrollableScrollPhysics()` so the entire screen height is draggable and bounces smoothly:

```dart
body: SizedBox.expand(
  child: SingleChildScrollView(
    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    padding: EdgeInsets.fromLTRB(14.rw(context), 12.rh(context), 14.rw(context), 20.rh(context)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [...],
    ),
  ),
),
```

### Preventing Overflow
- Wrap inline metadata pairs (e.g., Discount + Tax tags) in `Wrap(spacing: 10.rw(context), runSpacing: 2.rh(context))`.
- Wrap hero numeric values and gauge percentages in `Padding` + `FittedBox(fit: BoxFit.scaleDown)`.
- Cap circular progress ring percentages at `999%+` when `> 999`.
- Use `maxLines` with `TextOverflow.ellipsis` on card titles and subtitles.

### Localization (English & Gujarati)
- Never hardcode user-visible strings.
- Add keys to `lib/core/constants/app_labels.dart` and translations to both `assets/language/en.json` and `assets/language/gu.json`.
- Render text via `AppLabels.someKey.tr`.

### Loading / Skeletons
- Use `skeletonizer` with neutral grey shades (`Color(0xFFE2E8F0)` light / `Color(0xFF30363D)` dark) so loading cards stay clean and never flash dark blocks in light theme.

### Code Style
- Follow `very_good_analysis` (trailing commas, `const` constructors, clean widget trees).
- Keep shared UI components reusable across features (e.g., `QuotationProductCard`, `ChargesAndTaxSection`, `ProductLineTotalStrip`).
