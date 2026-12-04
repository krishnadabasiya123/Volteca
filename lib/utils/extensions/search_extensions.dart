import 'dart:async';

import 'package:flutter/widgets.dart';

extension DebouncedSearchListener on TextEditingController {
  static final Map<TextEditingController, Timer> _timers = {};

  /// Debounced listener — user typing rukne ke [duration] baad callback fire hoga.
  ///
  /// - Cursor/selection changes ignore honge (sirf text change pe timer chalega)
  /// - Duplicate search skip hogi (same query pe dobara callback nahi)
  /// - dispose() mein [removeDebouncedListener] call karna zaroori hai
  void addDebouncedListener(
    ValueChanged<String> onChanged, {
    Duration duration = const Duration(milliseconds: 800),
  }) {
    var previousText = text; // current text se start — prefilled controller safe
    var lastFiredText = text; // last query jispe callback fire hua

    addListener(() {
      // Sirf actual text change pe react karo (cursor move / selection ignore)
      if (previousText == text) return;
      previousText = text;

      _timers[this]?.cancel(); // purana timer cancel — yahi debounce hai
      _timers[this] = Timer(duration, () {
        // Fire hone tak agar text wapas last searched query pe aa gaya, skip
        if (lastFiredText == text) return;
        lastFiredText = text;
        onChanged(text);
      });
    });
  }

  /// Pending timer cancel + cleanup. dispose() mein controller.dispose() se pehle call karo.
  void removeDebouncedListener() {
    _timers[this]?.cancel();
    _timers.remove(this);
  }
}
