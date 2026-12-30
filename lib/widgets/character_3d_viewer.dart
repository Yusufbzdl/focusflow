import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../theme/app_theme.dart';

/// Interactive 360° 3D Character Viewer powered by Google `<model-viewer>`.
///
/// Provide a real `.glb` asset path (e.g. `assets/models/athlete.glb`) or
/// HTTPS CORS-enabled URL via [glbSrc] to render an animated 3D human character.
class Character3DViewer extends StatelessWidget {
  final String? glbSrc;
  final String title;
  final String subtitle;
  final double height;
  final VoidCallback? onOpenAtlas;

  const Character3DViewer({
    super.key,
    this.glbSrc,
    this.title = '3D Atletik Karakter',
    this.subtitle = '360° döndür • Yakınlaştır • Formu incele',
    this.height = 300,
    this.onOpenAtlas,
  });

  @override
  Widget build(BuildContext context) {
    final src = glbSrc;

    // Real 3D GLB rendering when a character model asset/URL is supplied.
    if (src != null && src.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Stack(
            children: [
              ModelViewer(
                src: src,
                alt: title,
                ar: !kIsWeb,
                autoRotate: true,
                autoPlay: true,
                cameraControls: true,
                backgroundColor: AppColors.bg,
              ),
              Positioned(
                left: 14,
                bottom: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xCC090B0E),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.threed_rotation_rounded,
                          size: 14, color: AppColors.volt),
                      SizedBox(width: 6),
                      Text(
                        '360° Etkileşimli',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Honest, clean setup card when custom 3D `.glb` model isn't added yet.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x3300E5FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.cyanSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.view_in_ar_rounded,
              color: AppColors.cyan,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '3D KARAKTER ALTYAPISI HAZIR',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'model_viewer_plus kuruldu. Özel .glb kaslı karakter dosyasını eklediğinizde burada 360° animasyonlu olarak oynar.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onOpenAtlas != null)
            IconButton(
              onPressed: onOpenAtlas,
              icon: const Icon(Icons.chevron_right_rounded,
                  color: AppColors.cyan),
            ),
        ],
      ),
    );
  }
}
