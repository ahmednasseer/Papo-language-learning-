import 'package:flutter/material.dart';
import 'package:papo/ui/core/theme/papo_tokens.g.dart';

export 'package:papo/ui/core/theme/papo_tokens.g.dart';

/// Spacing, radius, edge and size tokens («كل حاجة من الـ tokens»، «سلم
/// المسافات والزوايا»). Values come from the generated [PapoTokens].
@immutable
class PapoMetrics extends ThemeExtension<PapoMetrics> {
  const new();

  double get space1 => PapoTokens.spaceS1;
  double get space2 => PapoTokens.spaceS2;
  double get space3 => PapoTokens.spaceS3;
  double get space4 => PapoTokens.spaceS4;
  double get space5 => PapoTokens.spaceS5;
  double get space6 => PapoTokens.spaceS6;
  double get space7 => PapoTokens.spaceS7;

  double get radiusXs => PapoTokens.radiusXs;
  double get radiusSmall => PapoTokens.radiusSm;
  double get radiusMd => PapoTokens.radiusMd;

  /// Cards and list tiles (the design's 18px).
  double get radiusCard => PapoTokens.radiusCard;
  double get radiusLarge => PapoTokens.radiusLg;
  double get radiusXl => PapoTokens.radiusXl;
  double get radiusPill => PapoTokens.radiusPill;

  /// «حجم اللمس 48», «Material 3»: nothing tappable is smaller than 48dp.
  double get minTouch => PapoTokens.sizeMinTouch;

  /// «حجم اللمس 48»: primary buttons and answer tiles are 56dp or more.
  double get primaryButton => PapoTokens.sizePrimaryButton;

  /// «شكل الرد على الإجابة»: resting button has a bottom edge; pressing sinks
  /// it.
  double get buttonEdge => PapoTokens.edgeButton;
  double get cardEdge => PapoTokens.edgeCard;
  double get nodeEdge => PapoTokens.edgeNode;
  double get pressedSink => PapoTokens.edgePressedSink;

  double get iconSmall => PapoTokens.sizeIconSm;
  double get icon => PapoTokens.sizeIcon;
  double get iconLarge => PapoTokens.sizeIconLg;
  double get iconTile => PapoTokens.sizeIconTile;
  double get navAi => PapoTokens.sizeNavAi;
  double get nodeSize => PapoTokens.sizeNode;
  double get nodeSizeCurrent => PapoTokens.sizeNodeCurrent;

  @override
  PapoMetrics copyWith() => this;

  @override
  PapoMetrics lerp(PapoMetrics? other, double t) => this;
}

/// The three elevation levels («درجات الارتفاع»): flat, edge (a solid
/// bottom edge, the design's `0 4px 0`), and floating (sheets, the Papo AI tab,
/// dialogs). Nothing else casts a shadow.
enum PapoElevation { flat, edge, floating }

extension PapoShadows on PapoColors {
  List<BoxShadow> shadow(
    PapoElevation level, {
    Color? edgeColor,
    double? edge,
  }) => switch (level) {
    PapoElevation.flat => const [],
    PapoElevation.edge => [
      BoxShadow(
        color: edgeColor ?? cardEdge,
        offset: Offset(0, edge ?? PapoTokens.edgeCard),
      ),
    ],
    PapoElevation.floating => [
      BoxShadow(
        color: ink.withValues(alpha: 0.14),
        offset: const Offset(0, 6),
        blurRadius: 16,
      ),
    ],
  };
}

/// Motion tokens («مدد الحركة»). With "reduce motion" every token turns into a
/// fade of at most 150ms («tokens تقليل الحركة»).
@immutable
class PapoMotion extends ThemeExtension<PapoMotion> {
  const new({
    this.tap = const Duration(milliseconds: PapoTokens.motionTapMs),
    this.select = const Duration(milliseconds: PapoTokens.motionSelectMs),
    this.feedbackIn = const Duration(
      milliseconds: PapoTokens.motionFeedbackInMs,
    ),
    this.feedbackOut = const Duration(
      milliseconds: PapoTokens.motionFeedbackOutMs,
    ),
    this.screen = const Duration(milliseconds: PapoTokens.motionScreenMs),
    this.celebrate = const Duration(milliseconds: PapoTokens.motionCelebrateMs),
    this.reduced = false,
  });

  static const PapoMotion reducedMotion = PapoMotion(
    tap: Duration(milliseconds: 100),
    select: Duration(milliseconds: 100),
    feedbackIn: Duration(milliseconds: PapoTokens.motionReducedMaxMs),
    feedbackOut: Duration(milliseconds: PapoTokens.motionReducedMaxMs),
    screen: Duration(milliseconds: PapoTokens.motionReducedMaxMs),
    celebrate: Duration(milliseconds: PapoTokens.motionReducedMaxMs),
    reduced: true,
  );

  final Duration tap;
  final Duration select;
  final Duration feedbackIn;
  final Duration feedbackOut;
  final Duration screen;

  /// «احتفال قصير»: lesson-end celebration stays well under 1.5s.
  final Duration celebrate;
  final bool reduced;

  /// Standard easing for everything that moves; exits accelerate.
  Curve get enter => Curves.easeOutCubic;
  Curve get exit => Curves.easeInCubic;

  @override
  PapoMotion copyWith({bool? reduced}) =>
      (reduced ?? this.reduced) ? reducedMotion : const PapoMotion();

  @override
  PapoMotion lerp(PapoMotion? other, double t) => other ?? this;
}

