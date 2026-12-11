// BuildContext / BoxConstraints extension getters — method names ARE the doc.
// ignore_for_file: public_member_api_docs

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Layout size class, from the narrowest to the widest.
///
/// Read it from `context.breakpoint` (screen width) or
/// `constraints.breakpoint` (the space a widget was given).
enum Breakpoint {
  mobile,
  tablet,
  desktop,
  widescreen;

  /// The breakpoint for a layout [width], using the [Breakpoints] thresholds.
  static Breakpoint fromWidth(double width) => switch (width) {
    < Breakpoints.tablet => Breakpoint.mobile,
    < Breakpoints.desktop => Breakpoint.tablet,
    < Breakpoints.widescreen => Breakpoint.desktop,
    _ => Breakpoint.widescreen,
  };

  /// Picks the value for this breakpoint, falling back from wider tiers to
  /// narrower ones and finally to [mobile].
  T resolve<T>({required T mobile, T? tablet, T? desktop, T? widescreen}) =>
      switch (this) {
        Breakpoint.widescreen => widescreen ?? desktop ?? tablet ?? mobile,
        Breakpoint.desktop => desktop ?? tablet ?? mobile,
        Breakpoint.tablet => tablet ?? mobile,
        Breakpoint.mobile => mobile,
      };

  /// True for desktop and above.
  bool get isAtLeastDesktop => index >= Breakpoint.desktop.index;

  /// True for tablet and above.
  bool get isAtLeastTablet => index >= Breakpoint.tablet.index;

  /// True for desktop only; see [isAtLeastDesktop] for desktop and wider.
  bool get isDesktop => this == Breakpoint.desktop;

  bool get isMobile => this == Breakpoint.mobile;

  bool get isTablet => this == Breakpoint.tablet;

  bool get isWidescreen => this == Breakpoint.widescreen;

  T maybeWhen<T>({
    T Function()? mobile,
    T Function()? tablet,
    T Function()? desktop,
    T Function()? widescreen,
    required T Function() orElse,
  }) => switch (this) {
    Breakpoint.mobile => (mobile ?? orElse)(),
    Breakpoint.tablet => (tablet ?? orElse)(),
    Breakpoint.desktop => (desktop ?? orElse)(),
    Breakpoint.widescreen => (widescreen ?? orElse)(),
  };

  T when<T>({
    required T Function() mobile,
    required T Function() tablet,
    required T Function() desktop,
    T Function()? widescreen,
  }) => switch (this) {
    Breakpoint.mobile => mobile(),
    Breakpoint.tablet => tablet(),
    Breakpoint.desktop => desktop(),
    Breakpoint.widescreen => widescreen != null ? widescreen() : desktop(),
  };
}

abstract final class Breakpoints {
  static const double mobile = 0;
  static const double tablet = 730;
  static const double desktop = 1200;
  static const double widescreen = 1600;
}

extension BoxConstraintsX on BoxConstraints {
  /// The breakpoint for [maxWidth].
  Breakpoint get breakpoint => Breakpoint.fromWidth(maxWidth);

  bool get isAtLeastDesktop => breakpoint.isAtLeastDesktop;

  bool get isAtLeastTablet => breakpoint.isAtLeastTablet;

  bool get isDesktop => breakpoint.isDesktop;

  bool get isMobile => breakpoint.isMobile;

  bool get isTablet => breakpoint.isTablet;

  /// True when both axes are tightly constrained.
  bool get isTight => minWidth == maxWidth && minHeight == maxHeight;

  /// True when height is unbounded.
  bool get isUnboundedHeight => maxHeight == double.infinity;

  /// True when width is unbounded.
  bool get isUnboundedWidth => maxWidth == double.infinity;

  bool get isWidescreen => breakpoint.isWidescreen;

  /// Returns the largest tight [Size] that fits within these constraints.
  /// May contain [double.infinity] when an axis is unbounded.
  Size get largestSize => Size(maxWidth, maxHeight);

  /// Returns the smallest tight [Size] that satisfies these constraints.
  Size get smallestSize => Size(minWidth, minHeight);

  /// Shorthand for `breakpoint.resolve(...)`.
  T responsive<T>({required T mobile, T? tablet, T? desktop, T? widescreen}) =>
      breakpoint.resolve(
        mobile: mobile,
        tablet: tablet,
        desktop: desktop,
        widescreen: widescreen,
      );

  /// Clamps constraints to [size], respecting existing min/max bounds.
  BoxConstraints tightenMaxSize(Size? size) {
    if (size == null) return this;

    return copyWith(
      maxWidth: clampDouble(size.width, minWidth, maxWidth),
      maxHeight: clampDouble(size.height, minHeight, maxHeight),
    );
  }
}

extension BuildContextResponsiveX on BuildContext {
  /// The breakpoint for the screen width.
  Breakpoint get breakpoint =>
      Breakpoint.fromWidth(MediaQuery.sizeOf(this).width);

  bool get isAtLeastDesktop => breakpoint.isAtLeastDesktop;

  bool get isAtLeastTablet => breakpoint.isAtLeastTablet;

  bool get isDesktop => breakpoint.isDesktop;

  bool get isMobile => breakpoint.isMobile;

  bool get isTablet => breakpoint.isTablet;

  bool get isWidescreen => breakpoint.isWidescreen;

  /// Shorthand for `breakpoint.resolve(...)`.
  T responsive<T>({required T mobile, T? tablet, T? desktop, T? widescreen}) =>
      breakpoint.resolve(
        mobile: mobile,
        tablet: tablet,
        desktop: desktop,
        widescreen: widescreen,
      );
}
