import 'package:flutter/material.dart';

/// Brand colors shared by the light and dark themes.
///
/// Indigo carries navigation and selection, emerald always means
/// "step-free", and amber always means "entrance with steps", so the access
/// meaning of a color never changes between screens.
abstract final class CampusBrand {
  static const seed = Color(0xff4f46e5);
  static const indigo = Color(0xff4f46e5);
  static const violet = Color(0xff7c3aed);
  static const emerald = Color(0xff059669);
  static const amber = Color(0xffd97706);
  static const nightIndigo = Color(0xff312e81);
  static const nightViolet = Color(0xff4c1d95);

  /// The brand gradient used by the hero banner and the selected building.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, violet],
  );
}

/// Semantic colors that Material's [ColorScheme] does not cover.
@immutable
class CampusPalette extends ThemeExtension<CampusPalette> {
  const CampusPalette({
    required this.stepFree,
    required this.stepFreeContainer,
    required this.onStepFreeContainer,
    required this.stepped,
    required this.steppedContainer,
    required this.onSteppedContainer,
    required this.favorite,
    required this.heroGradient,
    required this.onHero,
    required this.mapGround,
    required this.mapGrid,
    required this.mapBuilding,
  });

  final Color stepFree;
  final Color stepFreeContainer;
  final Color onStepFreeContainer;
  final Color stepped;
  final Color steppedContainer;
  final Color onSteppedContainer;
  final Color favorite;
  final Gradient heroGradient;
  final Color onHero;
  final Color mapGround;
  final Color mapGrid;
  final Color mapBuilding;

  static const light = CampusPalette(
    stepFree: CampusBrand.emerald,
    stepFreeContainer: Color(0xffd1fae5),
    onStepFreeContainer: Color(0xff064e3b),
    stepped: CampusBrand.amber,
    steppedContainer: Color(0xfffef3c7),
    onSteppedContainer: Color(0xff78350f),
    favorite: Color(0xfff59e0b),
    heroGradient: CampusBrand.gradient,
    onHero: Colors.white,
    mapGround: Color(0xffeef0fb),
    mapGrid: Color(0xffdcdff3),
    mapBuilding: Colors.white,
  );

  static const dark = CampusPalette(
    stepFree: Color(0xff34d399),
    stepFreeContainer: Color(0xff0f3328),
    onStepFreeContainer: Color(0xffa7f3d0),
    stepped: Color(0xfffbbf24),
    steppedContainer: Color(0xff3a2a0b),
    onSteppedContainer: Color(0xfffde68a),
    favorite: Color(0xfffbbf24),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [CampusBrand.nightIndigo, CampusBrand.nightViolet],
    ),
    onHero: Colors.white,
    mapGround: Color(0xff12142a),
    mapGrid: Color(0xff1f2340),
    mapBuilding: Color(0xff23284a),
  );

  static CampusPalette of(BuildContext context) =>
      Theme.of(context).extension<CampusPalette>() ?? light;

  @override
  CampusPalette copyWith({
    Color? stepFree,
    Color? stepFreeContainer,
    Color? onStepFreeContainer,
    Color? stepped,
    Color? steppedContainer,
    Color? onSteppedContainer,
    Color? favorite,
    Gradient? heroGradient,
    Color? onHero,
    Color? mapGround,
    Color? mapGrid,
    Color? mapBuilding,
  }) => CampusPalette(
    stepFree: stepFree ?? this.stepFree,
    stepFreeContainer: stepFreeContainer ?? this.stepFreeContainer,
    onStepFreeContainer: onStepFreeContainer ?? this.onStepFreeContainer,
    stepped: stepped ?? this.stepped,
    steppedContainer: steppedContainer ?? this.steppedContainer,
    onSteppedContainer: onSteppedContainer ?? this.onSteppedContainer,
    favorite: favorite ?? this.favorite,
    heroGradient: heroGradient ?? this.heroGradient,
    onHero: onHero ?? this.onHero,
    mapGround: mapGround ?? this.mapGround,
    mapGrid: mapGrid ?? this.mapGrid,
    mapBuilding: mapBuilding ?? this.mapBuilding,
  );

  @override
  CampusPalette lerp(CampusPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return CampusPalette(
      stepFree: mix(stepFree, other.stepFree),
      stepFreeContainer: mix(stepFreeContainer, other.stepFreeContainer),
      onStepFreeContainer: mix(onStepFreeContainer, other.onStepFreeContainer),
      stepped: mix(stepped, other.stepped),
      steppedContainer: mix(steppedContainer, other.steppedContainer),
      onSteppedContainer: mix(onSteppedContainer, other.onSteppedContainer),
      favorite: mix(favorite, other.favorite),
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      onHero: mix(onHero, other.onHero),
      mapGround: mix(mapGround, other.mapGround),
      mapGrid: mix(mapGrid, other.mapGrid),
      mapBuilding: mix(mapBuilding, other.mapBuilding),
    );
  }
}

