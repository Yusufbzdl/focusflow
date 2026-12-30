import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import 'coaching_screen.dart';
import 'digital_twin_screen.dart';

/// Ekran 8 — Profil, Başarımlar, Sağlık & Gizlilik Özeti ve Koçluk Merkezi
class ProfileScreen extends StatefulWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showCoachingCenter = false;

  @override
  Widget build(BuildContext context) {
    if (_showCoachingCenter) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _showCoachingCenter = false),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Profile Dön'),
                ),
                const Spacer(),
                const Text(
                  'Koçluk & Video Analiz',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          Expanded(child: CoachingScreen(state: widget.state)),
        ],
      );
    }

    final state = widget.state;
    final p = state.userProfile;
    final totalKg = state.sessions.fold<double>(
      0,
      (sum, s) => sum + s.totalVolume,
    );
    final activeDays = state.sessions
        .map((s) => '${s.date.year}-${s.date.month}-${s.date.day}')
        .toSet()
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        // Top Settings Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Profilim',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            IconButton.outlined(
              tooltip: 'Profil, Sağlık Kısıtları & Gizlilik',
              onPressed: () => showProfileSettingsModal(context, state),
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.borderStrong),
              ),
              icon: const Icon(Icons.settings_outlined, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Glowing Cosmic Avatar Header
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          child: Column(
            children: [
              RealisticBodyAvatar(
                bodyFatPct: p.bodyFatPct,
                isMale: p.isMale,
                height: 185,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    p.fullName,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.volt,
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'Seviye ${(state.sessions.length + 1)} • ${p.goal == 'fat_loss' ? 'Yağ Yakımı' : p.goal == 'strength' ? 'Güç' : 'Hipertrofi'}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3 Profile Stats
        Row(
          children: [
            Expanded(
              child: _ProfileStat('${state.sessions.length}', 'Antrenman'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ProfileStat(
                totalKg >= 1000
                    ? '${(totalKg / 1000).toStringAsFixed(1)}K kg'
                    : '${totalKg.round()} kg',
                'Toplam Ağırlık',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: _ProfileStat('$activeDays Gün', 'Aktif')),
          ],
        ),
        const SizedBox(height: 18),

        // Başarımlar
        const SectionLabel('Başarımlar'),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            _BadgeMedal(Icons.emoji_events_rounded, AppColors.gold, true),
            _BadgeMedal(Icons.fitness_center_rounded, AppColors.volt, true),
            _BadgeMedal(
              Icons.local_fire_department_rounded,
              AppColors.orange,
              true,
            ),
            _BadgeMedal(Icons.shield_rounded, AppColors.emerald, true),
            _BadgeMedal(Icons.star_rounded, AppColors.cyan, false),
          ],
        ),
        const SizedBox(height: 18),

        // Sağlık Kısıtları & KVKK Gizlilik Kartı
        BentoCard(
          borderColor: p.healthConditions.isNotEmpty
              ? const Color(0x66F59E0B)
              : AppColors.border,
          onTap: () => showProfileSettingsModal(context, state),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x22F59E0B),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sağlık Kısıtları & Gizlilik',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.healthConditions.isEmpty
                          ? 'Kısıt yok • Fotoğraflar özel • KVKK veri kontrolü'
                          : p.healthConditions
                              .map((c) => healthConditionLabels[c])
                              .join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Koçluk Merkezi & Form Video Analizi
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          onTap: () => setState(() => _showCoachingCenter = true),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.voltSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.video_camera_back_rounded,
                  color: AppColors.volt,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1-on-1 Koçluk & Form Video Analizi',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Video yükle, koç geri bildirimi ve paketleri yönet.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.volt),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  const _ProfileStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      radius: 16,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeMedal extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool unlocked;
  const _BadgeMedal(this.icon, this.color, this.unlocked);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: unlocked ? color.withValues(alpha: 0.16) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked ? color.withValues(alpha: 0.5) : AppColors.border,
        ),
      ),
      child: Icon(
        icon,
        color: unlocked ? color : AppColors.textMuted,
        size: 26,
      ),
    );
  }
}
