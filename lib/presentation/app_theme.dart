import 'package:flutter/material.dart';

ThemeData aireLibreTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF275C45),
    primary: const Color(0xFF193F30),
    onPrimary: Colors.white,
    secondary: const Color(0xFF8E491F),
    primaryContainer: const Color(0xFFE4EDD9),
    onPrimaryContainer: const Color(0xFF193F30),
    secondaryContainer: const Color(0xFFF4E4C8),
    surface: const Color(0xFFFFFEF9),
    onSurface: const Color(0xFF1F3028),
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Color(0xFFC4CEC3)),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF7F4EB),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 14, height: 1.5),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5),
      titleLarge: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.primary,
      centerTitle: false,
      toolbarHeight: 72,
      scrolledUnderElevation: 1,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: scheme.primary,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xFFE4E1D5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFFBFAF5),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFF5DEB8),
      side: const BorderSide(color: Color(0xFFBFCCBC)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFDBE2D6)),
  );
}

// En web, una etiqueta con hijos se representa como grupo, no como texto.
// Cada párrafo conserva así un nodo hoja que el lector puede recorrer.
class ReadingText extends StatelessWidget {
  const ReadingText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    ),
  );
}

class PageIntro extends StatelessWidget {
  const PageIntro(
    this.title, {
    super.key,
    required this.eyebrow,
    required this.description,
    required this.icon,
  });
  final String title;
  final String eyebrow;
  final String description;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 28),
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (constraints.maxWidth >= 500 &&
              MediaQuery.textScalerOf(context).scale(16) <= 24) ...[
            ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E2C8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: const Color(0xFF355943), size: 30),
              ),
            ),
            const SizedBox(width: 20),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReadingText(
                  eyebrow,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF80603E),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  container: true,
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                      color: Color(0xFF193F30),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ReadingText(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF586B5E),
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class InfoNote extends StatelessWidget {
  const InfoNote(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFF0EDDF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExcludeSemantics(
          child: Icon(Icons.info_outline, size: 19, color: Color(0xFF617058)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ReadingText(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF4D6051),
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.description});
  final String title;
  final String? description;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        container: true,
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      if (description != null) ...[
        const SizedBox(height: 8),
        ReadingText(description!),
      ],
      const SizedBox(height: 16),
    ],
  );
}
