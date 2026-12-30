import 'package:flutter/material.dart';
import 'package:muscle_mapper/muscle_mapper.dart' as mm;
import '../data/granular_muscle_catalog.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../services/health_ai_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/exercise_detail_sheet.dart';

/// Clean, visual-first Anatomy & Direct Exercise Recommender:
/// - Search by Turkish region/keyword ("omuz", "arka", "kol", "bacak", "bilek", "boyun"...)
/// - Search by anatomical name or common training-region names
/// - Show matching exercises immediately with a personal recommendation score
class AnatomyScreen extends StatefulWidget {
  final AppState state;
  const AnatomyScreen({super.key, required this.state});

  @override
  State<AnatomyScreen> createState() => _AnatomyScreenState();
}

class _AnatomyScreenState extends State<AnatomyScreen> {
  int _visibleExerciseCount = 16;
  mm.Muscle _granular = mm.Muscle.midLowerPectoralis;
  mm.AnatomyGender _gender = mm.AnatomyGender.male;
  mm.AnatomyStyle _style = mm.AnatomyStyle.minimal;
  bool _isFrontView = true;
  String _search = '';

  List<GranularMuscleInfo> _matchingMuscles(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    const regionAliases = <MuscleRegionId, List<String>>{
      MuscleRegionId.headNeck: ['baş', 'boyun', 'ense'],
      MuscleRegionId.chest: ['göğüs', 'pec'],
      MuscleRegionId.back: ['sırt', 'kanat', 'lat'],
      MuscleRegionId.shoulders: ['omuz', 'deltoid'],
      MuscleRegionId.rotatorCuff: ['omuz', 'rotator cuff', 'rotator'],
      MuscleRegionId.upperBack: ['sırt', 'üst sırt', 'trapez'],
      MuscleRegionId.biceps: ['kol', 'pazu', 'biceps'],
      MuscleRegionId.triceps: ['kol', 'arka kol', 'triceps'],
      MuscleRegionId.forearms: ['kol', 'ön kol', 'bilek', 'tutuş'],
      MuscleRegionId.core: ['karın', 'core', 'gövde'],
      MuscleRegionId.glutes: ['kalça', 'popo'],
      MuscleRegionId.quadriceps: ['bacak', 'ön bacak', 'quadriceps'],
      MuscleRegionId.hamstrings: ['bacak', 'arka bacak', 'hamstring'],
      MuscleRegionId.calves: ['bacak', 'baldır', 'alt bacak'],
    };
    return granularMuscleCatalog.values.where((info) {
      final hay = '${info.nameTr} ${info.latinName} ${info.functionTr}'
          .toLowerCase();
      return hay.contains(q) ||
          (regionAliases[info.region] ?? const <String>[]).any(
            (alias) => alias.contains(q) || q.contains(alias),
          );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final info = granularMuscleCatalog[_granular]!;
    final searchMatches = _matchingMuscles(_search);
    final fatigue = computeMuscleFatigue7d(state.sessions, state.exerciseMap);
    final targetFatigue = fatigue[info.region] ?? 0;

    final exMap = state.exerciseMap;
    final featured = info.featuredExerciseIds
        .map((id) => exMap[id])
        .whereType<Exercise>()
        .toList();
    final extra = state.allExercises
        .where(
          (e) =>
              !info.featuredExerciseIds.contains(e.id) &&
              (e.primaryMuscles.contains(info.region) ||
                  e.secondaryMuscles.contains(info.region)),
        )
        .toList();
    final recommended = [...featured, ...extra]
      ..sort(
        (a, b) =>
            personalizedExerciseRecommendationScore(
              b,
              state.sessions,
              targetMuscle: info.region,
              targetFatigue: targetFatigue,
            ).compareTo(
              personalizedExerciseRecommendationScore(
                a,
                state.sessions,
                targetMuscle: info.region,
                targetFatigue: targetFatigue,
              ),
            ),
      );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      children: [
        // Smart Region / Muscle Search Bar
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText:
                'Bölge veya kas ara (ör. omuz, arka, bilek, boyun, bacak)...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.textMuted,
            ),
            suffixIcon: _search.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () => setState(() => _search = ''),
                  )
                : null,
          ),
        ),

