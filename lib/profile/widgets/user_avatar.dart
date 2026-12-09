import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:proyek_uas/profile/models/user.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';

/// Avatar lingkaran: foto dari backend kalau ada, kalau tidak huruf pertama.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.size = 44,
    this.borderColor,
  });

  final User? user;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final photo = user?.photo;

    final letter = Center(
      child: Text(
        user?.initial ?? 'U',
        style: GoogleFonts.poppins(
          fontSize: size * 0.45,
          fontWeight: FontWeight.w700,
          color: TanaminColors.deepForest,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFBFE3C0),
        border: Border.all(
          color: borderColor ?? Colors.transparent,
          width: borderColor == null ? 0 : 2,
        ),
      ),
      child: photo == null
          ? letter
          : ClipOval(
              child: Image.network(
                photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => letter,
              ),
            ),
    );
  }
}
