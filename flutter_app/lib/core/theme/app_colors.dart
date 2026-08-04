import 'package:flutter/material.dart';

/// Central color tokens for SignaLink, matching the Figma "Mint AI" design system.
/// Never hardcode these hex values in screens/widgets — always go through
/// Theme.of(context) so light/dark mode stays free.
class AppColors {
  AppColors._();

  // ---- Primary palette ----
  static const Color primary = Color(0xFF4FD1C5); // Mint Teal
  static const Color primaryDark = Color(0xFF2C7A7B); // Deep Teal
  static const Color secondary = Color(0xFF81E6D9); // Soft Aqua
  static const Color accentMint = Color(0xFFA7F3D0); // Fresh Mint

  // ---- Light theme surfaces ----
  // Deliberately a visible mint-tinted wash, not near-white — a flat white
  // background made the light theme read as bland/washed out next to the
  // dark theme's rich navy. White cards then "float" on top of this tint.
  static const Color lightBackground = Color(0xFFE8F7F3); // Mint Wash
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFDCEEE8);
  static const Color lightTextPrimary = Color(0xFF122320); // Deep Teal-Slate
  static const Color lightTextSecondary = Color(0xFF4F7972); // Muted Teal-Gray

  // Light-mode equivalents of the fixed-dark tokens below — used by the
  // screens that used to hardcode AppColors.darkXxx regardless of the
  // app's theme toggle (Home/Settings/Help/Profile/Learn Signs/bottom
  // nav), so those screens now genuinely flip with light/dark mode
  // instead of staying stuck looking dark.
  static const Color lightTextMuted = Color(0xFF5B837C);
  static const Color lightIconContainer = Color(0xFFDCF3EC);

  // ---- Dark theme surfaces ----
  static const Color darkBackground = Color(0xFF07192F); // Dark Navy
  static const Color darkSurface = Color(0xFF1E293B); // Dark Card
  static const Color darkCard = Color(0xFF1C2D43);
  static const Color darkDivider = Color(0xFF2A374B);
  static const Color darkPrimary = Color(
    0xFF62DCC3,
  ); // Mint (dark mode variant)
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF8A9BB1);

  // Muted label/subtitle shade used on the fixed-dark Home/Settings/nav
  // screens (greetings, card labels, subtitles) — lighter than
  // darkTextSecondary, a deliberately distinct shade for this design.
  static const Color darkTextMuted = Color(0xFFBAC0C6);

  // ---- Bottom nav (custom widget, not Flutter's BottomNavigationBarTheme) ----
  static const Color navBackground = Color(0xFF10243B);
  static const Color navInactive = Color(0xFF808C99);
  static const Color lightNavBackground = Color(0xFFFFFFFF);
  static const Color lightNavInactive = Color(0xFF8FA9A3);

  // Fixed icon-chip background used by Home's FEATURES tiles — deliberately
  // not accent-tinted like other icon chips, per the "Mint AI" spec.
  static const Color darkIconContainer = Color(0xFF152033);

  // Dedicated accents for Home's stat cards / feature tiles. Kept separate
  // from AppStatusColors.success/warning (used by ConfidenceBar etc.
  // elsewhere) since these are a visually distinct shade specified for
  // this screen only — changing them would unintentionally recolor
  // confidence bars and other status UI app-wide.
  static const Color statAccentGreen = Color(0xFF04D89A);
  static const Color featureAccentOrange = Color(0xFFF3A739);

  // Home header avatar background.
  static const LinearGradient avatarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF62DCC3), Color(0xFF0EAA92)],
  );

  // ---- Status colors (shared across themes) ----
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Deliberately theme-independent near-black backdrop for camera/photo
  // viewing surfaces (Recognition preview, captured-frame zoom view) — a
  // photo viewfinder should stay dark regardless of light/dark app theme.
  static const Color cameraBackdrop = Color(0xFF10151F);

  // ---- Gradients ----
  // Onboarding/Splash background gradient: lighter cyan-teal at the top,
  // deepening to dark teal toward the bottom.
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5FDEC4), Color(0xFF071F27)],
  );

  // Hero gradient CTA card: Model Information's MobileNetV2 card. A 3-stop
  // gradient reads richer/more premium than a flat 2-color diagonal while
  // staying entirely within the existing mint-teal palette.
  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, primary, primaryDark],
  );
}