        // Instant matching muscles dropdown when typing a region
        if (searchMatches.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: searchMatches.take(10).map((m) {
              final sel = m.muscle == _granular;
              return InkWell(
                onTap: () {
                  setState(() {
                    _granular = m.muscle;
                    _search = '';
                  });
                  state.selectMuscle(m.region);
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.coral : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: sel ? AppColors.coral : AppColors.borderStrong,
                    ),
                  ),
                  child: Text(
                    m.nameTr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: sel ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 14),

        // Görsel Ekran 2: Ön / Arka Görünüm + Sağda Dikey Kas Pill'leri
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Ön Görünüm')),
                  ButtonSegment(value: false, label: Text('Arka Görünüm')),
                ],
                selected: {_isFrontView},
                onSelectionChanged: (s) =>
                    setState(() => _isFrontView = s.first),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _TinyModePill(
                    'Detaylı',
                    _style == mm.AnatomyStyle.advanced,
                    () => setState(() {
                      _style = mm.AnatomyStyle.advanced;
                      _gender = mm.AnatomyGender.male;
                    }),
                  ),
                  const SizedBox(width: 6),
                  _TinyModePill(
                    'Erkek',
                    _style == mm.AnatomyStyle.minimal &&
                        _gender == mm.AnatomyGender.male,
                    () => setState(() {
                      _style = mm.AnatomyStyle.minimal;
                      _gender = mm.AnatomyGender.male;
                    }),
                  ),
                  const SizedBox(width: 6),
                  _TinyModePill(
                    'Kadın',
                    _style == mm.AnatomyStyle.minimal &&
                        _gender == mm.AnatomyGender.female,
                    () => setState(() {
                      _style = mm.AnatomyStyle.minimal;
                      _gender = mm.AnatomyGender.female;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: InteractiveBodySilhouette(
                        isFront: _isFrontView,
                        selected: info.region,
                        selectedGranular: _granular,
                        gender: _gender,
                        style: _style,
                        fatigue: const {},
                        heatmap: false,
                        whiteStudio: true,
                        onSelect: state.selectMuscle,
                        onSelectGranular: (m) => setState(() => _granular = m),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _QuickRegionPill('Göğüs', mm.Muscle.midLowerPectoralis, true, info.region == MuscleRegionId.chest, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Omuz', mm.Muscle.anteriorDeltoid, true, info.region == MuscleRegionId.shoulders, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Sırt', mm.Muscle.lats, false, info.region == MuscleRegionId.back, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Kol', mm.Muscle.longHeadBicep, true, info.region == MuscleRegionId.biceps || info.region == MuscleRegionId.triceps, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Karın', mm.Muscle.upperAbdominals, true, info.region == MuscleRegionId.core, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Bacak', mm.Muscle.rectusFemoris, true, info.region == MuscleRegionId.quadriceps || info.region == MuscleRegionId.hamstrings, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Kalça', mm.Muscle.gluteusMaximus, false, info.region == MuscleRegionId.glutes, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                        _QuickRegionPill('Baldır', mm.Muscle.gastrocnemius, false, info.region == MuscleRegionId.calves, (m, f) => setState(() { _granular = m; _isFrontView = f; })),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Seçili Kas Özet Kartı (Görsel Ekran 2 alt kutu)
        BentoCard(
          padding: const EdgeInsets.all(14),
          borderColor: AppColors.borderStrong,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.nameTr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                info.functionTr,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Selected Muscle Compact Header -> Directly into Ranked Exercises!
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    info.nameTr,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'Kişisel öneriye göre sıralı ${recommended.length} hareket',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                final top = recommended.take(4).toList();
                if (top.isEmpty) return;
                state.startWorkout(
                  ActiveWorkout(
                    programName: '${info.nameTr} Seansı',
                    dayName: 'Hızlı Başlat',
                    startedAt: DateTime.now(),
                    exercises: top
                        .map(
                          (e) => LoggedExercise(
                            exerciseId: e.id,
                            exerciseName: e.nameTr,
                            sets: List.generate(
                              3,
                              (_) => LoggedSet(weightKg: 0, reps: 10),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.volt,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 17),
              label: const Text(
                'Başlat',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Puan; kas eşleşmesi, son 28 gündeki çalışma sıklığı ve toparlanma önerisine dayalıdır. Not: Bölgesel yağ yakımı yoktur; kas seçimi hedef kası güçlendirmeye yöneliktir.',
          style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 8),

        // Direct Visual Exercise Cards with Efficiency & Recommendation Score
        ...recommended.take(_visibleExerciseCount).map((ex) {
          final score = personalizedExerciseRecommendationScore(
            ex,
            state.sessions,
            targetMuscle: info.region,
            targetFatigue: targetFatigue,
          );
          final tier = exerciseRecommendationLabel(score);
          final isGold = score >= 9.3;
          final safetyWarning = HealthAiService.checkExerciseSafety(
            ex,
            state.userProfile.healthConditions,
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BentoCard(
              padding: const EdgeInsets.all(11),
              onTap: () => showExerciseDetailSheet(context, state, ex),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 64,
                      height: 64,
                      color: AppColors.bg,
                      child: ex.imageUrl != null
                          ? Image.network(
                              ex.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.fitness_center_rounded,
                                size: 22,
                                color: AppColors.volt,
                              ),
                            )
                          : const Icon(
                              Icons.fitness_center_rounded,
                              size: 22,
                              color: AppColors.volt,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ex.nameTr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${equipmentLabels[ex.equipment] ?? ex.equipment} • ${ex.recommendedSetsReps}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isGold
                                    ? AppColors.voltSoft
                                    : AppColors.cyanSoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '★ ${score.toStringAsFixed(1)} • $tier',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isGold
                                      ? AppColors.volt
                                      : AppColors.cyan,
                                ),
                              ),
                            ),
                            if (safetyWarning != null) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x22FF9F1C),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  '⚠ Kısıt Uyarısı',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.orange,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: AppColors.volt,
                    size: 28,
                  ),
                ],
              ),
            ),
          );
        }),
        if (recommended.length > _visibleExerciseCount)
          Center(
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _visibleExerciseCount += 16),
              icon: const Icon(Icons.expand_more_rounded),
              label: Text(
                '16 hareket daha göster (${recommended.length - _visibleExerciseCount} kaldı)',
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickRegionPill extends StatelessWidget {
  final String label;
  final mm.Muscle target;
  final bool front;
  final bool selected;
  final void Function(mm.Muscle, bool) onTap;
  const _QuickRegionPill(
    this.label,
    this.target,
    this.front,
    this.selected,
    this.onTap,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: () => onTap(target, front),
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            color: selected ? null : AppColors.bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? AppColors.volt : AppColors.border,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TinyModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TinyModePill(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.coral : AppColors.bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.coral : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
