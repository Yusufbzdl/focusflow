import 'dart:math' as math;
import '../data/muscles_data.dart';
import '../models/fitness_models.dart';

double estimate1RMEpley(double weightKg, int reps) {
  if (weightKg <= 0 || reps <= 0) return 0;
  if (reps == 1) return (weightKg * 10).roundToDouble() / 10;
  return (weightKg * (1 + reps / 30.0) * 10).roundToDouble() / 10;
}

double estimate1RMBrzycki(double weightKg, int reps) {
  if (weightKg <= 0 || reps <= 0) return 0;
  if (reps == 1) return (weightKg * 10).roundToDouble() / 10;
  // Brzycki's estimate is not meaningful beyond this repetition range.
  if (reps >= 37) return 0;
  return ((weightKg * 36 / (37 - reps)) * 10).roundToDouble() / 10;
}

double calculateBmr({
  required bool isMale,
  required double weightKg,
  required double heightCm,
  required int age,
}) {
  final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
  return isMale ? base + 5 : base - 161;
}

double calculateNavyBodyFat({
  required bool isMale,
  required double heightCm,
  required double neckCm,
  required double waistCm,
  double hipCm = 0,
}) {
  if (heightCm <= 0 || neckCm <= 0 || waistCm <= neckCm) return 0;
  double log10(double x) => math.log(x) / math.ln10;

  if (isMale) {
    final bf =
        495 /
            (1.0324 -
                0.19077 * log10(waistCm - neckCm) +
                0.15456 * log10(heightCm)) -
        450;
    return bf.clamp(3.0, 55.0);
  }
  if (waistCm + hipCm <= neckCm) return 0;
  final bf =
      495 /
          (1.29579 -
              0.35004 * log10(waistCm + hipCm - neckCm) +
              0.221 * log10(heightCm)) -
      450;
  return bf.clamp(8.0, 60.0);
}

List<MapEntry<double, int>> calculatePlates(
  double targetKg, {
  double barKg = 20,
  List<double> available = const [25, 20, 15, 10, 5, 2.5, 1.25],
}) {
  if (targetKg <= barKg) return const [];
  var rem = (targetKg - barKg) / 2.0;
  final result = <MapEntry<double, int>>[];
  for (final plate in available) {
    final count = ((rem + 0.0001) / plate).floor();
    if (count > 0) {
      result.add(MapEntry(plate, count));
      rem -= count * plate;
    }
  }
  return result;
}

class ProgressionSuggestion {
  final double suggestedWeightKg;
  final int suggestedReps;
  final String summaryTr;
  final bool isWeightBump;

  const ProgressionSuggestion({
    required this.suggestedWeightKg,
    required this.suggestedReps,
    required this.summaryTr,
    required this.isWeightBump,
  });
}

