import 'package:flutter/material.dart';

class Responsive {
  static late double _screenWidth;
  static late double _screenHeight;
  static late double _blockSizeHorizontal;
  static late double _blockSizeVertical;
  static late double _safeAreaHorizontal;
  static late double _safeAreaVertical;
  static late double _safeBlockHorizontal;
  static late double _safeBlockVertical;
  static late Orientation _orientation;

  static void init(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    _screenWidth = mediaQuery.size.width;
    _screenHeight = mediaQuery.size.height;
    _blockSizeHorizontal = _screenWidth / 100;
    _blockSizeVertical = _screenHeight / 100;
    _orientation = mediaQuery.orientation;

    _safeAreaHorizontal = mediaQuery.padding.left + mediaQuery.padding.right;
    _safeAreaVertical = mediaQuery.padding.top + mediaQuery.padding.bottom;
    _safeBlockHorizontal = (_screenWidth - _safeAreaHorizontal) / 100;
    _safeBlockVertical = (_screenHeight - _safeAreaVertical) / 100;
  }

  static double get screenWidth => _screenWidth;
  static double get screenHeight => _screenHeight;
  static double get blockSizeHorizontal => _blockSizeHorizontal;
  static double get blockSizeVertical => _blockSizeVertical;
  static double get safeBlockHorizontal => _safeBlockHorizontal;
  static double get safeBlockVertical => _safeBlockVertical;
  static Orientation get orientation => _orientation;

  // Device type detection
  static bool get isMobile => _screenWidth < 600;
  static bool get isTablet => _screenWidth >= 600 && _screenWidth < 1024;
  static bool get isDesktop => _screenWidth >= 1024;
  static bool get isSmallMobile => _screenWidth < 360;
  static bool get isLargeMobile => _screenWidth >= 360 && _screenWidth < 600;

  // Responsive sizing
  static double sp(double size) {
    // Responsive font size
    return size * (_screenWidth / 375); // 375 is base width (iPhone X)
  }

  static double wp(double percentage) {
    // Width percentage
    return _screenWidth * (percentage / 100);
  }

  static double hp(double percentage) {
    // Height percentage
    return _screenHeight * (percentage / 100);
  }

  // Responsive padding
  static EdgeInsets padding({
    double? all,
    double? horizontal,
    double? vertical,
    double? left,
    double? right,
    double? top,
    double? bottom,
  }) {
    return EdgeInsets.only(
      left: (left ?? horizontal ?? all ?? 0) * _blockSizeHorizontal,
      right: (right ?? horizontal ?? all ?? 0) * _blockSizeHorizontal,
      top: (top ?? vertical ?? all ?? 0) * _blockSizeVertical,
      bottom: (bottom ?? vertical ?? all ?? 0) * _blockSizeVertical,
    );
  }

  // Grid columns based on screen size
  static int get gridColumns {
    if (isDesktop) return 4;
    if (isTablet) return 3;
    return 2;
  }

  // Responsive font sizes
  static double get titleFontSize => isMobile ? sp(20) : sp(24);
  static double get headingFontSize => isMobile ? sp(18) : sp(22);
  static double get bodyFontSize => isMobile ? sp(14) : sp(16);
  static double get captionFontSize => isMobile ? sp(12) : sp(14);
  static double get smallFontSize => isMobile ? sp(10) : sp(12);

  // Responsive spacing
  static double get smallSpacing => isMobile ? 8 : 12;
  static double get mediumSpacing => isMobile ? 16 : 24;
  static double get largeSpacing => isMobile ? 24 : 32;

  // Responsive icon sizes
  static double get smallIconSize => isMobile ? 16 : 20;
  static double get mediumIconSize => isMobile ? 24 : 28;
  static double get largeIconSize => isMobile ? 32 : 40;

  // Responsive button heights
  static double get buttonHeight => isMobile ? 48 : 56;
  static double get smallButtonHeight => isMobile ? 36 : 44;

  // Responsive card sizes
  static double get cardBorderRadius => isMobile ? 8 : 12;
  static double get cardPadding => isMobile ? 12 : 16;

  // Responsive image sizes
  static double get productImageHeight => isMobile ? 120 : 160;
  static double get profileImageSize => isMobile ? 80 : 100;
}

// Extension for easy access
extension ResponsiveExtension on num {
  double get w => Responsive.wp(toDouble());
  double get h => Responsive.hp(toDouble());
  double get sp => Responsive.sp(toDouble());
}
