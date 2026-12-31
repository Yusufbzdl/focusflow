import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_coach_sheet.dart';
import '../widgets/athletic_widgets.dart';
import 'digital_twin_screen.dart';

/// Ekran 1 — Ana Sayfa (Merhaba Selamlaması, Bugünkü Antrenman Hero,
/// Haftalık Hedef Halkası, 3 İstatistik Kutusu ve Kişisel Öneriler)
class HomeScreen extends StatelessWidget {
  final AppState state;
  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final profile = state.userProfile;
    final todayIdx = DateTime.now().weekday - 1;
    final todayEntry = state.weeklySchedule[todayIdx];
    final weekDone = state.sessions
        .where((s) => DateTime.now().difference(s.date).inDays < 7)
        .length;
    final weekTarget = state.weeklySchedule
        .where((e) => !e.isRestDay)
        .length
        .clamp(1, 7);
    final weekPct = (weekDone / weekTarget).clamp(0.0, 1.0);

    final totalMinutes = state.sessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    final totalTons = state.sessions.fold<double>(
      0,
      (sum, s) => sum + s.totalVolume,
    );
    final estBurnedKcal = (totalMinutes * 7.5).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      children: [
        // Top Greeting Row
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                border: Border.all(color: AppColors.borderStrong, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                profile.fullName.isNotEmpty
                    ? profile.fullName[0].toUpperCase()
                    : 'S',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Merhaba, ${profile.fullName} 👋',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const Text(
                    'Daha güçlü bir sen için bugün de buradasın.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              onPressed: () => showAiCoachSheet(context, state),
              style: IconButton.styleFrom(
                side: const BorderSide(color: AppColors.borderStrong),
              ),
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Bugünkü Antrenman Hero Kartı
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.heroCardGradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderStrong),
            boxShadow: const [
              BoxShadow(
                color: Color(0x336D28D9),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.voltSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${turkishWeekdays[todayIdx]} • Bugünkü Antrenman',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.volt,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      todayEntry.isRestDay
                          ? 'Aktif Dinlenme & Mobilite'
                          : todayEntry.title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      todayEntry.isRestDay
                          ? 'Kas toparlanması için hafif yürüyüş ve esneme önerilir.'
                          : 'Sağlık profiline uygun hazır antrenman akışı.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!todayEntry.isRestDay &&
                              state.startScheduleDay(todayIdx + 1)) {
                            state.setTab(2);
                          } else {
                            state.setTab(2);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(
                          todayEntry.isRestDay
                              ? 'Programlara Git'
                              : 'Antrenmana Başla',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: RealisticBodyAvatar(
                    bodyFatPct: profile.bodyFatPct,
                    isMale: profile.isMale,
                    height: 155,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Haftalık Hedefin
        BentoCard(
          borderColor: AppColors.borderStrong,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Haftalık Hedefin',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$weekDone / $weekTarget antrenman',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: weekPct,
                        minHeight: 8,
                        backgroundColor: AppColors.bg,
                        color: AppColors.volt,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SingleMetricRing(
                progress: weekPct,
                size: 68,
                strokeWidth: 7,
                center: Text(
                  '%${(weekPct * 100).round()}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3 İstatistik Kutusu (Kalori, Süre, Toplam Ağırlık)
        Row(
          children: [
            Expanded(
              child: _StatMiniBox(
                icon: Icons.local_fire_department_rounded,
                iconColor: AppColors.orange,
                value: '$estBurnedKcal',
                label: 'Kalori (tah.)',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatMiniBox(
                icon: Icons.timer_rounded,
                iconColor: AppColors.volt,
                value: '$totalMinutes dk',
                label: 'Süre',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatMiniBox(
                icon: Icons.fitness_center_rounded,
                iconColor: AppColors.cyan,
                value: totalTons >= 1000
                    ? '${(totalTons / 1000).toStringAsFixed(1)}K kg'
                    : '${totalTons.round()} kg',
                label: 'Toplam Ağırlık',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Günlük Diyet & Su Özeti (Tek tıkla Diyet & Beslenme)
        BentoCard(
          onTap: state.openDietTab,
          borderColor: const Color(0x4438BDF8),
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
                  Icons.restaurant_rounded,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bugünkü Diyet & Su Takibi',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${state.consumedCalories} / ${state.calibratedMacros['calories']} kcal • '
                      'Su ${(state.waterMlToday / 1000).toStringAsFixed(1)} / ${(state.recommendedWaterMl / 1000).toStringAsFixed(1)} L',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.cyan),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (state.needsMonthlyUpdate || state.bodyScans.length < 2) ...[
          BentoCard(
            onTap: () => showMonthlyCalibrationModal(context, state),
            borderColor: const Color(0x55F59E0B),
            child: Row(
              children: [
                const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.orange,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    state.bodyScans.length < 2
                        ? 'İlk güncellemeni veya taramanı eklediğinde Güncel İkiz karşılaştırman açılır.'
                        : 'Aylık güncelleme zamanı! Son taramadan ${state.daysSinceLastScan} gün geçti.',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.orange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Senin İçin Öneriler
        SectionLabel(
          'Senin İçin Öneriler',
          trailing: TextButton(
            onPressed: () => state.setTab(1),
            child: const Text(
              'Tümünü Gör >',
              style: TextStyle(fontSize: 12, color: AppColors.volt),
            ),
          ),
        ),
        const SizedBox(height: 8),
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          onTap: () => showAiCoachSheet(context, state),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.voltSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.volt,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sağlığına Özel AI Programı',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.healthConditions.isEmpty
                          ? 'Hedefine uygun haftalık program taslağını oluştur.'
                          : '${profile.healthConditions.length} sağlık kısıtına uyarlı güvenli program hazır.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.volt,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatMiniBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatMiniBox({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      radius: 18,
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
