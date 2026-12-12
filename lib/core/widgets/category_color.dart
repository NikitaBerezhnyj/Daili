import 'package:flutter/material.dart';

final _categorySchemes = <(Color, Brightness), ColorScheme>{};

// Category colors are user data; deriving a scheme from each keeps them in tune with light and dark themes.
ColorScheme categoryScheme(BuildContext context, Color seed) {
  final brightness = Theme.of(context).brightness;
  return _categorySchemes.putIfAbsent((
    seed,
    brightness,
  ), () => ColorScheme.fromSeed(seedColor: seed, brightness: brightness));
}

Color stripeColor(BuildContext context, Color? category) => category == null
    ? Theme.of(context).colorScheme.outline
    : categoryScheme(context, category).primary;
