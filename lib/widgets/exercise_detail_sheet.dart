import 'package:flutter/material.dart';
import '../data/muscles_data.dart';
import '../models/fitness_models.dart';
import '../services/health_ai_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'athletic_widgets.dart';
import 'exercise_demo_player.dart';

/// Shared rich exercise coaching detail sheet used by both Anatomy & Exercises screens
void showExerciseDetailSheet(
  BuildContext context,
  AppState state,
  Exercise ex,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 16),
            ExerciseDemoPlayer(exercise: ex, height: 230),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _Badge(
                  ex.mechanic == 'compound' ? 'BİLEŞİK' : 'İZOLASYON',
                  AppColors.volt,
                ),
                _Badge(
                  (equipmentLabels[ex.equipment] ?? ex.equipment).toUpperCase(),
                  AppColors.cyan,
                ),
                _Badge(
                  (levelLabels[ex.level] ?? ex.level).toUpperCase(),
                  AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              ex.nameTr,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              '${ex.primaryMuscles.map((m) => muscleMap[m]?.nameTr ?? '').join(', ')}'
              '${ex.secondaryMuscles.isNotEmpty ? '  •  Yardımcı: ${ex.secondaryMuscles.map((m) => muscleMap[m]?.nameTr ?? '').join(', ')}' : ''}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.volt),
            ),
            Builder(
              builder: (sheetCtx) {
                final warning = HealthAiService.checkExerciseSafety(
                  ex,
                  state.userProfile.healthConditions,
                );
                if (warning == null) return const SizedBox.shrink();
                final alt = warning.saferAlternativeId != null
                    ? state.exerciseMap[warning.saferAlternativeId!]
                    : null;
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0x1FFF9F1C),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x66FF9F1C)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.health_and_safety_rounded,
                              size: 16,
                              color: AppColors.orange,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'SAĞLIK UYARISI • ${healthConditionLabels[warning.condition] ?? ''}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  color: AppColors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          warning.reasonTr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                        if (alt != null) ...[
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              showExerciseDetailSheet(context, state, alt);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.orange,
                              foregroundColor: Colors.black,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(
                              Icons.swap_horiz_rounded,
                              size: 16,
                            ),
                            label: Text(
                              'Güvenli Alternatife Geç: ${alt.nameTr}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Coaching Bento Grid: Tempo / Sets×Reps / Grip / Breathing
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.speed_rounded,
                    label: 'TEMPO',
                    value: ex.tempoTr,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.repeat_rounded,
                    label: 'ÖNERİLEN HACİM',
                    value: ex.recommendedSetsReps,
                    color: AppColors.volt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _InfoTile(
              icon: Icons.air_rounded,
              label: 'NEFES & BRACING',
              value: ex.breathingTr,
              color: AppColors.emerald,
            ),
            const SizedBox(height: 8),
            _InfoTile(
              icon: Icons.pan_tool_rounded,
              label: 'TUTUŞ & DURUŞ',
              value: ex.gripStanceTr,
              color: AppColors.orange,
            ),

            if (ex.equipmentDetailsTr.isNotEmpty) ...[
              const SizedBox(height: 18),
              const SectionLabel('Kullanılacak Aletler & Ekipman'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ex.equipmentDetailsTr
                    .map((eq) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.build_rounded,
                                  size: 13, color: AppColors.cyan),
                              const SizedBox(width: 6),
                              Text(
                                eq,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ],

            if (ex.targetSubMuscles.isNotEmpty) ...[
              const SizedBox(height: 18),
              const SectionLabel('Hedeflenen Alt Kas Başları'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: ex.targetSubMuscles
                    .map((m) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.voltSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            m,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.volt,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],

            const SizedBox(height: 18),
            const SectionLabel('Nasıl Yapılır?'),
            const SizedBox(height: 10),
            ...ex.instructionsTr.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.primaryGradient,
                        ),
                        child: Text(
                          '${e.key + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          e.value,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),

            if (ex.commonMistakesTr.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x1422C55E),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x4422C55E)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 16, color: AppColors.emerald),
                        SizedBox(width: 6),
                        Text(
                          'DİKKAT EDİLMESİ GEREKENLER',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...ex.commonMistakesTr.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_rounded,
                                  size: 15, color: AppColors.emerald),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  m,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  state.startWorkout(
                    ActiveWorkout(
                      programName: 'Tek Hareket Seansı',
                      dayName: ex.nameTr,
                      startedAt: DateTime.now(),
                      exercises: [
                        LoggedExercise(
                          exerciseId: ex.id,
                          exerciseName: ex.nameTr,
                          sets: List.generate(
                            3,
                            (_) => LoggedSet(weightKg: 0, reps: 10),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.volt,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Antrenmana Ekle & Başla',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              ex.isCustom
                  ? 'Medya / Kaynak: Kullanıcı tarafından oluşturuldu.'
                  : 'Medya / Lisans: Açık Kaynak free-exercise-db (Public Domain / CC0) • Özel eğitmen çekimiyle değiştirilebilir.',
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
