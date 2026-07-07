import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Color Palette: Inspired by Zinnia / Paper ──
  static const Color cream = Color(0xFFFFF8F0);
  static const Color warmPaper = Color(0xFFFDF3E7);
  static const Color agedPaper = Color(0xFFF2E8D5);
  static const Color darkWood = Color(0xFF3C2415);
  static const Color mediumWood = Color(0xFF5C3A21);
  static const Color ink = Color(0xFF2C2416);
  static const Color softInk = Color(0xFF5C4A3A);
  static const Color fadedInk = Color(0xFF8C7A6A);

  // Accent jewel tones for covers
  static const Color sageGreen = Color(0xFF8BA888);
  static const Color dustyRose = Color(0xFFC9A9A6);
  static const Color frenchBlue = Color(0xFF8AA4BC);
  static const Color lavender = Color(0xFFB8A9C9);
  static const Color terracotta = Color(0xFFC4956A);
  static const Color mustard = Color(0xFFD4B872);
  static const Color slate = Color(0xFF7A8B8B);
  static const Color blush = Color(0xFFE8C9C0);

  // Gold accents
  static const Color gold = Color(0xFFD4A843);
  static const Color goldLight = Color(0xFFE8CD7A);

  // Decorative colors
  static const Color washiPink = Color(0xCCF0D0D0);
  static const Color washiMint = Color(0xCCC8E0D0);
  static const Color washiBlue = Color(0xCCD0D8F0);
  static const Color washiYellow = Color(0xCCF0ECD0);
  static const Color washiLavender = Color(0xCCDDD0F0);
  static const Color washiCoral = Color(0xCCF0D0C8);
  static const Color dividerColor = Color(0xFFE0D5C8);

  static const List<Color> washiTapes = [
    washiPink, washiMint, washiBlue, washiYellow, washiLavender, washiCoral,
  ];

  // Cover design presets
  static const List<Map<String, dynamic>> coverDesigns = [
    {
      'name': '经典皮革',
      'color': '#8B6F5E',
      'accent': '#D4A843',
      'pattern': 'leather',
      'textColor': '#FFFFFF',
    },
    {
      'name': '森林绿',
      'color': '#6B8F71',
      'accent': '#D4A843',
      'pattern': 'floral',
      'textColor': '#FFFFFF',
    },
    {
      'name': '樱花粉',
      'color': '#D4A0A0',
      'accent': '#FFFFFF',
      'pattern': 'dots',
      'textColor': '#FFFFFF',
    },
    {
      'name': '深海蓝',
      'color': '#5C7A9A',
      'accent': '#E8CD7A',
      'pattern': 'stripes',
      'textColor': '#FFFFFF',
    },
    {
      'name': '薰衣草',
      'color': '#A090B8',
      'accent': '#FFD700',
      'pattern': 'botanical',
      'textColor': '#FFFFFF',
    },
    {
      'name': '复古牛皮',
      'color': '#C4A882',
      'accent': '#5C3A21',
      'pattern': 'leather',
      'textColor': '#3C2415',
    },
    {
      'name': '奶油黄',
      'color': '#E8D5A0',
      'accent': '#8B6F5E',
      'pattern': 'gingham',
      'textColor': '#5C3A21',
    },
    {
      'name': '烟灰蓝',
      'color': '#A0B0C0',
      'accent': '#FFFFFF',
      'pattern': 'marbled',
      'textColor': '#2C2416',
    },
  ];

  // Page backgrounds
  static const List<Map<String, dynamic>> pagePapers = [
    {'name': '奶油纸', 'color': '#FFFDF5'},
    {'name': '牛皮纸', 'color': '#F5EAD5'},
    {'name': '纯白', 'color': '#FFFFFF'},
    {'name': '淡粉', 'color': '#FFF5F5'},
    {'name': '薄荷绿', 'color': '#F5FFF8'},
    {'name': '淡蓝', 'color': '#F5F8FF'},
  ];

  // Sticker presets
  static const List<Map<String, dynamic>> stickerPresets = [
    {'icon': Icons.favorite, 'label': '爱心', 'color': '#E57373'},
    {'icon': Icons.star, 'label': '星星', 'color': '#FFD54F'},
    {'icon': Icons.local_cafe, 'label': '咖啡', 'color': '#8D6E63'},
    {'icon': Icons.flight, 'label': '旅行', 'color': '#64B5F6'},
    {'icon': Icons.music_note, 'label': '音乐', 'color': '#BA68C8'},
    {'icon': Icons.camera_alt, 'label': '拍照', 'color': '#4DB6AC'},
    {'icon': Icons.wb_sunny, 'label': '晴天', 'color': '#FFB74D'},
    {'icon': Icons.park, 'label': '自然', 'color': '#81C784'},
    {'icon': Icons.shopping_bag, 'label': '购物', 'color': '#FF8A65'},
    {'icon': Icons.restaurant, 'label': '美食', 'color': '#F06292'},
    {'icon': Icons.bookmark, 'label': '书签', 'color': '#90A4AE'},
    {'icon': Icons.push_pin, 'label': '图钉', 'color': '#EF5350'},
  ];

  static Color hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  static String colorToHex(Color c) {
    return '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  /// Material theme
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: terracotta,
        primary: terracotta,
        surface: cream,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: GoogleFonts.notoSerifTextTheme(
        TextTheme(
          headlineLarge: const TextStyle(
            color: ink,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
          headlineMedium: const TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
          titleLarge: const TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: const TextStyle(
            color: softInk,
            fontSize: 16,
            height: 1.6,
          ),
          bodyMedium: const TextStyle(
            color: softInk,
            fontSize: 14,
            height: 1.5,
          ),
          labelLarge: const TextStyle(
            color: ink,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

/// Draws a paper texture overlay
class PaperTexturePainter extends CustomPainter {
  final Color paperColor;
  PaperTexturePainter({this.paperColor = AppTheme.warmPaper});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..style = PaintingStyle.fill;

    // Paper base
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = paperColor,
    );

    // Subtle fiber texture
    for (int i = 0; i < 400; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final opacity = rng.nextDouble() * 0.04;
      paint.color = Color.fromRGBO(139, 119, 90, opacity);
      final w = rng.nextDouble() * 3 + 0.5;
      final h = rng.nextDouble() * 1.5;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);
    }

    // Edge darkening (vignette)
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.9,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.04),
          Colors.black.withValues(alpha: 0.08),
        ],
        stops: const [0.5, 0.85, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignettePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Draws a leather-like texture for notebook covers
class LeatherTexturePainter extends CustomPainter {
  final Color baseColor;
  LeatherTexturePainter({required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(7);
    final paint = Paint()..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = baseColor);

    // Grain pattern
    for (int i = 0; i < 600; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final alpha = (rng.nextDouble() * 30).round();
      paint.color = Color.fromARGB(alpha, 0, 0, 0);
      canvas.drawCircle(Offset(x, y), rng.nextDouble() * 2.5, paint);
    }

    // Highlight strip (like leather shine)
    final highlight = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.08),
          Colors.transparent,
          Colors.white.withValues(alpha: 0.04),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), highlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Draws a fabric/linen texture
class LinenTexturePainter extends CustomPainter {
  final Color baseColor;
  LinenTexturePainter({required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(13);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = baseColor,
    );

    // Horizontal weave lines
    final hPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 6) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), hPaint);
    }

    // Vertical weave lines (slightly offset)
    final vPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.04)
      ..strokeWidth = 0.8;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), vPaint);
    }

    // Subtle cross-hatch dots
    for (int i = 0; i < 300; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final alpha = rng.nextDouble() * 15;
      canvas.drawCircle(Offset(x, y), 0.5, Paint()..color = Color.fromARGB(alpha.round(), 0, 0, 0));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
