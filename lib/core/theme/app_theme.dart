// ============================================================
// FILE: lib/core/theme/app_theme.dart
// DESCRIZIONE: Design System completo della Food App
//
// 🎨 COME CAMBIARE I COLORI:
// Ogni colore ha un nome descrittivo e un commento che spiega
// dove viene usato. Per cambiare un colore, modifica solo
// il valore hex corrispondente — si aggiornerà ovunque.
//
// ESEMPIO:
// Vuoi cambiare il colore primario da arancione a blu?
// Cambia solo: static const Color primary = Color(0xFFFF6B35);
// Con:         static const Color primary = Color(0xFF0984E3);
// ============================================================

import 'package:flutter/material.dart';

// ============================================================
// 🎨 PALETTE COLORI
// ============================================================
class AppColors {
  // ----------------------------------------------------------
  // COLORI PRINCIPALI
  // Usati per bottoni, CTA, elementi interattivi principali
  // ----------------------------------------------------------

  /// Arancione vivace — Colore primario dell'app
  /// Usato in: bottoni principali, icona app, login screen
  static const Color primary = Color(0xFFFF6B35);

  /// Arancione chiaro — Variante chiara del primario
  /// Usato in: gradienti, hover states
  static const Color primaryLight = Color(0xFFFF8C42);

  /// Arancione molto chiaro — Sfondo tinto primario
  /// Usato in: chip, badge, sfondi sezione ricette
  static const Color primarySurface = Color(0xFFFFF5F0);

  // ----------------------------------------------------------
  // COLORI PER SEZIONE
  // Ogni sezione dell'app ha il suo colore identitario
  // ----------------------------------------------------------

  /// Turchese — Colore sezione Dispensa
  /// Usato in: header dispensa, icone alimenti, badge nutrienti
  static const Color pantryColor = Color(0xFF4ECDC4);
  static const Color pantryColorDark = Color(0xFF45B649);
  static const Color pantryColorSurface = Color(0xFFF0FFFE);

  /// Arancione — Colore sezione Ricette
  /// Usato in: header ricette, card ricette, badge passi
  static const Color recipeColor = Color(0xFFFF6B35);
  static const Color recipeColorDark = Color(0xFFFFE66D);
  static const Color recipeColorSurface = Color(0xFFFFF5F0);

  /// Viola — Colore sezione Piano Nutrizionale
  /// Usato in: header piano, card giorni, badge pasti
  static const Color mealPlanColor = Color(0xFFA29BFE);
  static const Color mealPlanColorDark = Color(0xFF6C5CE7);
  static const Color mealPlanColorSurface = Color(0xFFF5F0FF);

  /// Rosa — Colore sezione Lista Spesa
  /// Usato in: header spesa, item spesa, checkbox
  static const Color shoppingColor = Color(0xFFFD79A8);
  static const Color shoppingColorDark = Color(0xFFE84393);
  static const Color shoppingColorSurface = Color(0xFFFFF0F6);

  /// Giallo/Arancio — Colore sezione Profilo
  /// Usato in: header profilo, avatar, badge premium
  static const Color profileColor = Color(0xFFFDCB6E);
  static const Color profileColorDark = Color(0xFFE17055);
  static const Color profileColorSurface = Color(0xFFFFFBF0);

  // ----------------------------------------------------------
  // COLORI NUTRIZIONALI
  // Usati nei grafici e nei chip dei valori nutrizionali
  // ----------------------------------------------------------

  /// Arancione — Calorie
  static const Color caloriesColor = Color(0xFFFF6B35);
  static const Color caloriesSurface = Color(0xFFFFF5F0);

  /// Turchese — Proteine
  static const Color proteinsColor = Color(0xFF4ECDC4);
  static const Color proteinsSurface = Color(0xFFF0FFFE);

  /// Giallo — Carboidrati
  static const Color carbsColor = Color(0xFFFDCB6E);
  static const Color carbsSurface = Color(0xFFFFFBF0);

  /// Viola — Grassi
  static const Color fatsColor = Color(0xFFA29BFE);
  static const Color fatsSurface = Color(0xFFF5F0FF);

  /// Verde — Fibre
  static const Color fiberColor = Color(0xFF45B649);
  static const Color fiberSurface = Color(0xFFF0FDF4);

  // ----------------------------------------------------------
  // COLORI NEUTRI
  // Usati per sfondi, testi e separatori
  // ----------------------------------------------------------

  /// Sfondo principale dell'app
  static const Color background = Color(0xFFFAFAFA);

  /// Sfondo delle card e componenti
  static const Color surface = Color(0xFFFFFFFF);

  /// Sfondo secondario (input, chip disattivati)
  static const Color surfaceSecondary = Color(0xFFF0F0F0);

