import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'athletic_widgets.dart';

/// PDF Section 6 — Paketler, Premium İçerikler ve Önerilen Fiyatlandırma Taslağı
class PackagesSection extends StatelessWidget {
  final AppState state;
  const PackagesSection({super.key, required this.state});

  static const _tiers = [
    (
      id: 'free',
      name: 'Başlangıç (Ücretsiz)',
      price: '0 TL / ay',
      yearly: '',
      features:
          'Temel hareket kütüphanesi, manuel set/kg kaydı, standart dinlenme sayacı ve temel kas haritası.',
      accent: AppColors.textSecondary,
    ),
    (
      id: 'pro_3d',
      name: 'Pro 3D',
      price: '249 TL / ay',
      yearly: 'Yıllık: 2.390 TL',
      features:
          'Beyaz sinematik 3D dijital ikiz, ayda 1 fotoğraf & ölçü güncelleme, tam kas/biyomekanik etki, akıllı yüklenme ve otomatik makro.',
      accent: AppColors.cyan,
    ),
    (
      id: 'elite',
      name: 'Elite Güç',
      price: '449 TL / ay',
      yearly: 'Yıllık: 4.290 TL',
      features:
          'Pro 3D’nin tamamı + gelişmiş hareket form skoru, detaylı 3D simetri & aylık kıyaslama raporları, sınırsız özel şablon ve öğün planı.',
      accent: AppColors.volt,
    ),
    (
      id: 'coaching',
      name: 'Özel Koçluk (1’e 1)',
      price: '2.490 TL / ay',
      yearly: 'Sınırlı kontenjan',
      features:
          'Elite Güç + atanmış özel koç ile haftalık mesaj/görüşme, hareket videosu üzerinden birebir form düzeltme ve özel diyet-antrenman planı.',
      accent: AppColors.coral,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Paketler & Üyelik Kademeleri (Taslak)'),
        const SizedBox(height: 10),
        ..._tiers.map((t) {
          final active = state.activePlanTier == t.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BentoCard(
              borderColor:
                  active ? t.accent.withValues(alpha: 0.7) : AppColors.border,
              onTap: () => state.setPlanTier(t.id),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t.name,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: t.accent == AppColors.textSecondary
                              ? AppColors.textPrimary
                              : t.accent,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            t.price,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (t.yearly.isNotEmpty)
                            Text(
                              t.yearly,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.features,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (active) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: t.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'AKTİF TASLAK PAKET',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: t.accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
