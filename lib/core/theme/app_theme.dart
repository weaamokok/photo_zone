import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const fontFamily = 'Cairo';

  static ThemeData get light => FlexThemeData.light(
        fontFamily: fontFamily,
        bottomAppBarElevation: 0,
        colors: const FlexSchemeColor(
          primary: Color(0xffE6A4B4),
          primaryContainer: Color(0xffacc7f6),
          secondary: Color(0xffBFD8AF),
          secondaryContainer: Color(0xffB7C9F2),
          tertiary: Color(0xff376bca),
          tertiaryContainer: Color(0xffcfdbf2),
          appBarColor: Color(0xffcfdbf2),
          error: Color(0xffb00020),
        ),
        surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
        blendLevel: 7,
        subThemesData: const FlexSubThemesData(
          inputDecoratorBorderType: FlexInputBorderType.outline,
          inputDecoratorBorderSchemeColor: SchemeColor.secondary,
          inputDecoratorBorderWidth: 1,
          defaultRadius: 15,
          inputDecoratorRadius: 15,
          outlinedButtonRadius: 15,
          elevatedButtonRadius: 10,
          elevatedButtonElevation: 0,
          blendOnLevel: 10,
          blendOnColors: false,
          useM2StyleDividerInM3: true,
          alignedDropdown: true,
          useInputDecoratorThemeInDialogs: true,
        ),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
      );

  static ThemeData get dark => FlexThemeData.dark(
        fontFamily: fontFamily,
        colors: const FlexSchemeColor(
          primary: Color(0xffc4d7f8),
          primaryContainer: Color(0xff577cbf),
          secondary: Color(0xfff1bbbb),
          secondaryContainer: Color(0xffcb6060),
          tertiary: Color(0xffdde5f5),
          tertiaryContainer: Color(0xff7297d9),
          appBarColor: Color(0xffdde5f5),
        ),
        surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
        blendLevel: 13,
        subThemesData: const FlexSubThemesData(
          blendOnLevel: 20,
          defaultRadius: 15,
          useM2StyleDividerInM3: true,
          alignedDropdown: true,
          useInputDecoratorThemeInDialogs: true,
        ),
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
      );
}

/// Folder colors are light pastels in both themes, so text on them is always
/// dark.
const folderInk = Color(0xff282828);
