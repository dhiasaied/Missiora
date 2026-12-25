import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/luggage_label.dart';
import 'ms_icons.dart';
import 'palette.dart';

extension ThemeAccess on BuildContext {
  MsColors get ms => Theme.of(this).extension<MsColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// Titles are large already: they grow less than the text, so that long
  /// words still fit on a small phone.
  TextScaler get titleScaler => MediaQuery.textScalerOf(this).clamp(maxScaleFactor: 1.2);
  bool get calm => MediaQuery.disableAnimationsOf(this);
}

/// Mission codes and bins are read at a glance: B612 Mono was drawn for
/// aircraft cockpits and keeps 0/O and 1/I apart.
const codeFont = 'B612Mono';

TextStyle codeStyle(double size, {Color? color, FontWeight weight = FontWeight.w700}) =>
    TextStyle(fontFamily: codeFont, fontSize: size, height: 1.15, fontWeight: weight, color: color);

/// Hours, with digits of equal width so that they line up in lists.
TextStyle timeStyle(double size, {Color? color, FontWeight weight = FontWeight.w600}) => TextStyle(
    fontFamily: 'ReadexPro',
    fontSize: size,
    height: 1.15,
    fontWeight: weight,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()]);

/// Smallest side of anything that can be tapped, also with gloves.
const touch = 60.0;

/// The one action of a screen.
const mainAction = 68.0;
const radius = 6.0;

/// Short enough never to make anyone wait; nothing when motion is reduced.
Duration quick(BuildContext context, [int milliseconds = 200]) =>
    context.calm ? Duration.zero : Duration(milliseconds: milliseconds);

ThemeData buildTheme(Palette palette, Brightness brightness) {
  final c = MsColors.from(palette, brightness);
  TextStyle t(double size, FontWeight weight, {double height = 1.4, Color? color}) => TextStyle(
      fontFamily: 'ReadexPro',
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? c.ink);

  final text = TextTheme(
    displaySmall: t(36, FontWeight.w700, height: 1.15),
    headlineMedium: t(27, FontWeight.w700, height: 1.22),
    headlineSmall: t(22, FontWeight.w700, height: 1.27),
    titleLarge: t(19, FontWeight.w700, height: 1.3),
    titleMedium: t(17.5, FontWeight.w600, height: 1.35),
    bodyLarge: t(17, FontWeight.w400),
    bodyMedium: t(15.5, FontWeight.w400),
    bodySmall: t(14.5, FontWeight.w400, color: c.inkSoft),
    labelLarge: t(18, FontWeight.w600, height: 1.2),
    labelMedium: t(14.5, FontWeight.w600, height: 1.2),
  );

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.main,
    onPrimary: c.onMain,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.onDanger,
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.inkSoft,
    outline: c.line,
    outlineVariant: c.line,
    surfaceTint: Colors.transparent,
  );
  const shape = LuggageLabelBorder(cut: 14, hole: 0);
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    fontFamily: 'ReadexPro',
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarTheme(
      backgroundColor: c.ground,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 72,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(touch, mainAction),
        // The start side leaves room for the eyelet.
        padding: const EdgeInsetsDirectional.fromSTEB(42, 14, 26, 14),
        textStyle: text.labelLarge,
        iconSize: 28,
        disabledBackgroundColor: c.line,
        disabledForegroundColor: c.inkSoft,
        disabledIconColor: c.inkSoft,
        shape: const LuggageLabelBorder(cut: 18, hole: 6),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(touch, touch),
        iconSize: 26,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        foregroundColor: c.ink,
        iconColor: c.ink,
        textStyle: text.labelLarge,
        side: BorderSide(color: c.inkSoft, width: 2),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(touch, touch),
        foregroundColor: c.mainText,
        iconColor: c.mainText,
        textStyle: text.labelLarge,
        shape: shape,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(touch, touch), foregroundColor: c.ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),
      labelStyle: text.bodyLarge!.copyWith(color: c.inkSoft),
      floatingLabelStyle: text.bodyMedium!.copyWith(color: c.mainText),
      errorStyle: text.bodySmall!.copyWith(color: c.dangerText),
      errorMaxLines: 3,
      border: border(c.inkSoft, 1.5),
      enabledBorder: border(c.inkSoft, 1.5),
      focusedBorder: border(c.mainText, 2.5),
      errorBorder: border(c.dangerText, 1.5),
      focusedErrorBorder: border(c.dangerText, 2.5),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 84,
      backgroundColor: c.surface,
      indicatorColor: c.main,
      indicatorShape: const LuggageLabelBorder(cut: 9, hole: 0, corner: 4),
      iconTheme: WidgetStateProperty.resolveWith((s) =>
          IconThemeData(size: 28, color: s.contains(WidgetState.selected) ? c.onMain : c.inkSoft)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => text.labelMedium!.copyWith(
          fontSize: 13.5,
          color: s.contains(WidgetState.selected) ? c.ink : c.inkSoft,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.main,
      indicatorShape: const LuggageLabelBorder(cut: 9, hole: 0, corner: 4),
      selectedIconTheme: IconThemeData(size: 28, color: c.onMain),
      unselectedIconTheme: IconThemeData(size: 28, color: c.inkSoft),
      selectedLabelTextStyle: text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelTextStyle: text.labelMedium!.copyWith(color: c.inkSoft),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      dragHandleColor: c.inkSoft,
      shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyLarge),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.ink,
      contentTextStyle: text.titleMedium!.copyWith(color: c.ground),
    ),
    // On and off differ by a sign, not only by a colour.
    switchTheme: SwitchThemeData(
      thumbIcon: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
          ? Icon(MsIcons.check, color: c.main)
          : Icon(MsIcons.close, color: c.surface)),
      trackOutlineColor: WidgetStatePropertyAll(c.inkSoft),
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(MsIcons.back, size: 28),
      closeButtonIconBuilder: (_) => const Icon(MsIcons.close, size: 28),
    ),
    // iOS keeps its own transition, and with it the swipe back.
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: _ShortTransition(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.mainText),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.mainText,
      inactiveTrackColor: c.line,
      thumbColor: c.mainText,
      trackHeight: 8,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
    ),
  );
}

/// Status bar icons that stay readable when [background] reaches the top edge.
SystemUiOverlayStyle statusBarOn(Color background) =>
    ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

class _ShortTransition extends PageTransitionsBuilder {
  const _ShortTransition();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    if (context.calm) return child;
    final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(curve),
          child: child),
    );
  }
}
