/// Core extensions on [int] adding digits access and iterative range utilities.
extension IntX on int {
  /// Number of decimal digits (ignores sign). Safe against integer overflows.
  int get digitCount {
    if (this == 0) return 1;
    final str = toString();
    return str.startsWith('-') ? str.length - 1 : str.length;
  }

  /// Individual digits, most-significant first. Optimized mathematically.
  /// ```dart
  /// 1234.digits; // [1, 2, 3, 4]
  /// ```
  List<int> get digits {
    if (this == 0) return [0];
    if (this == -9223372036854775808) {
      return [9, 2, 2, 3, 3, 7, 2, 0, 3, 6, 8, 5, 4, 7, 7, 5, 8, 0, 8];
    }

    final result = <int>[];
    var value = abs();
    while (value > 0) {
      result.add(value % 10);
      value ~/= 10;
    }
    return result.reversed.toList();
  }

  /// Returns true if this value is negative.
  bool get isNegative => this < 0;

  /// Returns true if this value is positive.
  bool get isPositive => this > 0;

  /// Returns true if this value is zero.
  bool get isZero => this == 0;

  /// Returns this value clamped to zero or above.
  int get nonNegative => this < 0 ? 0 : this;

  /// Returns this value clamped to zero or below.
  int get nonPositive => this > 0 ? 0 : this;

  /// Executes [action] exactly `this` times. Equivalent to a `for` loop.
  /// ```dart
  /// 3.times(() => print('hi')); // hi hi hi
  /// ```
  void times(void Function() action) {
    if (this <= 0) return;
    for (var i = 0; i < this; i++) {
      action();
    }
  }

  /// Executes [action] with the current zero-based index exactly `this` times.
  /// ```dart
  /// 3.timesIndexed((i) => print(i)); // 0 1 2
  /// ```
  void timesIndexed(void Function(int index) action) {
    if (this <= 0) return;
    for (var i = 0; i < this; i++) {
      action(i);
    }
  }

  /// Inclusive range as a lazy iterable. Handles both ascending and descending ranges.
  /// ```dart
  /// 1.to(5); // (1, 2, 3, 4, 5)
  /// 5.to(1); // (5, 4, 3, 2, 1)
  /// ```
  Iterable<int> to(int end, {int step = 1}) sync* {
    if (step <= 0) {
      throw ArgumentError.value(step, 'step', 'must be positive');
    }

    if (this <= end) {
      for (var i = this; i <= end; i += step) {
        yield i;
      }
    } else {
      for (var i = this; i >= end; i -= step) {
        yield i;
      }
    }
  }

  /// Returns true if this value is evenly divisible by [divisor].
  bool isDivisibleBy(int divisor) {
    if (divisor == 0) {
      throw ArgumentError.value(divisor, 'divisor', 'must not be zero');
    }
    return this % divisor == 0;
  }

  /// Returns true if this value is a multiple of [factor].
  bool isMultipleOf(int factor) => isDivisibleBy(factor);

  /// Returns true if this value is between [min] and [max] inclusively.
  bool isBetween(int min, int max) => this >= min && this <= max;

  /// Whether this value is a prime number.
  ///
  /// ```dart
  /// 97.isPrime; // true
  /// ```
  bool get isPrime {
    if (this < 2) return false;
    if (this == 2) return true;
    if (isEven) return false;
    for (var i = 3; i * i <= this; i += 2) {
      if (this % i == 0) return false;
    }
    return true;
  }

  /// Whether this value is an exact power of two.
  bool get isPowerOfTwo => this > 0 && (this & (this - 1)) == 0;

  /// Least common multiple of this value and [other].
  ///
  /// Complements the built-in [int.gcd].
  ///
  /// ```dart
  /// 4.lcm(6); // 12
  /// ```
  int lcm(int other) {
    if (this == 0 || other == 0) return 0;
    return (this ~/ gcd(other)).abs() * other.abs();
  }

  /// Factorial of this value.
  ///
  /// Throws when negative. Values above 20 overflow a 64-bit int, so they
  /// are rejected rather than returning silently wrong results.
  int get factorial {
    if (this < 0) {
      throw ArgumentError.value(this, 'this', 'must not be negative');
    }
    if (this > 20) {
      throw ArgumentError.value(this, 'this', 'must not exceed 20 (overflows)');
    }

    var result = 1;
    for (var i = 2; i <= this; i++) {
      result *= i;
    }
    return result;
  }

  /// Returns this value constrained to the inclusive range [[min], [max]].
  int clampInt(int min, int max) {
    if (max < min) {
      throw ArgumentError.value(
        max,
        'max',
        'must be greater than or equal to min',
      );
    }
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }

  bool get isPerfect {
    if (this < 2) return false;
    var sum = 1;
    for (var i = 2; i * i <= this; i++) {
      if (this % i == 0) {
        sum += i;
        if (i != this ~/ i) sum += this ~/ i;
      }
    }
    return sum == this;
  }

  // Duration helpers — makes code read like prose
  Duration get microseconds => Duration(microseconds: this);
  Duration get milliseconds => Duration(milliseconds: this);
  Duration get seconds => Duration(seconds: this);
  Duration get minutes => Duration(minutes: this);
  Duration get hours => Duration(hours: this);
  Duration get days => Duration(days: this);

  // Iteration helpers
  List<int> get range => List.generate(this, (i) => i); // [0..n)

  // Formatting
  String padded(int width) => toString().padLeft(width, '0');
  String get binary => toRadixString(2);
  String get hex => '0x${toRadixString(16).toUpperCase()}';
}
