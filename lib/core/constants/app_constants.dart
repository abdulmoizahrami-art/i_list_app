import 'package:flutter/material.dart';

/// Border radius values used throughout the app.
abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 50;
}

/// Spacing values between widgets.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 40;

  // Horizontal spacing
  static const SizedBox xsW = SizedBox(width: xs);
  static const SizedBox smW = SizedBox(width: sm);
  static const SizedBox mdW = SizedBox(width: md);
  static const SizedBox lgW = SizedBox(width: lg);
  static const SizedBox xlW = SizedBox(width: xl);
  static const SizedBox xxlW = SizedBox(width: xxl);

  // Vertical spacing
  static const SizedBox xsH = SizedBox(height: xs);
  static const SizedBox smH = SizedBox(height: sm);
  static const SizedBox mdH = SizedBox(height: md);
  static const SizedBox lgH = SizedBox(height: lg);
  static const SizedBox xlH = SizedBox(height: xl);
  static const SizedBox xxlH = SizedBox(height: xxl);
}

/// Padding values used throughout the app.
abstract final class AppPadding {
  // All sides
  static const EdgeInsets xs = EdgeInsets.all(AppSpacing.xs);
  static const EdgeInsets sm = EdgeInsets.all(AppSpacing.sm);
  static const EdgeInsets md = EdgeInsets.all(AppSpacing.md);
  static const EdgeInsets lg = EdgeInsets.all(AppSpacing.lg);
  static const EdgeInsets xl = EdgeInsets.all(AppSpacing.xl);
  static const EdgeInsets xxl = EdgeInsets.all(AppSpacing.xxl);

  // Horizontal
  static const EdgeInsets horizontalSm = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
  );
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );
  static const EdgeInsets horizontalLg = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );
  static const EdgeInsets horizontalXl = EdgeInsets.symmetric(
    horizontal: AppSpacing.xl,
  );

  // Vertical
  static const EdgeInsets verticalSm = EdgeInsets.symmetric(
    vertical: AppSpacing.sm,
  );
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(
    vertical: AppSpacing.md,
  );
  static const EdgeInsets verticalLg = EdgeInsets.symmetric(
    vertical: AppSpacing.lg,
  );
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(
    vertical: AppSpacing.xl,
  );
}

/// Shared preference keys.
abstract final class PrefKeys {
  static const String onboardingComplete = 'onboarding_complete';
  static const String walletCurrency = 'wallet_currency';
  static const String themeMode = 'theme_mode';
}

/// Currency configuration.
abstract final class MoneyConfig {
  /// Afghani is stored in pul (1 AFN = 100 pul).
  static const int scale = 100;
  static const String defaultSymbol = '؋';
}

/// Page sizes for infinite-scroll lists.
abstract final class AppPagination {
  static const int listsPageSize = 8;
  static const int walletPageSize = 20;
  static const double loadMoreExtent = 280;
}

/// Official iFinaX and iCatalog destinations.
abstract final class IfinaxLinks {
  static final Uri website = Uri.parse('https://ifinax.com');
  static final Uri catalog = Uri.parse('https://catalog.ifinax.com');
  static final Uri playStore = Uri.parse(
    'https://play.google.com/store/search?q=iFinaX&c=apps',
  );
  static final Uri appStore = Uri.parse(
    'https://apps.apple.com/search?term=iFinaX',
  );
}

/// Image storage configuration.
abstract final class ImageConfig {
  static const String imagesFolder = 'images';
  static const double maxDimension = 1280;
  static const int quality = 80;
}