  /// Testo principale
  static const Color textPrimary = Color(0xFF2D3436);

  /// Testo secondario (sottotitoli, hint)
  static const Color textSecondary = Color(0xFF636E72);

  /// Testo disabilitato
  static const Color textDisabled = Color(0xFFB2BEC3);

  /// Separatori e bordi
  static const Color divider = Color(0xFFEEEEEE);

  // ----------------------------------------------------------
  // COLORI STATO
  // ----------------------------------------------------------

  /// Verde — Successo, conferma
  static const Color success = Color(0xFF45B649);
  static const Color successSurface = Color(0xFFF0FDF4);

  /// Rosso — Errore, eliminazione
  static const Color error = Color(0xFFE84393);
  static const Color errorSurface = Color(0xFFFFF0F6);

  /// Giallo — Avviso, attenzione
  static const Color warning = Color(0xFFFFE66D);
  static const Color warningSurface = Color(0xFFFFFDE7);

  // ----------------------------------------------------------
  // GRADIENTI PREDEFINITI
  // Usati per header, bottoni e sfondi decorativi
  // ----------------------------------------------------------

  /// Gradiente primario — Bottoni principali, CTA
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Dispensa
  static const LinearGradient pantryGradient = LinearGradient(
    colors: [pantryColor, pantryColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Ricette
  static const LinearGradient recipeGradient = LinearGradient(
    colors: [recipeColor, recipeColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Piano Nutrizionale
  static const LinearGradient mealPlanGradient = LinearGradient(
    colors: [mealPlanColor, mealPlanColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Lista Spesa
  static const LinearGradient shoppingGradient = LinearGradient(
    colors: [shoppingColor, shoppingColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Profilo
  static const LinearGradient profileGradient = LinearGradient(
    colors: [profileColor, profileColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradiente Home
  static const Color homeColor = Color(0xFF6C5CE7);
  static const Color homeColorDark = Color(0xFFA29BFE);
  static const Color homeColorSurface = Color(0xFFF5F0FF);

  static const LinearGradient homeGradient = LinearGradient(
    colors: [homeColor, homeColorDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ============================================================
// 🔤 TIPOGRAFIA
// ============================================================
class AppTextStyles {
  // ----------------------------------------------------------
  // TITOLI — Font: Poppins
  // ----------------------------------------------------------

  /// Titolo grande — Es. "La tua Dispensa"
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  /// Titolo medio — Es. "Piano Nutrizionale"
  static const TextStyle displayMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// Titolo piccolo — Es. "Colazione"
  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ----------------------------------------------------------
  // TESTI — Font: Poppins
  // ----------------------------------------------------------

  /// Testo grande — Es. Nome alimento
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  /// Testo medio — Es. Descrizione ricetta
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.5,
  );

  /// Testo piccolo — Es. Calorie, hint
  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  // ----------------------------------------------------------
  // LABEL — Font: Poppins Bold
  // ----------------------------------------------------------

  /// Label grande — Es. Bottone primario
  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.surface,
    height: 1.2,
  );

  /// Label medio — Es. Badge, chip
  static const TextStyle labelMedium = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  /// Label piccolo — Es. Categorie uppercase
  static const TextStyle labelSmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textDisabled,
    letterSpacing: 1.0,
    height: 1.2,
  );
}

// ============================================================
// 📐 DIMENSIONI E SPAZIATURE
// ============================================================
class AppSizes {
  // Padding
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Border radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 20.0;
  static const double radiusXL = 28.0;
  static const double radiusFull = 999.0;

  // Icone
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;

  // Card
  static const double cardElevation = 0.0;
  static const double cardRadius = 20.0;
}

// ============================================================
// 🎨 TEMA FLUTTER PRINCIPALE
// ============================================================
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',

      // Schema colori
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.pantryColor,
        surface: AppColors.surface,
        error: AppColors.error,
      ),

      // Sfondo
      scaffoldBackgroundColor: AppColors.background,

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.displaySmall,
      ),

      // Card
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: AppSizes.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        ),
        shadowColor: Colors.black.withOpacity(0.08),
      ),

      // Bottone primario
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingL,
            vertical: AppSizes.paddingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      ),

      // Bottone outline
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.divider, width: 2),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingL,
            vertical: AppSizes.paddingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusL),
          ),
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          borderSide: const BorderSide(color: AppColors.divider, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          borderSide: const BorderSide(color: AppColors.divider, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontFamily: 'Poppins',
        ),
        hintStyle: const TextStyle(
          color: AppColors.textDisabled,
          fontFamily: 'Poppins',
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textDisabled,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
      ),
    );
  }
}