/// Double Progression target generator based on previous best working set
ProgressionSuggestion suggestNextTarget({
  required double lastBestWeightKg,
  required int lastBestReps,
  required String repRange,
  double incrementKg = 2.5,
}) {
  final parts = repRange
      .split('-')
      .map((s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')))
      .whereType<int>()
      .toList();
  final minReps = parts.isNotEmpty ? parts.first : 5;
  final maxReps = parts.length > 1 ? parts[1] : minReps;

  if (lastBestWeightKg <= 0) {
    return ProgressionSuggestion(
      suggestedWeightKg: 0,
      suggestedReps: minReps,
      summaryTr: 'İlk oturum: Formu oturtacak ağırlık seç',
      isWeightBump: false,
    );
  }

  if (lastBestReps >= maxReps) {
    final nextW = ((lastBestWeightKg + incrementKg) * 10).roundToDouble() / 10;
    return ProgressionSuggestion(
      suggestedWeightKg: nextW,
      suggestedReps: minReps,
      summaryTr:
          'Üst sınıra ulaştın → +$incrementKg kg (${nextW}kg × $minReps)',
      isWeightBump: true,
    );
  }

  final nextReps = (lastBestReps + 1).clamp(minReps, maxReps);
  return ProgressionSuggestion(
    suggestedWeightKg: lastBestWeightKg,
    suggestedReps: nextReps,
    summaryTr: 'Aynı ağırlıkta +1 tekrar (${lastBestWeightKg}kg × $nextReps)',
    isWeightBump: false,
  );
}

/// Finds the user's all-time best estimated 1RM for a given exercise
double bestHistorical1RM(List<WorkoutSession> sessions, String exerciseId) {
  var best = 0.0;
  for (final s in sessions) {
    for (final ex in s.exercises) {
      if (ex.exerciseId != exerciseId) continue;
      for (final st in ex.sets) {
        if (!st.completed) continue;
        final e = estimate1RMEpley(st.weightKg, st.reps);
        if (e > best) best = e;
      }
    }
  }
  return best;
}

/// Finds the most recent best completed set for an exercise
LoggedSet? lastBestSetForExercise(
  List<WorkoutSession> sessions,
  String exerciseId,
) {
  for (final s in sessions) {
    for (final ex in s.exercises) {
      if (ex.exerciseId != exerciseId) continue;
      final done = ex.sets.where((st) => st.completed).toList();
      if (done.isEmpty) continue;
      done.sort((a, b) {
        final cmpW = b.weightKg.compareTo(a.weightKg);
        if (cmpW != 0) return cmpW;
        return b.reps.compareTo(a.reps);
      });
      return done.first;
    }
  }
  return null;
}

Map<MuscleRegionId, double> computeMuscleFatigue7d(
  List<WorkoutSession> sessions,
  Map<String, Exercise> exerciseMap, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final result = {for (final m in muscleGroupsData) m.id: 0.0};

  for (final s in sessions) {
    final ageHours = current.difference(s.date).inMinutes / 60.0;
    if (ageHours < 0 || ageHours > 24 * 7) continue;

    for (final ex in s.exercises) {
      final meta = exerciseMap[ex.exerciseId];
      if (meta == null) continue;
      final completedSets = ex.sets
          .where(
            (st) =>
                st.completed &&
                st.reps > 0 &&
                (st.weightKg > 0 || meta.equipment == 'bodyweight'),
          )
          .length;
      if (completedSets == 0) continue;

      for (final m in meta.primaryMuscles) {
        final rec = muscleMap[m]?.recoveryHours ?? 48;
        final decay = (1 - ageHours / (rec * 2.2)).clamp(0.15, 1.0);
        result[m] = (result[m]! + completedSets * 11 * decay).clamp(0.0, 100.0);
      }
      for (final m in meta.secondaryMuscles) {
        final rec = muscleMap[m]?.recoveryHours ?? 48;
        final decay = (1 - ageHours / (rec * 2.2)).clamp(0.1, 1.0);
        result[m] = (result[m]! + completedSets * 5 * decay).clamp(0.0, 100.0);
      }
    }
  }
  return result;
}

/// Science-based hypertrophy/strength efficiency score (1.0 - 9.8)
double exerciseEfficiencyScore(Exercise ex) {
  const goldIds = {
    'barbell-bench-press': 9.6,
    'incline-dumbbell-press': 9.7,
    'barbell-back-squat': 9.7,
    'conventional-deadlift': 9.6,
    'romanian-deadlift': 9.7,
    'pull-up': 9.6,
    'lat-pulldown': 9.5,
    'barbell-row': 9.5,
    'cable-lateral-raise': 9.6,
    'lateral-raise': 9.3,
    'overhead-press': 9.4,
    'face-pull': 9.4,
    'hip-thrust': 9.6,
    'bulgarian-split-squat': 9.5,
    'seated-leg-curl': 9.6,
    'leg-extension': 9.3,
    'overhead-triceps-ext': 9.6,
    'triceps-pushdown': 9.3,
    'barbell-curl': 9.2,
    'hammer-curl': 9.2,
    'standing-calf-raise': 9.4,
    'seated-calf-raise': 9.3,
    'cable-crunch': 9.5,
    'hanging-leg-raise': 9.4,
    'tibialis-raise': 9.2,
    'wrist-curl': 9.1,
    'reverse-wrist-curl': 9.0,
    'neck-curl': 9.1,
  };
  if (goldIds.containsKey(ex.id)) return goldIds[ex.id]!;
  if (ex.efficiencyScore != 8.5) return ex.efficiencyScore;
  var score = ex.mechanic == 'compound' ? 8.9 : 8.4;
  if (ex.equipment == 'cable' || ex.equipment == 'dumbbell') score += 0.3;
  if (ex.imageUrl != null) score += 0.1;
  return score.clamp(7.5, 9.5);
}

String exerciseRecommendationLabel(double score) {
  if (score >= 9.3) return 'Güçlü eşleşme';
  if (score >= 8.8) return 'İyi eşleşme';
  return 'Alternatif';
}

/// A transparent app heuristic that adapts the catalog score to the athlete's
/// recent training, selected muscle, and estimated local fatigue.
double personalizedExerciseRecommendationScore(
  Exercise exercise,
  List<WorkoutSession> sessions, {
  required MuscleRegionId targetMuscle,
  required double targetFatigue,
}) {
  final recent = sessions
      .where(
        (session) =>
            DateTime.now().difference(session.date).inDays <= 28 &&
            DateTime.now().difference(session.date).inDays >= 0,
      )
      .toList();
  final matching = recent
      .expand((session) => session.exercises)
      .where((logged) => logged.exerciseId == exercise.id)
      .toList();
  final muscleFit = exercise.primaryMuscles.contains(targetMuscle)
      ? 0.45
      : exercise.secondaryMuscles.contains(targetMuscle)
      ? 0.15
      : -0.8;
  final historyFit = matching.isEmpty
      ? 0.0
      : (0.35 - (matching.length - 1).clamp(0, 6) * 0.12);
  final recoveryPenalty = (targetFatigue.clamp(0, 100) / 100) * 1.1;
  return (exerciseEfficiencyScore(exercise) +
          muscleFit +
          historyFit -
          recoveryPenalty)
      .clamp(5.0, 9.9);
}
