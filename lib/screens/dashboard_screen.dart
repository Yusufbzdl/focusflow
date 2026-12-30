import 'package:flutter/material.dart';
import '../data/muscles_data.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/character_3d_viewer.dart';

class DashboardScreen extends StatelessWidget {
  final AppState state;
  const DashboardScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final sessions = state.sessions;
    final lastSession = sessions.isNotEmpty ? sessions.first : null;
    final lastVol = lastSession?.totalVolume ?? 0;
    final today = DateTime.now();
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - DateTime.monday));
    final weeklySessions = sessions
        .where((s) => !s.date.isBefore(weekStart))
        .toList();
    final weekVolumes = weeklySessions
        .take(6)
        .map((s) => s.totalVolume)
        .toList()
        .reversed
        .toList();
    final fatigue = computeMuscleFatigue7d(sessions, state.exerciseMap);
    final lowLoadCount = fatigue.values.where((v) => v < 35).length;
    final readiness = lowLoadCount / muscleGroupsData.length;
    final pendingVideos = state.videoReviews
        .where((v) => v.status == 'pending')
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        // Top Athlete Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FOCUSFLOW FIT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: AppColors.volt,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Hazır mısın?',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: () => state.setTab(7),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pendingVideos > 0
                            ? AppColors.volt
                            : AppColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      state.isCoachMode ? 'Koç Modu' : 'Sporcu',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Hero Readiness + Apple Fitness+ Activity Rings Bento Card
        BentoCard(
          color: AppColors.surface,
          borderColor: const Color(0x33C6FF00),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ActivityRingsWidget(
                outerProgress: (weeklySessions.length / 4).clamp(0.0, 1.0),
                midProgress: (lastVol / 3000).clamp(0.2, 1.0),
                innerProgress: readiness.clamp(0.2, 1.0),
                size: 108,
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HAFTALIK DURUM',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RingLegend(
                      color: AppColors.volt,
                      label: 'Seans',
                      value: '${weeklySessions.length} / 4',
                    ),
                    const SizedBox(height: 5),
                    _RingLegend(
                      color: AppColors.cyan,
                      label: 'Son Tonaj',
                      value: '${lastVol.round()} kg',
                    ),
                    const SizedBox(height: 5),
                    _RingLegend(
                      color: AppColors.cyan,
                      label: 'Düşük 7g yük',
                      value: '$lowLoadCount / ${muscleGroupsData.length} bölge',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: FilledButton.icon(
                        onPressed: () =>
                            state.setTab(state.activeWorkout != null ? 4 : 3),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.volt,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(
                          state.activeWorkout != null
                              ? 'Seansa Dön'
                              : 'Antrenman Başlat',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3D Character Ready Banner
        Character3DViewer(onOpenAtlas: () => state.setTab(1)),
        const SizedBox(height: 16),

        // Bento Row: Volume Sparkline + Exercise Library
        Row(
          children: [
            Expanded(
              child: BentoCard(
                onTap: () => state.setTab(6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TONAJ TRENDİ',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${lastVol.round()} kg',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MiniBarChart(
                      values: weekVolumes,
                      color: AppColors.volt,
                      height: 44,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BentoCard(
                onTap: () => state.setTab(2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'KÜTÜPHANE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Icon(
                          Icons.north_east_rounded,
                          size: 16,
                          color: AppColors.cyan,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${state.allExercises.length}+',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Hareket & 800+ açık kaynak DB',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cyanSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '16 Kas Bölgesi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cyan,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Quick-Start Programs Horizontal Carousel (NTC style)
        SectionLabel(
          'Hızlı Başlat • Programlar',
          trailing: TextButton(
            onPressed: () => state.setTab(3),
            child: const Text(
              'Tümü',
              style: TextStyle(color: AppColors.volt, fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 146,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.programs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final prog = state.programs[i];
              return SizedBox(
                width: 245,
                child: BentoCard(
                  onTap: () {
                    if (!state.startProgramDay(prog, prog.days.first)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Önce açık antrenman seansını tamamlayın veya iptal edin.',
                          ),
                        ),
                      );
                    }
                  },
                  color: i == 0 ? const Color(0xFF171D12) : AppColors.surface,
                  borderColor: i == 0
                      ? const Color(0x44C6FF00)
                      : AppColors.border,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.voltSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${prog.daysPerWeek} GÜN / HAFTA',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.volt,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.play_circle_fill_rounded,
                            color: AppColors.volt,
                            size: 24,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prog.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            prog.goalTr,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        // Quick Tools Grid
        const SectionLabel('Araçlar & Koçluk'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickToolTile(
                icon: Icons.accessibility_new_rounded,
                title: 'Kas Haritası',
                subtitle: 'Isı & anatomi',
                accent: AppColors.volt,
                onTap: () => state.setTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickToolTile(
                icon: Icons.auto_awesome_rounded,
                title: 'Simülatör',
                subtitle: 'Hedef & kalori',
                accent: AppColors.cyan,
                onTap: () => state.setTab(8),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickToolTile(
                icon: Icons.people_alt_rounded,
                title: 'Koçluk',
                subtitle: pendingVideos > 0
                    ? '$pendingVideos video bekliyor'
                    : 'Mesaj & plan',
                accent: AppColors.coral,
                onTap: () => state.setTab(7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickToolTile(
                icon: Icons.bar_chart_rounded,
                title: 'Analitik',
                subtitle: 'Hacim & ilerleme',
                accent: AppColors.cyan,
                onTap: () => state.setTab(6),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickToolTile(
                icon: Icons.calculate_rounded,
                title: 'Hesaplayıcılar',
                subtitle: '1RM & beslenme',
                accent: AppColors.volt,
                onTap: () => state.setTab(5),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RingLegend extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _RingLegend({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _QuickToolTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  const _QuickToolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
