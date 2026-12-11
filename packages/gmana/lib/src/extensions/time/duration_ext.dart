/// Formatting, arithmetic, and utility methods for [Duration].
extension DurationX on Duration {
  /// Waits for this duration.
  Future<void> get delay => Future.delayed(this);

  /// Returns the absolute hours component of the duration, from 0 to 23.
  int get hoursPart => inHours.abs() % 24;

  /// Returns the absolute days component of the duration.
  int get daysPart => inDays.abs();

  /// Returns the absolute milliseconds component of the duration, from 0 to 999.
  int get millisecondsPart => inMilliseconds.abs() % 1000;

  /// Returns the absolute microseconds component of the duration, from 0 to 999.
  int get microsecondsPart => inMicroseconds.abs() % 1000;

  /// Returns the absolute minutes component of the duration, from 0 to 59.
  int get minutesPart => inMinutes.abs() % 60;

  /// Returns the absolute seconds component of the duration, from 0 to 59.
  int get secondsPart => inSeconds.abs() % 60;

  /// Total duration in fractional days.
  double get inDaysDouble => inMicroseconds / Duration.microsecondsPerDay;

  /// Total duration in fractional hours.
  double get inHoursDouble => inMicroseconds / Duration.microsecondsPerHour;

  /// Total duration in fractional milliseconds.
  double get inMillisecondsDouble =>
      inMicroseconds / Duration.microsecondsPerMillisecond;

  /// Total duration in fractional minutes.
  double get inMinutesDouble => inMicroseconds / Duration.microsecondsPerMinute;

  /// Total duration in fractional seconds.
  double get inSecondsDouble => inMicroseconds / Duration.microsecondsPerSecond;

  /// Total duration in fractional weeks.
  double get inWeeksDouble =>
      inMicroseconds / (Duration.microsecondsPerDay * 7);

  /// Returns `true` if this duration is greater than zero.
  bool get isPositive => inMicroseconds > 0;

  /// Returns `true` if this duration is exactly zero.
  bool get isZero => inMicroseconds == 0;

  /// Returns -1 for negative, 0 for zero, and 1 for positive durations.
  int get sign => inMicroseconds.compareTo(0);

  /// Multiplies this duration by [factor].
  Duration operator *(num factor) =>
      Duration(microseconds: (inMicroseconds * factor).round());

  /// Divides this duration by [divisor].
  Duration operator /(num divisor) =>
      Duration(microseconds: (inMicroseconds / divisor).round());

  /// Rounds this duration up to the nearest positive [interval].
  ///
  /// Throws [ArgumentError] when [interval] is zero.
  Duration ceilTo(Duration interval) {
    final step = _positiveIntervalMicroseconds(interval);
    final units = _ceilDiv(inMicroseconds, step);
    return Duration(microseconds: units * step);
  }

  /// Runs [callback] after this duration.
  Future<T> delayed<T>(T Function() callback) => Future.delayed(this, callback);

  /// Rounds this duration down to the nearest positive [interval].
  ///
  /// Throws [ArgumentError] when [interval] is zero.
  Duration floorTo(Duration interval) {
    final step = _positiveIntervalMicroseconds(interval);
    final units = _floorDiv(inMicroseconds, step);
    return Duration(microseconds: units * step);
  }

  /// Returns `true` if this duration is strictly longer than [other].
  bool isLongerThan(Duration other) => this > other;

  /// Returns `true` if this duration is strictly shorter than [other].
  bool isShorterThan(Duration other) => this < other;

  /// Returns `true` if this duration is within [range] of [other].
  bool isWithin(Duration range, Duration other) =>
      (this - other).abs() <= range;

  /// Returns a 0.0-1.0 progress value relative to [total].
  ///
  /// Pass [clampResult] as false to allow values outside the 0-1 range.
  double progressOf(Duration total, {bool clampResult = true}) {
    if (total.isZero) return 0.0;
    final ratio = inMicroseconds / total.inMicroseconds;
    return clampResult ? ratio.clamp(0.0, 1.0) : ratio;
  }

  /// Remaining duration when this duration is elapsed within [total].
  Duration remainingIn(Duration total) => total - this;

  /// Rounds this duration to the nearest positive [interval].
  ///
  /// Throws [ArgumentError] when [interval] is zero.
  Duration roundTo(Duration interval) {
    final step = _positiveIntervalMicroseconds(interval);
    final units = (inMicroseconds / step).round();
    return Duration(microseconds: units * step);
  }

  /// Converts this duration to a frame count at [fps].
  int toFrames(double fps) => (inMilliseconds * fps / 1000).round();

  /// Reconstructs a duration from [frames] at [fps].
  static Duration fromFrames(int frames, double fps) =>
      Duration(milliseconds: (frames / fps * 1000).round());
}

int _positiveIntervalMicroseconds(Duration interval) {
  final step = interval.inMicroseconds.abs();
  if (step == 0) {
    throw ArgumentError.value(interval, 'interval', 'must not be zero');
  }
  return step;
}

int _floorDiv(int value, int divisor) {
  final truncated = value ~/ divisor;
  return value >= 0 || value % divisor == 0 ? truncated : truncated - 1;
}

int _ceilDiv(int value, int divisor) => -_floorDiv(-value, divisor);
