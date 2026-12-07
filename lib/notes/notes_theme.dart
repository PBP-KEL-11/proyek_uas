import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const mint = Color(0xFFE9FFED);
const darkGreen = Color(0xFF244C36);
const primaryGreen = Color(0xFF347338);
const sage = Color(0xFF527A52);
const cream = Color(0xFFF5E8D2);
const lightGreen = Color(0xFFB0D287);
const noteSurface = Color(0xFFFFFEFA);

ThemeData notesTheme(BuildContext context) {
  final base = Theme.of(context);

  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: primaryGreen,
      surface: noteSurface,
    ),
    scaffoldBackgroundColor: mint,
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme)
        .apply(bodyColor: darkGreen, displayColor: darkGreen),
    appBarTheme: const AppBarTheme(
      backgroundColor: mint,
      foregroundColor: darkGreen,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: sage, fontSize: 13),
      labelStyle: const TextStyle(color: sage, fontSize: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFB8CDB5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryGreen, width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: sage),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: noteSurface,
      modalBackgroundColor: noteSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

class NoteSection extends StatelessWidget {
  final String title;
  final Widget child;

  const NoteSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: noteSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD7E5D3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class NotePhoto extends StatelessWidget {
  final String? url;
  final double height;

  const NotePhoto({super.key, this.url, this.height = 130});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: url == null
            ? _placeholder()
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return const ColoredBox(
      color: Color(0xFFCEE8C9),
      child: Center(
        child: Icon(Icons.local_florist_outlined, size: 36, color: sage),
      ),
    );
  }
}

// Format tanggal hanya untuk tampilan.
// Data yang dikirim ke API tetap yyyy-MM-dd.
String formatNoteDate(String value) {
  final date = DateTime.tryParse(value);

  if (date == null) return value;

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

class NoteCategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const NoteCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(
        color: selected ? primaryGreen : const Color(0xFFB8CDB5),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? primaryGreen : const Color(0xFFF6FAF3),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : darkGreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
