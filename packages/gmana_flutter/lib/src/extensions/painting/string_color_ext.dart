// String -> Color extension.
// ignore_for_file: public_member_api_docs

import 'dart:ui';

import 'color_math.dart';
import 'color_ext.dart';

extension StringColorX on String {
  /// Parses `#RGB`, `#RRGGBB`, or `#AARRGGBB` (hash optional), or returns
  /// `null` for anything else.
  Color? toColorOrNull() => ColorMath.tryParseHex(this);

  /// Converts a hex string like `#F50`, `#FF5500`, or `CCFF5500` to a [Color].
  ///
  /// Throws [FormatException] where [toColorOrNull] returns `null`.
  Color toColor() {
    final color = toColorOrNull();
    if (color == null) {
      throw FormatException(
        'Expected #RGB, #RRGGBB, or #AARRGGBB color text.',
        this,
      );
    }

    return color;
  }

  /// Converts a hex string to a [Color] with the specified opacity.
  Color toColorWithOpacity(double opacity) =>
      toColor().withAlphaOpacity(opacity);
}
