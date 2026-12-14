import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Playful Arcade / Tactile Wooden Toybox theme tokens.
class ToyboxTheme {
  ToyboxTheme._();

  static const Color birchLight = Color(0xFFFBF0DA);
  static const Color birchWarm = Color(0xFFF0D7AC);
  static const Color birchShadow = Color(0xFFE1BE85);
  static const Color walnutDark = Color(0xFF4A2C16);
  static const Color walnutMid = Color(0xFF714526);
  static const Color woodBorder = Color(0xFF9C6638);
  static const Color brassGold = Color(0xFFF59E0B);
  static const Color brassBright = Color(0xFFFBBF24);
  static const Color feltGreen = Color(0xFF16A34A);
  static const Color windSky = Color(0xFF0EA5E9);
  static const Color hazardRed = Color(0xFFDC2626);
  static const Color cardCream = Color(0xFFFFF8EC);

  static ThemeData build() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: birchLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: brassGold,
        brightness: Brightness.light,
      ).copyWith(
        primary: walnutMid,
        secondary: brassGold,
        tertiary: feltGreen,
        error: hazardRed,
        surface: cardCream,
        onSurface: walnutDark,
      ),
      textTheme: GoogleFonts.fredokaTextTheme(base.textTheme).apply(
        bodyColor: walnutDark,
        displayColor: walnutDark,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: walnutDark,
        titleTextStyle: GoogleFonts.fredoka(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: walnutDark,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: walnutMid,
          foregroundColor: cardCream,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: walnutDark, width: 1.5),
          ),
          textStyle: GoogleFonts.fredoka(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: walnutDark,
          backgroundColor: cardCream,
          side: const BorderSide(color: woodBorder, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.fredoka(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Handcrafted wooden card container with subtle bevel shadow.
class WoodCard extends StatelessWidget {
  const WoodCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = ToyboxTheme.cardCream,
    this.borderColor = ToyboxTheme.woodBorder,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x334A2C16),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}
