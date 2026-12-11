import 'package:flutter_test/flutter_test.dart';
import 'package:gmana_flutter/extensions.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Breakpoint', () {
    test('fromWidth uses the Breakpoints thresholds', () {
      expect(Breakpoint.fromWidth(0), Breakpoint.mobile);
      expect(Breakpoint.fromWidth(Breakpoints.tablet), Breakpoint.tablet);
      expect(Breakpoint.fromWidth(Breakpoints.desktop), Breakpoint.desktop);
      expect(
        Breakpoint.fromWidth(Breakpoints.widescreen),
        Breakpoint.widescreen,
      );
    });

    test('isDesktop is exclusive; isAtLeastDesktop includes widescreen', () {
      expect(Breakpoint.desktop.isDesktop, isTrue);
      expect(Breakpoint.widescreen.isDesktop, isFalse);
      expect(Breakpoint.widescreen.isAtLeastDesktop, isTrue);
    });

    test('resolve falls back from wider tiers to narrower ones', () {
      expect(Breakpoint.widescreen.resolve(mobile: 1, tablet: 2), 2);
      expect(Breakpoint.desktop.resolve(mobile: 1, desktop: 3), 3);
      expect(Breakpoint.tablet.resolve(mobile: 1, desktop: 3), 1);
    });
  });

  group('BoxConstraintsX agrees with Breakpoint', () {
    test('checks and responsive delegate to breakpoint', () {
      const wide = BoxConstraints(maxWidth: Breakpoints.widescreen);
      expect(wide.breakpoint, Breakpoint.widescreen);
      expect(wide.isDesktop, isFalse);
      expect(wide.isAtLeastDesktop, isTrue);
      expect(wide.responsive(mobile: 'm', desktop: 'd'), 'd');
    });
  });

  testWidgets('BuildContext.breakpoint follows the screen width', (
    tester,
  ) async {
    late Breakpoint breakpoint;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: Builder(
          builder: (context) {
            breakpoint = context.breakpoint;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(breakpoint, Breakpoint.tablet);
  });
}
