import 'dart:math';

/// Shared mathematical, formatting, and conversion extensions on [num].
extension NumX on num {
  /// Converts Celsius to Fahrenheit.
  double get celsiusToFahrenheit => toDouble() * 9 / 5 + 32;

  /// Converts Celsius to Kelvin.
  double get celsiusToKelvin => toDouble() + 273.15;

  /// Converts Fahrenheit to Celsius.
  double get fahrenheitToCelsius => (toDouble() - 32) * 5 / 9;

  /// Converts Fahrenheit to Kelvin.
  double get fahrenheitToKelvin => fahrenheitToCelsius.celsiusToKelvin;

  /// Converts Kelvin to Celsius.
  double get kelvinToCelsius => toDouble() - 273.15;

  /// Converts Kelvin to Fahrenheit.
  double get kelvinToFahrenheit => kelvinToCelsius.celsiusToFahrenheit;

  /// Checks if the number is a whole number (has no fractional part).
  bool get isWholeNumber => this % 1 == 0;

  /// Returns true if this value is zero.
  bool get isZero => this == 0;

  /// Returns true if this value is not zero.
  bool get isNotZero => this != 0;

  /// Whether this value is greater than zero.
  bool get isPositive => this > 0;

  /// Returns this value multiplied by itself.
  num get squared => this * this;

  /// Returns this value multiplied by itself twice.
  num get cubed => this * this * this;

  /// Returns `1 / this`.
  double get reciprocal {
    if (this == 0) {
      throw ArgumentError.value(this, 'this', 'must not be zero');
    }
    return 1 / toDouble();
  }

  /// Checks if the number is between [min] and [max] inclusively.
  bool isBetween(num min, num max) => this >= min && this <= max;

  /// Checks if the number is within [tolerance] of [other].
  bool isCloseTo(num other, {num tolerance = 1e-10}) {
    if (tolerance < 0) {
      throw ArgumentError.value(tolerance, 'tolerance', 'must not be negative');
    }
    return (this - other).abs() <= tolerance;
  }

  /// Linear interpolation between [a] and [b] where `this` is `t in [0, 1]`.
  /// ```dart
  /// 0.25.lerp(0, 100); // 25.0
  /// ```
  double lerp(num a, num b) => (a + (b - a) * toDouble()).toDouble();

  /// Returns this value as a percentage of [total].
  ///
  /// Throws [ArgumentError] when [total] is zero, unless [ifZero] is given.
  double percentageOf(num total, {double? ifZero}) {
    if (total == 0) {
      if (ifZero != null) return ifZero;
      throw ArgumentError.value(total, 'total', 'must not be zero');
    }
    return (toDouble() / total) * 100;
  }

  /// Maps this value from `[fromMin, fromMax]` into `[toMin, toMax]`.
  ///
  /// With [clamp] the result is kept inside `[toMin, toMax]`. Throws
  /// [ArgumentError] when the source range is empty, unless [ifEmptyRange]
  /// is given.
  ///
  /// ```dart
  /// 5.normalized(0, 10);                       // 0.5
  /// 15.normalized(0, 10, clamp: true);         // 1.0
  /// 3.normalized(2, 2, ifEmptyRange: 0);       // 0.0
  /// ```
  double normalized(
    num fromMin,
    num fromMax, {
    num toMin = 0.0,
    num toMax = 1.0,
    bool clamp = false,
    double? ifEmptyRange,
  }) {
    final range = fromMax - fromMin;
    if (range == 0) {
      if (ifEmptyRange != null) return ifEmptyRange;
      throw ArgumentError(
        'Source range cannot be zero (fromMin == fromMax == $fromMin)',
      );
    }
    final value =
        ((toMax - toMin) * ((toDouble() - fromMin) / range) + toMin).toDouble();
    if (!clamp) return value;
    return value.clamp(
      min(toMin, toMax).toDouble(),
      max(toMin, toMax).toDouble(),
    );
  }

  // --- Rounding and Multiples ---

  /// Rounds to [places] decimal places.
  /// ```dart
  /// 3.14159.roundTo(2); // 3.14
  /// ```
  double roundTo(int places) {
    if (places < 0) {
      throw ArgumentError.value(places, 'places', 'must not be negative');
    }
    final factor = pow(10, places);
    return (toDouble() * factor).round() / factor;
  }

  /// Ceil to the nearest [multiple].
  num ceilToMultiple(num multiple) {
    _checkNonZeroMultiple(multiple);
    return (this / multiple).ceil() * multiple;
  }

  /// Floor to the nearest [multiple].
  num floorToMultiple(num multiple) {
    _checkNonZeroMultiple(multiple);
    return (this / multiple).floor() * multiple;
  }

  /// Rounds to the nearest [multiple].
  num roundToMultiple(num multiple) {
    _checkNonZeroMultiple(multiple);
    return (this / multiple).round() * multiple;
  }

  // --- Angles and powers ---

  /// Interprets this value as degrees and converts it to radians.
  double toRadians() => toDouble() * pi / 180;

  /// Interprets this value as radians and converts it to degrees.
  double toDegrees() => toDouble() * 180 / pi;

  /// Raises this value to [exponent].
  ///
  /// ```dart
  /// 2.raisedTo(10); // 1024.0
  /// ```
  double raisedTo(num exponent) => pow(this, exponent).toDouble();

  /// Square root of this value. Throws if negative.
  double get squareRoot {
    if (this < 0) {
      throw ArgumentError.value(this, 'this', 'must not be negative');
    }
    return sqrt(this);
  }

  /// Returns this value, or [fallback] when it is not finite (NaN or infinite).
  ///
  /// ```dart
  /// (0 / 0).orFinite(); // 0.0
  /// ```
  num orFinite([num fallback = 0]) => toDouble().isFinite ? this : fallback;
}

/// Internal safety check for multiple-based calculations.
void _checkNonZeroMultiple(num multiple) {
  if (multiple == 0) {
    throw ArgumentError.value(multiple, 'multiple', 'must not be zero');
  }
}

/// Extensions for nullable [num] values providing safe defaults.
/// Covers both [int?] and [double?] due to Dart's type hierarchy.
extension NumNullableX on num? {
  /// Checks if the value is null or negative.
  bool get isNullOrNegative => this == null || this! < 0;

  /// Checks if the value is null, infinite, or `NaN`.
  bool get isNullOrNotFinite => this == null || !this!.isFinite;

  /// Checks if the value is null or positive.
  bool get isNullOrPositive => this == null || this! > 0;

  /// Checks if the value is null or zero.
  bool get isNullOrZero => this == null || this == 0;

  /// Returns the value if it is finite, otherwise null.
  num? get finiteOrNull => this != null && this!.isFinite ? this : null;

  /// Returns the value if it is not zero, otherwise null.
  num? get nonZeroOrNull => this == 0 ? null : this;

  /// Returns the string representation or an empty string if null.
  String get orEmptyString => this?.toString() ?? '';

  /// Returns the value or `0` if null.
  num get orZero => this ?? 0;

  /// Returns the value or [fallback] if null, infinite, or `NaN`.
  num orDefaultIfNotFinite(num fallback) =>
      isNullOrNotFinite ? fallback : this!;

  /// Returns the value or [fallback] if null or zero.
  num orDefaultIfZero(num fallback) => isNullOrZero ? fallback : this!;
}
