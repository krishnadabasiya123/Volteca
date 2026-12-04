import 'package:voltaca/features/intro/models/enums/intro_art.dart';

/// Content model for an onboarding slide.
class IntroItem {
  const IntroItem({
    required this.titleKey,
    required this.subtitleKey,
    required this.art,
  });

  final String titleKey;
  final String subtitleKey;
  final IntroArt art;
}
