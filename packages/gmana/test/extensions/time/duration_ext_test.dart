import 'package:gmana/extensions.dart';
import 'package:test/test.dart';

void main() {
  group('DurationX Extension', () {
    group('Formatting', () {
      test('toClockString without leading padding', () {
        expect(
          const Duration(
            hours: 1,
            minutes: 2,
            seconds: 34,
          ).toClockString(padLeading: false),
          '1:02:34',
        );
        expect(
          const Duration(
            minutes: 2,
            seconds: 5,
          ).toClockString(padLeading: false),
          '2:05',
        );
        expect(
          const Duration(
            minutes: 65,
            seconds: 5,
          ).toClockString(padLeading: false),
          '1:05:05',
        );
        expect(
          const Duration(
            minutes: -2,
            seconds: -5,
          ).toClockString(padLeading: false),
          '-2:05',
        );
      });

      test('toClockString pads every field', () {
        expect(
          const Duration(hours: 1, minutes: 2, seconds: 34).toClockString(),
          '01:02:34',
        );
        expect(const Duration(minutes: 2, seconds: 5).toClockString(), '02:05');
        expect(
          const Duration(minutes: -2, seconds: -5).toClockString(),
          '-02:05',
        );
        expect(
          const Duration(hours: 10, minutes: 0, seconds: 0).toClockString(),
          '10:00:00',
        );
      });

      test('toCompactString with three units', () {
        expect(
          const Duration(
            hours: 1,
            minutes: 2,
            seconds: 34,
          ).toCompactString(maxUnits: 3),
          '1h 2m 34s',
        );
        expect(
          const Duration(minutes: 2, seconds: 34).toCompactString(maxUnits: 3),
          '2m 34s',
        );
        expect(
          const Duration(
            hours: 1,
          ).toCompactString(maxUnits: 3, includeSeconds: false),
          '1h',
        );
        expect(const Duration().toCompactString(maxUnits: 3), '0s');
        expect(
          const Duration().toCompactString(maxUnits: 3, includeSeconds: false),
          '0m',
        );
        expect(const Duration(minutes: -5).toCompactString(maxUnits: 3), '-5m');
      });

      test('toNaturalString with three units', () {
        expect(
          const Duration(
            hours: 1,
            minutes: 2,
            seconds: 34,
          ).toNaturalString(maxUnits: 3),
          '1 hour 2 minutes 34 seconds',
        );
        expect(
          const Duration(
            hours: 2,
            minutes: 1,
            seconds: 1,
          ).toNaturalString(maxUnits: 3),
          '2 hours 1 minute 1 second',
        );
        expect(const Duration().toNaturalString(maxUnits: 3), '0 seconds');
        expect(
          const Duration().toNaturalString(maxUnits: 3, includeSeconds: false),
          '0 minutes',
        );
        expect(
          const Duration(minutes: -5).toNaturalString(maxUnits: 3),
          '-5 minutes',
        );
      });

      test('toRelativeString formats correctly depending on distance', () {
        expect(const Duration(seconds: 5).toRelativeString(), 'just now');
        expect(const Duration(seconds: 15).toRelativeString(), 'in 15 seconds');
        expect(const Duration(minutes: -5).toRelativeString(), '5 minutes ago');
        expect(
          const Duration(hours: 1, minutes: 10).toRelativeString(),
          'in 1 hour',
        );
        expect(const Duration(hours: 2).toRelativeString(), 'in 2 hours');
        expect(const Duration(days: -1).toRelativeString(), '1 day ago');
        expect(const Duration(days: 35).toRelativeString(), 'in 1 month');
        expect(const Duration(days: -365).toRelativeString(), '1 year ago');
      });
    });

    group('Arithmetic helpers', () {
      test('multiplication operator works', () {
        expect(
          const Duration(minutes: 1) * 2.5,
          const Duration(minutes: 2, seconds: 30),
        );
        expect(const Duration(minutes: 2) * 3, const Duration(minutes: 6));
      });

      test('division operator works', () {
        expect(
          const Duration(minutes: 5) / 2,
          const Duration(minutes: 2, seconds: 30),
        );
        expect(const Duration(hours: 1) / 3, const Duration(minutes: 20));
      });

      test('predicates isNegative, isZero, isPositive', () {
        expect(const Duration(minutes: -1).isNegative, isTrue);
        expect(const Duration().isZero, isTrue);
        expect(const Duration(seconds: 1).isPositive, isTrue);

        expect(const Duration().isNegative, isFalse);
        expect(const Duration(seconds: 1).isZero, isFalse);
        expect(const Duration(minutes: -1).isPositive, isFalse);
      });

      test('clamp keeps duration within bounds', () {
        const min = Duration(minutes: 1);
        const max = Duration(hours: 1);

        expect(const Duration(seconds: 30).coerceIn(min, max), min);
        expect(const Duration(hours: 2).coerceIn(min, max), max);
        expect(
          const Duration(minutes: 30).coerceIn(min, max),
          const Duration(minutes: 30),
        );
      });
    });

    group('Component accessors', () {
      test('parts accessors return correct values', () {
        const d = Duration(
          days: 3,
          hours: 2,
          minutes: 15,
          seconds: 30,
          milliseconds: 500,
          microseconds: 250,
        );
        expect(d.daysPart, 3);
        expect(d.hoursPart, 2);
        expect(d.minutesPart, 15);
        expect(d.secondsPart, 30);
        expect(d.millisecondsPart, 500);
        expect(d.microsecondsPart, 250);

        const neg = Duration(
          days: -3,
          hours: -2,
          minutes: -15,
          seconds: -30,
          milliseconds: -500,
          microseconds: -250,
        );
        expect(neg.daysPart, 3);
        expect(neg.hoursPart, 2);
        expect(neg.minutesPart, 15);
        expect(neg.secondsPart, 30);
        expect(neg.millisecondsPart, 500);
        expect(neg.microsecondsPart, 250);
      });

      test('total accessors return correct float values', () {
        const d = Duration(hours: 1, minutes: 30);
        expect(d.inMinutesDouble, 90.0);
        expect(d.inHoursDouble, 1.5);
        expect(const Duration(hours: 36).inDaysDouble, 1.5);
      });
    });

    group('Predicates', () {
      test('isLongerThan and isShorterThan', () {
        const d1 = Duration(minutes: 5);
        const d2 = Duration(minutes: 10);

        expect(d2.isLongerThan(d1), isTrue);
        expect(d1.isShorterThan(d2), isTrue);
        expect(d1.isLongerThan(d2), isFalse);
        expect(d2.isShorterThan(d1), isFalse);
        expect(d1.isLongerThan(d1), isFalse); // Strict
      });

      test('isWithin check range difference', () {
        const base = Duration(minutes: 10);
        const range = Duration(minutes: 2);

        expect(const Duration(minutes: 11).isWithin(range, base), isTrue);
        expect(const Duration(minutes: 8).isWithin(range, base), isTrue);
        expect(const Duration(minutes: 7).isWithin(range, base), isFalse);
        expect(const Duration(minutes: 13).isWithin(range, base), isFalse);
      });

      test('ComparableX range checks apply to Duration', () {
        const min = Duration(minutes: 1);
        const max = Duration(minutes: 5);

        expect(const Duration(minutes: 1).isInRange(min, max), isTrue);
        expect(const Duration(minutes: 5).isInRange(min, max), isTrue);
        expect(
          const Duration(minutes: 1).isInRangeExclusive(min, max),
          isFalse,
        );
        expect(const Duration(minutes: 3).isInRangeExclusive(min, max), isTrue);
        expect(
          () => const Duration(minutes: 3).coerceIn(max, min),
          throwsArgumentError,
        );
      });

      test('coerce and sign helpers', () {
        expect(
          const Duration(minutes: 3).coerceAtMost(const Duration(minutes: 5)),
          const Duration(minutes: 3),
        );
        expect(
          const Duration(minutes: 3).coerceAtLeast(const Duration(minutes: 5)),
          const Duration(minutes: 5),
        );
        expect(const Duration(minutes: -1).sign, -1);
        expect(Duration.zero.sign, 0);
        expect(const Duration(minutes: 1).sign, 1);
      });
    });

    group('Progress / percentage', () {
      test('progressOf calculates correct ratio', () {
        const total = Duration(hours: 1);
        expect(const Duration(minutes: 30).progressOf(total), 0.5);
        expect(const Duration(hours: 2).progressOf(total), 1.0); // Clamped
        expect(
          const Duration(hours: 2).progressOf(total, clampResult: false),
          2.0,
        ); // Not clamped
        expect(
          const Duration().progressOf(const Duration()),
          0.0,
        ); // zero total handles
      });

      test('remainingIn calculates correct remaining duration', () {
        const total = Duration(hours: 1);
        expect(
          const Duration(minutes: 15).remainingIn(total),
          const Duration(minutes: 45),
        );
        expect(
          const Duration(minutes: 75).remainingIn(total),
          const Duration(minutes: -15),
        );
      });
    });

    group('Rounding / truncating', () {
      test('roundTo(1.seconds) rounds to nearest second', () {
        expect(
          const Duration(milliseconds: 1499).roundTo(1.seconds),
          const Duration(seconds: 1),
        );
        expect(
          const Duration(milliseconds: 1500).roundTo(1.seconds),
          const Duration(seconds: 2),
        );
      });

      test('roundTo(1.minutes) rounds to nearest minute', () {
        expect(
          const Duration(seconds: 29).roundTo(1.minutes),
          const Duration(minutes: 0),
        );
        expect(
          const Duration(seconds: 30).roundTo(1.minutes),
          const Duration(minutes: 1),
        );
      });

      test('floorTo(1.minutes) floors consistently', () {
        expect(
          const Duration(minutes: 1, seconds: 59).floorTo(1.minutes),
          const Duration(minutes: 1),
        );
      });

      test('ceilTo(1.minutes) ceils consistently', () {
        expect(
          const Duration(minutes: 1, seconds: 1).ceilTo(1.minutes),
          const Duration(minutes: 2),
        );
        expect(
          const Duration(minutes: 1, seconds: 0).ceilTo(1.minutes),
          const Duration(minutes: 1),
        );
      });

      test('roundTo rounds to any interval', () {
        expect(
          const Duration(
            minutes: 7,
            seconds: 31,
          ).roundTo(const Duration(minutes: 5)),
          const Duration(minutes: 10),
        );
        expect(
          const Duration(
            minutes: 7,
            seconds: 29,
          ).roundTo(const Duration(minutes: 5)),
          const Duration(minutes: 5),
        );
        expect(
          const Duration(seconds: -74).roundTo(const Duration(seconds: 30)),
          const Duration(seconds: -60),
        );
      });

      test('floorTo and ceilTo round to any interval', () {
        const interval = Duration(minutes: 5);

        expect(
          const Duration(minutes: 7, seconds: 31).floorTo(interval),
          const Duration(minutes: 5),
        );
        expect(
          const Duration(minutes: 7, seconds: 31).ceilTo(interval),
          const Duration(minutes: 10),
        );
        expect(
          const Duration(seconds: -61).floorTo(const Duration(minutes: 1)),
          const Duration(minutes: -2),
        );
        expect(
          const Duration(seconds: -61).ceilTo(const Duration(minutes: 1)),
          const Duration(minutes: -1),
        );
      });

      test('rounding helpers reject zero interval', () {
        expect(
          () => const Duration(seconds: 1).roundTo(Duration.zero),
          throwsArgumentError,
        );
        expect(
          () => const Duration(seconds: 1).floorTo(Duration.zero),
          throwsArgumentError,
        );
        expect(
          () => const Duration(seconds: 1).ceilTo(Duration.zero),
          throwsArgumentError,
        );
      });
    });

    group('Conversion', () {
      test('toSeconds returns float seconds', () {
        expect(const Duration(milliseconds: 1500).inSecondsDouble, 1.5);
      });

      test('toFrames converts to frame count accurately', () {
        // 1 second at 24 fps = 24 frames
        expect(const Duration(seconds: 1).toFrames(24.0), 24);

        // 0.5 sec at 60fps = 30 frames
        expect(const Duration(milliseconds: 500).toFrames(60.0), 30);
      });

      test('fromFrames reconstructs duration', () {
        expect(DurationX.fromFrames(24, 24.0), const Duration(seconds: 1));
        expect(
          DurationX.fromFrames(30, 60.0),
          const Duration(milliseconds: 500),
        );
      });

      test('toIso8601String formats durations', () {
        expect(
          const Duration(hours: 1, minutes: 2, seconds: 3).toIso8601String(),
          'PT1H2M3S',
        );
        expect(const Duration(days: 2, hours: 3).toIso8601String(), 'P2DT3H');
        expect(const Duration(milliseconds: 1500).toIso8601String(), 'PT1.5S');
        expect(const Duration(seconds: -30).toIso8601String(), '-PT30S');
        expect(Duration.zero.toIso8601String(), 'PT0S');
      });
    });
  });
}
