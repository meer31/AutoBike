import 'package:flutter/material.dart';

/// Responsive utility class for all mobile screen sizes
/// Optimized for Samsung models (S series, A series, Note series)
class Responsive {
  final BuildContext context;

  Responsive(this.context);

  double get screenWidth => MediaQuery.of(context).size.width;
  double get screenHeight => MediaQuery.of(context).size.height;
  double get pixelRatio => MediaQuery.of(context).devicePixelRatio;
  double get statusBarHeight => MediaQuery.of(context).padding.top;
  double get bottomInset => MediaQuery.of(context).padding.bottom;

  // Screen size breakpoints
  bool get isSmallPhone => screenWidth < 360; // Galaxy A series older
  bool get isNormalPhone => screenWidth >= 360 && screenWidth < 400; // Galaxy S, A mid
  bool get isLargePhone => screenWidth >= 400 && screenWidth < 480; // Galaxy S Ultra, Note
  bool get isTablet => screenWidth >= 480;

  /// Scale factor relative to 375px base (iPhone SE / mid Samsung)
  double get scaleFactor => screenWidth / 375;

  /// Responsive font size - clamps between min and max
  double fontSize(double base) {
    final scaled = base * scaleFactor;
    return scaled.clamp(base * 0.85, base * 1.2);
  }

  /// Responsive spacing
  double spacing(double base) {
    return (base * scaleFactor).clamp(base * 0.8, base * 1.3);
  }

  /// Responsive padding - returns EdgeInsets
  EdgeInsets padding({
    double horizontal = 16,
    double vertical = 16,
  }) {
    return EdgeInsets.symmetric(
      horizontal: spacing(horizontal),
      vertical: spacing(vertical),
    );
  }

  /// Responsive icon size
  double iconSize(double base) {
    return (base * scaleFactor).clamp(base * 0.85, base * 1.15);
  }

  /// Grid columns based on screen width
  int get gridColumns => isSmallPhone ? 1 : 2;

  /// Card aspect ratio for stat cards
  double get statCardAspectRatio {
    if (isSmallPhone) return 1.1;
    if (isNormalPhone) return 0.9;
    if (isLargePhone) return 0.95;
    return 1.0;
  }

  /// Horizontal padding for screens
  double get screenPadding {
    if (isSmallPhone) return 12;
    if (isNormalPhone) return 16;
    return 20;
  }

  static Responsive of(BuildContext context) => Responsive(context);
}

/// Extension for easier access
extension ResponsiveContext on BuildContext {
  Responsive get r => Responsive(this);
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
}
