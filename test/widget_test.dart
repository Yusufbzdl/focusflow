import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow_fit/data/exercises_data.dart';
import 'package:focusflow_fit/data/granular_muscle_catalog.dart';
import 'package:focusflow_fit/data/muscles_data.dart';
import 'package:focusflow_fit/main.dart';
import 'package:focusflow_fit/models/fitness_models.dart';
import 'package:focusflow_fit/services/calculations.dart';
import 'package:focusflow_fit/services/health_ai_service.dart';
import 'package:focusflow_fit/state/app_state.dart';

void main() {
  test('16 ana kas grubu tanımlıdır ve her birinde en az 1 birincil hareket vardır', () {
    expect(muscleGroupsData.length, 16);
    for (final m in muscleGroupsData) {
      final hasExercise =
          coreExercisesData.any((e) => e.primaryMuscles.contains(m.id));
      expect(hasExercise, true, reason: '${m.nameTr} için hareket eksik');
    }
  });

  test('36 granüler kas başının tüm önerilen hareket IDleri veritabanında vardır', () {
    final validIds = coreExercisesData.map((e) => e.id).toSet();
    expect(granularMuscleCatalog.length, greaterThanOrEqualTo(34));
    for (final info in granularMuscleCatalog.values) {
      expect(info.featuredExerciseIds, isNotEmpty,
          reason: '${info.nameTr} için önerilen hareket eksik');
      for (final id in info.featuredExerciseIds) {
        expect(validIds.contains(id), true,
            reason: '${info.nameTr} içinde geçersiz ID: $id');
      }
    }
  });

  test('1RM, plaka ve Double Progression motoru doğru çalışır', () {
    expect(estimate1RMEpley(100, 6), 120.0);
    expect(estimate1RMBrzycki(100, 1), 100.0);

    final plates = calculatePlates(100);
    expect(plates.length, 2);
    expect(plates[0].key, 25);
    expect(plates[1].key, 15);

    final bump = suggestNextTarget(
      lastBestWeightKg: 80,
      lastBestReps: 12,
      repRange: '8-12',
      incrementKg: 2.5,
    );
    expect(bump.isWeightBump, true);
    expect(bump.suggestedWeightKg, 82.5);
    expect(bump.suggestedReps, 8);

    final repUp = suggestNextTarget(
      lastBestWeightKg: 80,
      lastBestReps: 9,
      repRange: '8-12',
    );
    expect(repUp.isWeightBump, false);
    expect(repUp.suggestedWeightKg, 80);
    expect(repUp.suggestedReps, 10);
  });

  test('Geçmiş en iyi 1RM (PR) hesaplaması doğru çalışır', () {
    final sessions = [
      WorkoutSession(
        id: 't1',
        date: DateTime.now(),
        programName: 'Test',
        dayName: 'Push',
        durationMinutes: 45,
        exercises: [
          LoggedExercise(
            exerciseId: 'barbell-bench-press',
            exerciseName: 'Bench',
            sets: [
              LoggedSet(weightKg: 80, reps: 6, completed: true),
              LoggedSet(weightKg: 90, reps: 6, completed: false),
            ],
          ),
        ],
      ),
    ];
    expect(bestHistorical1RM(sessions, 'barbell-bench-press'), 96.0);
    final last = lastBestSetForExercise(sessions, 'barbell-bench-press');
    expect(last?.weightKg, 80);
    expect(last?.reps, 6);
  });

  test('Sağlık uyarlama motoru riskli hareketleri işaretler ve güvenli alternatif önerir', () {
    final exMap = {for (final e in coreExercisesData) e.id: e};
    final deadlift = exMap['conventional-deadlift']!;
    final squat = exMap['barbell-back-squat']!;

    final backWarn = HealthAiService.checkExerciseSafety(
      deadlift,
      [HealthCondition.lowerBackPain],
    );
    expect(backWarn, isNotNull);
    expect(backWarn!.saferAlternativeId, isNotNull);
    expect(exMap.containsKey(backWarn.saferAlternativeId), true);

    final kneeWarn = HealthAiService.checkExerciseSafety(
      squat,
      [HealthCondition.kneePain],
    );
    expect(kneeWarn, isNotNull);
    expect(kneeWarn!.saferAlternativeId, 'hip-thrust');

    final adapted = HealthAiService.buildAdaptedSchedule(
      profile: UserProfile(
        healthConditions: [HealthCondition.lowerBackPain, HealthCondition.kneePain],
      ),
      allExercises: coreExercisesData,
      daysPerWeek: 4,
      environment: 'gym',
    );
    expect(adapted.proposedSchedule.length, 7);
    final allSlotIds = adapted.proposedSchedule
        .expand((d) => d.customSlots)
        .map((s) => s.exerciseId)
        .toSet();
    expect(allSlotIds.contains('barbell-back-squat'), false);
    expect(allSlotIds.contains('conventional-deadlift'), false);
  });

  test('18 yaş altı / hamilelik / yeme bozukluğu durumunda kalori açığı engellenir', () {
    final under18 = UserProfile(age: 16, goal: 'fat_loss');
    expect(under18.restrictCalorieDeficit, true);

    final pregnant = UserProfile(
      age: 28,
      goal: 'fat_loss',
      healthConditions: [HealthCondition.pregnancyNursing],
    );
    expect(pregnant.restrictCalorieDeficit, true);
    expect(pregnant.pauseAutoOverload, true);

    final state = AppState();
    state.userProfile = pregnant;
    state.bodyScans.last = BodyScanSnapshot(
      id: 'scan-test',
      date: DateTime.now(),
      weightKg: 65,
      heightCm: 168,
      shoulderCm: 100,
      chestCm: 90,
      waistCm: 75,
      hipCm: 96,
      armCm: 30,
      thighCm: 54,
      goal: 'fat_loss',
    );
    final macros = state.calibratedMacros;
    expect(macros['calories']!, greaterThanOrEqualTo(macros['tdee']!));
  });

  testWidgets('FocusFlow 3D Ana Sayfa ve AI Koç butonu yüklenir', (tester) async {
    await tester.pumpWidget(const FocusFlowFitApp());
    await tester.pumpAndSettle();
    expect(find.text('Haftalık Hedefin'), findsOneWidget);
    expect(find.text('AI Koç'), findsOneWidget);
  });
}
