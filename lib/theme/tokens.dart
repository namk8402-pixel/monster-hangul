import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared palette (matches the MVP CSS variables).
class AppColors {
  static const pink = Color(0xFFFF5C9A);
  static const lime = Color(0xFF5FC93C);
  static const orange = Color(0xFFFF7A3D);
  static const blue = Color(0xFF3DA5FF);
  static const sun = Color(0xFFFFC93C);
  static const purple = Color(0xFF9B6BFF);

  /// Rotating confetti / accent colors.
  static const confetti = <Color>[
    Color(0xFFFF5C9A),
    Color(0xFF5FC93C),
    Color(0xFFFF7A3D),
    Color(0xFF3DA5FF),
    Color(0xFFFFC93C),
    Color(0xFF9B6BFF),
  ];
}

/// One of the three age tracks.
enum Track { seed, sprout, tree }

extension TrackInfo on Track {
  String get key => switch (this) {
        Track.seed => 'a',
        Track.sprout => 'b',
        Track.tree => 'c',
      };
  String get nameKr => switch (this) {
        Track.seed => '씨앗',
        Track.sprout => '새싹',
        Track.tree => '큰나무',
      };
  String get nameEn => switch (this) {
        Track.seed => 'SEED',
        Track.sprout => 'SPROUT',
        Track.tree => 'TREE',
      };
  String get ageLabel => switch (this) {
        Track.seed => '3–4살 · 듣고 따라하기',
        Track.sprout => '5–6살 · 글자 조립 · 받침',
        Track.tree => '7–10살 · 문장 · 읽기 · 대화',
      };
  String get icon => switch (this) {
        Track.seed => '🌱',
        Track.sprout => '🌿',
        Track.tree => '🌳',
      };
}

/// Per-track color/theme bundle.
class TrackTheme {
  final Color primary; // dominant accent
  final Color accent; // secondary accent (e.g. speak button)
  final Color ink; // text color
  final Color bg; // background
  final Color card; // card surface
  final Color soft; // soft fill
  final Color mascot; // mascot body color
  final Color shadow; // chunky 3D shadow color
  final List<Color> bgDots; // 4 corner radial-gradient blobs

  const TrackTheme({
    required this.primary,
    required this.accent,
    required this.ink,
    required this.bg,
    required this.card,
    required this.soft,
    required this.mascot,
    required this.shadow,
    required this.bgDots,
  });

  static TrackTheme of(Track t) => switch (t) {
        Track.seed => const TrackTheme(
            primary: AppColors.pink,
            accent: AppColors.blue,
            ink: Color(0xFF2B2350),
            bg: Color(0xFFF4F0FF),
            card: Colors.white,
            soft: Color(0xFFEFEAFE),
            mascot: AppColors.pink,
            shadow: Color(0x1A2B2350),
            bgDots: [
              Color(0xFFFFE3F0),
              Color(0xFFDDF3FF),
              Color(0xFFE7FBDD),
              Color(0xFFFFF1CC),
            ],
          ),
        Track.sprout => const TrackTheme(
            primary: AppColors.lime,
            accent: AppColors.blue,
            ink: Color(0xFF2B2350),
            bg: Color(0xFFEEFBEA),
            card: Colors.white,
            soft: Color(0xFFE5F6DE),
            mascot: AppColors.lime,
            shadow: Color(0x1A2B2350),
            bgDots: [
              Color(0xFFDFF6D4),
              Color(0xFFDDF3FF),
              Color(0xFFFFE7F1),
              Color(0xFFFFF1CC),
            ],
          ),
        Track.tree => const TrackTheme(
            primary: Color(0xFF2E8FE6),
            accent: Color(0xFF2E8FE6),
            ink: Color(0xFF22314F),
            bg: Color(0xFFEAF2FD),
            card: Colors.white,
            soft: Color(0xFFDCE9FB),
            mascot: Color(0xFF2E8FE6),
            shadow: Color(0x1A22314F),
            bgDots: [
              Color(0xFFD6E7FA),
              Color(0xFFE7FBDD),
              Color(0xFFFFE7F1),
              Color(0xFFFFF1CC),
            ],
          ),
      };
}

/// Korean display font (Jua) and Latin font (Nunito), via google_fonts.
/// NOTE: google_fonts fetches+caches on first run. Bundle the .ttf files as
/// assets before a store release for guaranteed offline behavior.
TextStyle kr(
  double size, {
  Color? color,
  FontWeight? weight,
  double? height,
}) =>
    GoogleFonts.jua(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );

TextStyle en(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w800,
  double? height,
}) =>
    GoogleFonts.nunito(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );

/// The chunky 3D "stacked" shadow used everywhere in the MVP (box-shadow:0 Ny 0).
List<BoxShadow> chunky(Color shadow, {double y = 6}) =>
    [BoxShadow(color: shadow, offset: Offset(0, y), blurRadius: 0)];