ThemeData campusTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: CampusBrand.seed,
    dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
  );
  final colorScheme = base.copyWith(
    primary: dark ? const Color(0xffa5b4fc) : CampusBrand.indigo,
    onPrimary: dark ? const Color(0xff1e1b4b) : Colors.white,
    primaryContainer: dark ? const Color(0xff2a2a63) : const Color(0xffe0e7ff),
    onPrimaryContainer: dark
        ? const Color(0xffe0e7ff)
        : const Color(0xff1e1b4b),
    secondary: dark ? const Color(0xffc4b5fd) : CampusBrand.violet,
    onSecondary: dark ? const Color(0xff2e1065) : Colors.white,
    secondaryContainer: dark
        ? const Color(0xff33265e)
        : const Color(0xffede9fe),
    onSecondaryContainer: dark
        ? const Color(0xffede9fe)
        : const Color(0xff2e1065),
    tertiary: dark ? const Color(0xff34d399) : CampusBrand.emerald,
    onTertiary: dark ? const Color(0xff022c22) : Colors.white,
    tertiaryContainer: dark ? const Color(0xff0f3328) : const Color(0xffd1fae5),
    onTertiaryContainer: dark
        ? const Color(0xffa7f3d0)
        : const Color(0xff064e3b),
    surface: dark ? const Color(0xff0b0c1a) : const Color(0xfff6f6fc),
    onSurface: dark ? const Color(0xffe6e7f5) : const Color(0xff15162e),
    onSurfaceVariant: dark ? const Color(0xff9ea1c2) : const Color(0xff595c7a),
    surfaceContainerLowest: dark ? const Color(0xff07080f) : Colors.white,
    surfaceContainerLow: dark ? const Color(0xff13142a) : Colors.white,
    surfaceContainer: dark ? const Color(0xff181a33) : const Color(0xffeeeff9),
    surfaceContainerHigh: dark
        ? const Color(0xff1f213d)
        : const Color(0xffe7e8f5),
    surfaceContainerHighest: dark
        ? const Color(0xff282b4a)
        : const Color(0xffe0e1f0),
    outline: dark ? const Color(0xff4b4f74) : const Color(0xffc5c7dc),
    outlineVariant: dark ? const Color(0xff262946) : const Color(0xffe3e4f1),
  );

  final radius = BorderRadius.circular(16);
  final typography = Typography.material2021();
  final baseText = typography.englishLike
      .merge(dark ? typography.white : typography.black)
      .apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      );
  final textTheme = baseText.copyWith(
    headlineMedium: baseText.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    ),
    headlineSmall: baseText.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
    ),
    titleLarge: baseText.titleLarge?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    ),
    titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    labelLarge: baseText.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    ),
  );

  const buttonSize = Size(64, 52);
  final buttonShape = RoundedRectangleBorder(borderRadius: radius);
  final inverseSurface = dark
      ? colorScheme.surfaceContainerHighest
      : const Color(0xff1f2040);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: colorScheme.surface,
    extensions: [dark ? CampusPalette.dark : CampusPalette.light],
    splashFactory: InkSparkle.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      prefixIconColor: colorScheme.onSurfaceVariant,
      suffixIconColor: colorScheme.onSurfaceVariant,
      errorMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 22),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
        side: BorderSide(color: colorScheme.outline),
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: textTheme.labelLarge,
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedBackgroundColor: colorScheme.primary,
        selectedForegroundColor: colorScheme.onPrimary,
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      labelStyle: textTheme.labelLarge?.copyWith(fontSize: 14),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      side: BorderSide(color: colorScheme.outlineVariant),
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: colorScheme.secondaryContainer,
      secondarySelectedColor: colorScheme.secondaryContainer,
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        fontSize: 14,
        color: colorScheme.onSecondaryContainer,
      ),
      iconTheme: IconThemeData(size: 18, color: colorScheme.onSurfaceVariant),
      shape: const StadiumBorder(),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      titleTextStyle: textTheme.titleSmall?.copyWith(
        color: colorScheme.onSurface,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(8),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: inverseSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: textTheme.bodySmall?.copyWith(
        color: dark ? colorScheme.onSurface : Colors.white,
      ),
    ),
  );
}
