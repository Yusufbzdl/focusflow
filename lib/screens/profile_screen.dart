import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/fitness_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/packages_section.dart';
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
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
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
            FilledButton.tonalIcon(
              onPressed: () => showProfileSettingsModal(context, state),
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: const Text('Düzenle'),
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
                waistCm: p.waistCm,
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

        // Görünüm & Erişilebilirlik (PDF Bölüm 3 & 13: Açık Tema + Hareket Azaltma)
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Görünüm & Erişilebilirlik'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  'Koyu Tema',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  state.isDarkTheme
                      ? 'Koyu uzay-mor tema aktif'
                      : 'Açık tema aktif',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                value: state.isDarkTheme,
                activeThumbColor: AppColors.volt,
                onChanged: state.setDarkTheme,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: const Text(
                  'Hareketleri Azalt',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Erişilebilirlik için geçiş animasyonlarını kapatır',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                value: state.reduceMotion,
                activeThumbColor: AppColors.volt,
                onChanged: state.setReduceMotion,
              ),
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
        const SizedBox(height: 12),

        // İsteğe Bağlı Program & Yedek Paylaşımı (PDF Bölüm 10)
        BentoCard(
          onTap: () async {
            final backup = state.exportBackupJson();
            await Clipboard.setData(ClipboardData(text: backup));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Antrenman yedeğin ve programların panoya kopyalandı (fotoğraf/sağlık verisi hariç).',
                  ),
                ),
              );
            }
          },
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.cyanSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.share_rounded,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Program & Yedek Paylaşımı',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'İsteğe bağlı: sadece program ve antrenman geçmişini panoya kopyalar.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.copy_rounded, size: 18, color: AppColors.cyan),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Görsel Ekran 8: Premium Üyelik & Paketler Kartı
        BentoCard(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D1E0E), Color(0xFF1A1228)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderColor: const Color(0x66FBBF24),
          onTap: () => _showPackagesModal(context, state),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x22FBBF24),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Premium Üyelik',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Aktif plan: ${state.activePlanTier.toUpperCase()} • Daha fazlasını keşfet!',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Text(
                    'Yükselt',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: state.signOutToOnboarding,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Hesap Değiştir / Giriş Ekranına Dön'),
          ),
        ),
      ],
    );
  }

  void _showPackagesModal(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.82,
        maxChildSize: 0.94,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            PackagesSection(state: state),
          ],
        ),
      ),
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