extension PapoTheme on BuildContext {
  PapoColors get colors => Theme.of(this).extension<PapoColors>()!;
  PapoMetrics get metrics => Theme.of(this).extension<PapoMetrics>()!;
  PapoMotion get motion {
    final base = Theme.of(this).extension<PapoMotion>()!;
    final reduce = MediaQuery.maybeDisableAnimationsOf(this) ?? false;
    return reduce ? PapoMotion.reducedMotion : base;
  }
}

/// Builds the text theme from the type scale («مقاسات الخط»). Arabic line
/// height stays 1.5–1.6 of the size.
/// [extraSpacing]: «اختيار التباعد», wider letter, word and line spacing.
TextTheme buildPapoTextTheme(PapoColors c, {bool extraSpacing = false}) {
  TextStyle s(PapoTypeStep step, [Color? color]) => TextStyle(
    fontFamily: PapoTokens.fontFamily,
    fontSize: step.size,
    height: step.line / step.size * (extraSpacing ? 1.15 : 1),
    letterSpacing: extraSpacing ? 0.6 : 0,
    wordSpacing: extraSpacing ? 2.5 : null,
    fontWeight: step.weight,
    color: color ?? c.ink,
  );
  return TextTheme(
    displaySmall: s(PapoTypeScale.display),
    headlineSmall: s(PapoTypeScale.headline),
    titleLarge: s(PapoTypeScale.title),
    titleMedium: s(PapoTypeScale.exercise),
    titleSmall: s(PapoTypeScale.label),
    bodyLarge: s(PapoTypeScale.bodyLarge),
    bodyMedium: s(PapoTypeScale.body),
    bodySmall: s(PapoTypeScale.caption, c.inkMuted),
    labelLarge: s(PapoTypeScale.label),
    labelMedium: s(PapoTypeScale.labelSmall),
    labelSmall: s(PapoTypeScale.labelSmall),
  );
}

/// Material 3 theme built only from tokens («Material 3»). Light is the
/// default; dark is a full option («الوضع الفاتح والإتاحة»، «ألوان الوضعين»).
ThemeData buildPapoTheme({
  bool extraSpacing = false,
  Brightness brightness = Brightness.light,
}) {
  final dark = brightness == Brightness.dark;
  final c = dark ? PapoColors.dark : PapoColors.light;
  const m = PapoMetrics();
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brand,
    onPrimary: c.onBrand,
    primaryContainer: c.brandSoft,
    onPrimaryContainer: c.brandText,
    secondary: c.reward,
    onSecondary: c.ink,
    secondaryContainer: c.rewardSoft,
    onSecondaryContainer: c.rewardDeep,
    tertiary: c.gem,
    onTertiary: c.onBrand,
    error: c.wrongAccent,
    onError: c.onBrand,
    errorContainer: c.wrongSurface,
    onErrorContainer: c.wrongInk,
    surface: c.background,
    onSurface: c.ink,
    onSurfaceVariant: c.inkMuted,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.locked,
    outline: c.border,
    outlineVariant: c.border,
    inverseSurface: c.inverse,
    onInverseSurface: c.onInverse,
    inversePrimary: c.brandRing,
    scrim: c.scrim,
    shadow: c.ink,
  );
  final text = buildPapoTextTheme(c, extraSpacing: extraSpacing);
  final radiusSm = BorderRadius.circular(m.radiusSmall);
  final radiusCard = BorderRadius.circular(m.radiusCard);
  OutlineInputBorder field(Color color) => OutlineInputBorder(
    borderRadius: radiusSm,
    borderSide: BorderSide(color: color, width: 2),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: PapoTokens.fontFamily,
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    textTheme: text,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: c.border, thickness: 2, space: 2),
    iconTheme: IconThemeData(color: c.ink, size: m.icon),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: Size.square(m.minTouch),
        foregroundColor: c.ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: Size(m.minTouch, m.minTouch),
        foregroundColor: c.brandText,
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: radiusSm),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(m.minTouch, m.primaryButton),
        backgroundColor: c.brand,
        foregroundColor: c.onBrand,
        disabledBackgroundColor: c.locked,
        disabledForegroundColor: c.lockedInk,
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: radiusCard),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(m.minTouch, m.primaryButton),
        foregroundColor: c.brandText,
        side: BorderSide(color: c.border, width: 2),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: radiusCard),
      ),
    ),
    cardTheme: CardThemeData(
      color: c.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radiusCard,
        side: BorderSide(color: c.border, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.card,
      selectedColor: c.inverse,
      labelStyle: text.labelMedium,
      secondaryLabelStyle: text.labelMedium?.copyWith(color: c.onInverse),
      side: BorderSide(color: c.border, width: 2),
      shape: const StadiumBorder(),
      padding: EdgeInsetsDirectional.symmetric(horizontal: m.space3),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onBrand : c.inkMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.brand : c.locked,
      ),
      trackOutlineColor: WidgetStateProperty.all(c.border),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.brand,
      linearTrackColor: c.brandSoft,
      circularTrackColor: c.brandSoft,
      borderRadius: BorderRadius.circular(m.radiusPill),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.inverse,
      contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverse),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radiusSm),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.card,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(m.radiusXl),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.background,
      dragHandleColor: c.border,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(m.radiusXl)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.brand,
      textColor: c.ink,
      minTileHeight: m.minTouch + m.space2,
      shape: RoundedRectangleBorder(borderRadius: radiusCard),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: c.inverse, borderRadius: radiusSm),
      textStyle: text.labelMedium?.copyWith(color: c.onInverse),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.card,
      hintStyle: text.bodyMedium?.copyWith(color: c.inkMuted),
      border: field(c.border),
      enabledBorder: field(c.border),
      focusedBorder: field(c.brand),
      errorBorder: field(c.wrongAccent),
      focusedErrorBorder: field(c.wrongAccent),
    ),
    extensions: [c, m, const PapoMotion()],
  );
}
