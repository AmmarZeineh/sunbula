import 'package:flutter/painting.dart';

/// The palette from the approved mockups (mobile spec section 4). Feature code
/// uses these, never raw colors.
abstract final class SunbulaColors {
  /// Deep mosque green: headers, primary surfaces, the mihrab bubble.
  static const Color night = Color(0xFF0B3B2E);

  /// Actions.
  static const Color emerald = Color(0xFF136B4C);

  /// Leaf tint: quiet fills such as monograms.
  static const Color leaf = Color(0xFFE2EEE7);

  /// Cool ivory ground (not cream): the page background.
  static const Color ivory = Color(0xFFF5F7F2);

  /// Illumination gold: icons on green, the header pattern.
  static const Color gold = Color(0xFFC29A4B);

  /// Pale gold: text on green, the bubble's outer ring.
  static const Color goldPale = Color(0xFFEADBB8);

  /// Body text.
  static const Color ink = Color(0xFF10231B);

  /// Secondary text and inactive icons.
  static const Color mute = Color(0xFF5F6F67);

  /// Hairlines between rows and around cards.
  static const Color rule = Color(0xFFDCE4DF);

  /// Absence and alerts.
  static const Color rose = Color(0xFFB23A36);

  /// Rose tint: the icon tile of a failure card.
  static const Color roseTint = Color(0xFFF6E3E0);

  /// Placeholder shapes while a screen loads (shimmer).
  static const Color placeholder = Color(0xFFE3EAE5);

  /// Cards, the tab bar and other raised surfaces.
  static const Color surface = Color(0xFFFFFFFF);

  /// Placeholder text in an empty field.
  static const Color hint = Color(0xFF9AA79F);
}

/// Text styles. Reem Kufi for headings and display numbers, Readex Pro for
/// everything else. Colors are left to the theme or the widget.
abstract final class SunbulaType {
  static const String kufi = 'ReemKufi';
  static const String readex = 'ReadexPro';

  /// KFGQPC Uthmanic Script HAFS: the fallback mushaf and the basmallah.
  static const String uthmanicHafs = 'UthmanicHafs';

