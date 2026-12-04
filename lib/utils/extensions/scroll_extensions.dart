import 'package:flutter/widgets.dart';

extension ScrollEndListen on ScrollController {
  bool get isEndReached => offset >= position.maxScrollExtent;

  void addEndListener(VoidCallback onEndReached, {double threshold = 0.0}) {
    addListener(() {
      final maxScroll = position.maxScrollExtent - threshold;
      if (offset >= maxScroll && !position.outOfRange) {
        onEndReached();
      }
    });
  }
}
