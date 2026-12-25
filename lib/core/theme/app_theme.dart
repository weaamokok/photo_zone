import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

/// Rose leads (actions, selection, the current tab), sage marks what is
/// chosen inside a control, and periwinkle is the quiet third. Every value
/// is spelled out rather than blended, so contrast is what the test checks.
abstract final class AppTheme {
  static const fontFamily = 'Cairo';

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xffA34A66),
    onPrimary: Color(0xffFFFFFF),
    primaryContainer: Color(0xffF7D3DD),
    onPrimaryContainer: Color(0xff4A1528),
    secondary: Color(0xff4E6B45),
    onSecondary: Color(0xffFFFFFF),
    secondaryContainer: Color(0xffD8EACB),
    onSecondaryContainer: Color(0xff1E3317),
    tertiary: Color(0xff4A62A8),
    onTertiary: Color(0xffFFFFFF),
    tertiaryContainer: Color(0xffDCE4FB),
    onTertiaryContainer: Color(0xff172A5C),
    error: Color(0xffB3261E),
    onError: Color(0xffFFFFFF),
    errorContainer: Color(0xffF9DEDC),
    onErrorContainer: Color(0xff410E0B),
    surface: Color(0xffFCF8F9),
    onSurface: Color(0xff231A1E),
    onSurfaceVariant: Color(0xff5C4E53),
    surfaceContainerLowest: Color(0xffFFFFFF),
    surfaceContainerLow: Color(0xffF8F1F3),
    surfaceContainer: Color(0xffF3EAED),
    surfaceContainerHigh: Color(0xffEDE3E7),
    surfaceContainerHighest: Color(0xffE7DCE0),
    outline: Color(0xff8A7A80),
    outlineVariant: Color(0xffDCCFD4),
    inverseSurface: Color(0xff382E32),
    onInverseSurface: Color(0xffFAEEF1),
    inversePrimary: Color(0xffF4B3C6),
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xffF4B3C6),
    onPrimary: Color(0xff561D33),
    primaryContainer: Color(0xff7D3550),
    onPrimaryContainer: Color(0xffFFD9E3),
    secondary: Color(0xffB8D3A9),
    onSecondary: Color(0xff213619),
    secondaryContainer: Color(0xff3A5131),
    onSecondaryContainer: Color(0xffD5EFC5),
    tertiary: Color(0xffB7C6F5),
    onTertiary: Color(0xff1E3166),
    tertiaryContainer: Color(0xff35487F),
    onTertiaryContainer: Color(0xffDCE4FF),
    error: Color(0xffF2B8B5),
    onError: Color(0xff601410),
    errorContainer: Color(0xff8C1D18),
    onErrorContainer: Color(0xffF9DEDC),
    surface: Color(0xff1C1619),
    onSurface: Color(0xffF1E6EA),
    onSurfaceVariant: Color(0xffD3C3C9),
    surfaceContainerLowest: Color(0xff161113),
    surfaceContainerLow: Color(0xff241D21),
    surfaceContainer: Color(0xff2A2226),
    surfaceContainerHigh: Color(0xff342B30),
    surfaceContainerHighest: Color(0xff3F353A),
    outline: Color(0xff9D8C93),
    outlineVariant: Color(0xff4F4247),
    inverseSurface: Color(0xffF1E6EA),
    onInverseSurface: Color(0xff382E32),
    inversePrimary: Color(0xffA34A66),
  );

  static const _subThemes = FlexSubThemesData(
    inputDecoratorBorderType: FlexInputBorderType.outline,
    inputDecoratorBorderSchemeColor: SchemeColor.primary,
    inputDecoratorBorderWidth: 1,
    defaultRadius: 15,
    inputDecoratorRadius: 15,
    outlinedButtonRadius: 15,
    elevatedButtonRadius: 10,
    elevatedButtonElevation: 0,
    segmentedButtonSchemeColor: SchemeColor.secondaryContainer,
    useM2StyleDividerInM3: true,
    alignedDropdown: true,
    useInputDecoratorThemeInDialogs: true,
  );

  static ThemeData get light => FlexThemeData.light(
        fontFamily: fontFamily,
        colorScheme: lightScheme,
        scaffoldBackground: lightScheme.surface,
        bottomAppBarElevation: 0,
        subThemesData: _subThemes,
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
      );

  static ThemeData get dark => FlexThemeData.dark(
        fontFamily: fontFamily,
        colorScheme: darkScheme,
        scaffoldBackground: darkScheme.surface,
        subThemesData: _subThemes,
        visualDensity: FlexColorScheme.comfortablePlatformDensity,
      );
}

/// How folder colors are drawn. Albums store the light pastel; dark mode
/// dims it so folders don't glare, and text on a folder is always [ink].
abstract final class FolderColors {
  static const ink = Color(0xff282828);

  /// How much of the pastel is mixed toward black in dark mode.
  static const _darkDim = .18;

  static Color fill(int argb, Brightness brightness) => switch (brightness) {
        Brightness.light => Color(argb),
        Brightness.dark =>
          Color.lerp(Color(argb), const Color(0xff000000), _darkDim)!,
      };

  static Color of(BuildContext context, int argb) =>
      fill(argb, Theme.of(context).brightness);
}
