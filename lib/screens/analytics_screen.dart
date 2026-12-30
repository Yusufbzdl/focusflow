import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

class AnalyticsScreen extends StatelessWidget {
  final AppState state;
  const AnalyticsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final totalVol = state.sessions
        .fold<double>(0, (sum, s) => sum + s.totalVolume)
        .round();
    final weights = state.checkIns.map((c) => c.weightKg).toList();
    final volumes =
        state.sessions.map((s) => s.totalVolume).toList().reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        const Text(
          'PERFORMANS',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: AppColors.volt,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Analitik & Geçmiş',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: BentoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOPLAM TONAJ',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$totalVol kg',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.volt,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MiniBarChart(
                      values: volumes.isNotEmpty ? volumes : [1000, 1400, 1800],
                      color: AppColors.volt,
                      height: 46,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: BentoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'VÜCUT AĞIRLIĞI',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${weights.isNotEmpty ? weights.last : 0} kg',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(height: 12),
                    MiniBarChart(
                      values: weights.isNotEmpty ? weights : [78, 77.5, 77],
                      color: AppColors.cyan,
                      height: 46,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        SectionLabel('Seans Geçmişi (${state.sessions.length})'),
        const SizedBox(height: 10),
        ...state.sessions.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BentoCard(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.voltSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: AppColors.volt),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.programName} — ${s.dayName}',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${s.date.day}.${s.date.month}.${s.date.year} • ${s.durationMinutes} dk • ${s.exercises.length} hareket',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${s.totalVolume.round()} kg',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.volt,
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
