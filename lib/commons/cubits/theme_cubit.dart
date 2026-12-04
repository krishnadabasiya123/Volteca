import 'package:flutter/material.dart';
import 'package:voltaca/core/app/all_import_files.dart';

/// Theme management built on Flutter's native [ThemeMode] so the framework
/// drives the light/dark/system switch directly via `MaterialApp.themeMode`.
/// Selection is persisted through [HiveUtils].
///
/// Wire-up:
///   MaterialApp(
///     theme: ...,            // light ThemeData
///     darkTheme: ...,        // dark ThemeData
///     themeMode: `context.watch<ThemeCubit>().state`,
///   )
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(_initialMode());

  static ThemeMode _initialMode() {
    return switch (HiveUtils.instance.getCurrentTheme()) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  /// Sets an explicit mode and persists it. No-op if unchanged.
  Future<void> changeTheme(ThemeMode mode) async {
    if (state == mode) return;
    await HiveUtils.instance.setCurrentTheme(mode);
    emit(mode);
  }

  /// Cycles system → light → dark → system.
  Future<void> toggleTheme() {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    return changeTheme(next);
  }

  /// Whether dark is *effectively* active right now. When the mode is
  /// [ThemeMode.system] this reflects the current platform brightness.
  ///
  /// Note: this is a point-in-time read. The cubit does not re-emit on OS
  /// brightness changes — if you need the UI to react to that while in system
  /// mode, also listen to `MediaQuery.platformBrightnessOf(context)`.
  bool get isDarkMode {
    if (state == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    }
    return state == ThemeMode.dark;
  }
}
