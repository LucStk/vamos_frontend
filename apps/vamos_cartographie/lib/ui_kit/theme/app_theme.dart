import 'package:material_ui/material_ui.dart';
import 'package:vamos_cartographie/ui_kit/theme/app_colors.dart';
import 'package:vamos_cartographie/ui_kit/theme/app_tokens.dart';

const _borderM = BorderRadius.all(Radius.circular(AppTokens.radiusM));
const _borderL = BorderRadius.all(Radius.circular(AppTokens.radiusL));
const _borderSheet = BorderRadius.vertical(
  top: Radius.circular(AppTokens.radiusSheet),
);

/// Thème global de Vamos : couleurs, police et style par défaut des widgets
/// Material (champs, cartes, dialogues, feuilles, barre de navigation…).
///
/// Les widgets de l'app ne codent ni couleur, ni police, ni rayon en dur :
/// ils lisent `Theme.of(context)` et héritent de ce qui est défini ici.
///
/// Boutons : on garde le style Material 3 par défaut (couleurs du schéma,
/// police du thème). Pour changer leur forme ou leur taille, ajouter
/// `filledButtonTheme`, `outlinedButtonTheme`… dans [_build].
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  /// En clair, les teintes exactes de l'affiche : textes et boutons nuit sur
  /// fond crème, conteneurs ciel, prairie et pêche, accent corail. Le corail
  /// est en `tertiary` et non en `primary` : trop proche du rouge d'erreur
  /// pour porter les boutons courants.
  ///
  /// En sombre, des palettes dérivées des mêmes couleurs.
  static ColorScheme _colorScheme(Brightness brightness) {
    ColorScheme seeded(Color seed) =>
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness);

    final base = seeded(AppTokens.night);
    if (brightness == Brightness.dark) {
      final s = seeded(AppTokens.sage);
      final t = seeded(AppTokens.coral);
      return base.copyWith(
        secondary: s.primary,
        onSecondary: s.onPrimary,
        secondaryContainer: s.primaryContainer,
        onSecondaryContainer: s.onPrimaryContainer,
        tertiary: t.primary,
        onTertiary: t.onPrimary,
        tertiaryContainer: t.primaryContainer,
        onTertiaryContainer: t.onPrimaryContainer,
      );
    }

    return base.copyWith(
      primary: AppTokens.night,
      onPrimary: Colors.white,
      primaryContainer: AppTokens.sky,
      onPrimaryContainer: AppTokens.night,
      // Le vert des forêts, assombri pour rester lisible sur le crème.
      secondary: const Color(0xFF3F6F5A),
      onSecondary: Colors.white,
      secondaryContainer: AppTokens.meadow,
      onSecondaryContainer: AppTokens.night,
      tertiary: AppTokens.coral,
      onTertiary: AppTokens.night,
      tertiaryContainer: AppTokens.peach,
      onTertiaryContainer: AppTokens.night,
      // Les fonds : du presque blanc au crème de la plaine.
      surface: const Color(0xFFFFFBF3),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFFF7E9),
      surfaceContainer: const Color(0xFFFEF2DF),
      surfaceContainerHigh: AppTokens.cream,
      surfaceContainerHighest: const Color(0xFFF6E3C3),
      onSurface: AppTokens.night,
      onSurfaceVariant: AppTokens.rock,
      outline: const Color(0xFF6F8488),
      outlineVariant: const Color(0xFFD9D3BF),
      inverseSurface: AppTokens.night,
      onInverseSurface: AppTokens.cream,
      inversePrimary: AppTokens.sky,
    );
  }

  /// Les grands titres dans la police de l'affiche ; Montserrat prend le
  /// relais pour les caractères que Staatliches n'a pas (cyrillique…).
  ///
  /// Le reste en Montserrat, sans l'espacement de Material : il est réglé pour
  /// Roboto, plus étroite, et tronquerait les libellés de boutons.
  static TextTheme _typography(TextTheme text) {
    TextStyle? display(TextStyle? style) => style?.copyWith(
      fontFamily: AppTokens.displayFontFamily,
      fontFamilyFallback: const [AppTokens.fontFamily],
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
    );
    TextStyle? plain(TextStyle? style) => style?.copyWith(letterSpacing: 0);

    return text.copyWith(
      displayLarge: display(text.displayLarge),
      displayMedium: display(text.displayMedium),
      displaySmall: display(text.displaySmall),
      headlineLarge: display(text.headlineLarge),
      headlineMedium: display(text.headlineMedium),
      headlineSmall: display(text.headlineSmall),
      titleLarge: display(text.titleLarge),
      titleMedium: plain(text.titleMedium),
      titleSmall: plain(text.titleSmall),
      bodyLarge: plain(text.bodyLarge),
      bodyMedium: plain(text.bodyMedium),
      bodySmall: plain(text.bodySmall),
      labelLarge: plain(text.labelLarge),
      labelMedium: plain(text.labelMedium),
      labelSmall: plain(text.labelSmall),
    );
  }

  static ThemeData _build(Brightness brightness) {
    final scheme = _colorScheme(brightness);

    // Thème de départ : applique la police à toute l'échelle typographique
    // (corps, libellés, petits titres). Les `TextStyle(fontSize: …)` écrits en dur
    // dans les widgets en héritent aussi.
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: AppTokens.fontFamily,
    );
    final text = _typography(base.textTheme);

    return base.copyWith(
      textTheme: text,
      extensions: [
        brightness == Brightness.dark ? AppColors.dark : AppColors.light,
      ],

      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
        centerTitle: false,
        // La taille est écrite ici : `base.textTheme` n'en porte pas encore,
        // Material l'ajoute au moment d'afficher.
        titleTextStyle: text.titleLarge?.copyWith(fontSize: 22),
      ),

      // Tous les TextField / TextFormField : contour arrondi, couleurs
      // (repos, focus, erreur) fournies par le schéma. Un `border:` écrit
      // dans un widget remplace celui-ci : le retirer pour hériter du thème.
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(borderRadius: _borderM),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: _borderL,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),

      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: _borderL),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: _borderSheet),
      ),

      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),

      // Le corail de la route : l'action principale d'un écran et le repère
      // de l'onglet courant.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.tertiary,
        foregroundColor: scheme.onTertiary,
      ),

      tabBarTheme: TabBarThemeData(indicatorColor: scheme.tertiary),

      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: _borderM),
      ),
    );
  }
}
