import 'package:flutter/material.dart';
import 'package:proyek_uas/models/plant.dart';
import 'package:proyek_uas/theme/tanamin_palette.dart';

/// Gambar tanaman dari Perenual dengan placeholder saat memuat atau gagal.
class PlantImage extends StatelessWidget {
  final Plant plant;
  final BoxFit fit;

  const PlantImage({super.key, required this.plant, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final url = plant.imageUrl ?? plant.thumbnailUrl;
    if (url == null || url.isEmpty) {
      return const _PlantImageFallback();
    }

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _PlantImageFallback(showProgress: true);
      },
      errorBuilder: (context, error, stackTrace) => const _PlantImageFallback(),
    );
  }
}

class _PlantImageFallback extends StatelessWidget {
  final bool showProgress;

  const _PlantImageFallback({this.showProgress = false});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [TanaminColors.mint, TanaminColors.sage],
        ),
      ),
      child: Center(
        child: showProgress
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: TanaminColors.forest,
                ),
              )
            : Icon(
                Icons.eco_outlined,
                size: 42,
                color: TanaminColors.forest.withValues(alpha: 0.45),
              ),
      ),
    );
  }
}