  /// Quran text on a mushaf page in [family] (a QPC page font, or
  /// [uthmanicHafs]) at [size], in [color]. Line height 1: the page grid
  /// gives each line its own height.
  static TextStyle mushaf(String family, double size, Color color) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: 1,
    letterSpacing: 0,
    color: color,
  );

  // Each family's own line height (ascent plus descent), which is what the
  // mockups' `line-height: normal` gives. Explicit, so Material's script
  // geometry cannot substitute its own heights; letter spacing is pinned to
  // zero for the same reason, since spacing breaks Arabic joining.
  static const double _kufiHeight = 1.5;
  static const double _readexHeight = 1.25;

  /// The app's name on the sign-in header.
  static const TextStyle brand = TextStyle(
    fontFamily: kufi,
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// The person's name greeted on the role chooser.
  static const TextStyle greeting = TextStyle(
    fontFamily: kufi,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// The title of a form card, such as تسجيل الدخول.
  static const TextStyle formTitle = TextStyle(
    fontFamily: kufi,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// The title in the arched header.
  static const TextStyle headerTitle = TextStyle(
    fontFamily: kufi,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
  );

  /// A screen title on the ivory ground.
  static const TextStyle title = TextStyle(
    fontFamily: kufi,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// The title of a large card, such as a role in the role chooser.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: kufi,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// A display number, such as a tally or a KPI.
  static const TextStyle number = TextStyle(
    fontFamily: kufi,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  static const TextStyle monogram = TextStyle(
    fontFamily: kufi,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  static const TextStyle monogramLarge = TextStyle(
    fontFamily: kufi,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: _kufiHeight,
    letterSpacing: 0,
  );

  /// A person's name in a lifted card.
  static const TextStyle nameLarge = TextStyle(
    fontFamily: readex,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );

  /// A person's name in a list row.
  static const TextStyle name = TextStyle(
    fontFamily: readex,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );

  /// Text typed into a field.
  static const TextStyle input = TextStyle(
    fontFamily: readex,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle body = TextStyle(
    fontFamily: readex,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  /// Section titles, subtitles and dates.
  static const TextStyle label = TextStyle(
    fontFamily: readex,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle labelStrong = TextStyle(
    fontFamily: readex,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );

  /// Field labels, form errors and the hint line of a large card.
  static const TextStyle small = TextStyle(
    fontFamily: readex,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  /// Secondary lines under a name, and the offline pill.
  static const TextStyle caption = TextStyle(
    fontFamily: readex,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle tab = TextStyle(
    fontFamily: readex,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle button = TextStyle(
    fontFamily: readex,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontFamily: readex,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontFamily: readex,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: _readexHeight,
    letterSpacing: 0,
  );
}

/// Spacing, in logical points.
abstract final class SunbulaSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  /// Side margin of cards and lists.
  static const double gutter = 16;

  /// Side padding inside the arched header.
  static const double headerGutter = 22;

  /// How far a lifted card rises over the header's lower edge.
  static const double liftOverlap = 14;
}

/// Corner radii, in logical points.
abstract final class SunbulaRadius {
  /// Small outlined actions in list rows.
  static const double chip = 10;

  /// Monograms, icon buttons and steps.
  static const double tile = 12;

  /// Buttons and large monograms.
  static const double button = 14;

  /// Full-width buttons and fields.
  static const double field = 16;

  /// Menus of actions, such as on the account screen.
  static const double menu = 18;

  /// Lifted cards.
  static const double card = 20;

  /// Large cards such as the role chooser's.
  static const double sheet = 22;

  /// The form card on the sign-in screens.
  static const double form = 24;

  /// Fully rounded ends.
  static const double pill = 999;
}

/// Shadows. Blur radii are converted from the mockups' CSS so the softness
/// matches (CSS blur b is a Gaussian sigma of b / 2).
abstract final class SunbulaShadows {
  /// Under a card lifted over the header: CSS `0 18px 30px -22px`, 60% night.
  static const List<BoxShadow> lifted = [
    BoxShadow(
      color: Color(0x990B3B2E),
      offset: Offset(0, 18),
      blurRadius: 25,
      spreadRadius: -22,
    ),
  ];

  /// Under the sign-in form card: CSS `0 22px 36px -26px`, 60% night.
  static const List<BoxShadow> form = [
    BoxShadow(
      color: Color(0x990B3B2E),
      offset: Offset(0, 22),
      blurRadius: 30,
      spreadRadius: -26,
    ),
  ];

  /// Under a large card such as a role in the role chooser: CSS
  /// `0 18px 30px -24px`, 60% night.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x990B3B2E),
      offset: Offset(0, 18),
      blurRadius: 25,
      spreadRadius: -24,
    ),
  ];

  /// Around a focused field: CSS `0 0 0 3px`, 12% emerald.
  static const List<BoxShadow> focusRing = [
    BoxShadow(color: Color(0x1F136B4C), spreadRadius: 3),
  ];

  /// Under the snackbar card dropped from the top: CSS
  /// `0 18px 34px -16px`, 55% of the mockup's ink (#0B231B).
  static const List<BoxShadow> snackbar = [
    BoxShadow(
      color: Color(0x8C0B231B),
      offset: Offset(0, 18),
      blurRadius: 29,
      spreadRadius: -16,
    ),
  ];

  /// Under the mihrab bubble, inside its white and pale-gold rings: CSS
  /// `0 14px 24px -10px`, 70% night.
  static const BoxShadow bubble = BoxShadow(
    color: Color(0xB30B3B2E),
    offset: Offset(0, 14),
    blurRadius: 20,
    spreadRadius: -10,
  );
}

/// The colors of recitation mistakes on the mushaf page (Task 6, approved in
/// `docs/mockups/m-class.html`): each type's ink, and its soft tint for chips.
/// Warm for mistakes in the words themselves, cooler for tajweed and
/// prompting.
abstract final class SunbulaMistakeColors {
  /// نسيان
  static const Color forgot = Color(0xFFB23A36);
  static const Color forgotSoft = Color(0xFFF6E3E0);

  /// تشكيل
  static const Color diacritics = Color(0xFF9A6B12);
  static const Color diacriticsSoft = Color(0xFFF6ECD6);

  /// لفظ
  static const Color pronunciation = Color(0xFFB0552C);
  static const Color pronunciationSoft = Color(0xFFF5E4DA);

  /// تردد
  static const Color hesitation = Color(0xFF7A6A2A);
  static const Color hesitationSoft = Color(0xFFEFEBD8);

  /// تجويد
  static const Color tajweed = Color(0xFF2F6A86);
  static const Color tajweedSoft = Color(0xFFE0ECF2);

  /// تلقين
  static const Color prompted = Color(0xFF7E3358);
  static const Color promptedSoft = Color(0xFFF1E1E9);
}
