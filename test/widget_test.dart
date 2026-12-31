import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:focusflow_fit/data/exercises_data.dart';
import 'package:focusflow_fit/data/granular_muscle_catalog.dart';
import 'package:focusflow_fit/data/muscles_data.dart';
import 'package:focusflow_fit/main.dart';
import 'package:focusflow_fit/models/fitness_models.dart';
import 'package:focusflow_fit/services/calculations.dart';
import 'package:focusflow_fit/services/health_ai_service.dart';
import 'package:focusflow_fit/services/supabase_sync_service.dart';
import 'package:focusflow_fit/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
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

  test('Beslenme öğün işaretleme ve kalori toplamı doğru güncellenir', () {
    final state = AppState();
    final initialCal = state.consumedCalories;
    final meal3 = state.dailyMeals.firstWhere((m) => !m.eatenToday);
    state.toggleMealEaten(meal3.id);
    expect(state.consumedCalories, initialCal + meal3.calories);
    state.toggleMealEaten(meal3.id);
    expect(state.consumedCalories, initialCal);
  });

  test('AI Koç farklı sorulara tekrar etmeyen bağlamsal yanıtlar üretir', () {
    final state = AppState();
    final rShoulder = HealthAiService.answerQuestionRich(
      question: 'Omuz için ne yapmalıyım?',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
      weeklySchedule: state.weeklySchedule,
    );
    final rDiet = HealthAiService.answerQuestionRich(
      question: 'Bugün kaç protein ve kalori kaldı?',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
      consumedCalories: state.consumedCalories,
      consumedProtein: state.consumedProtein,
    );
    final rUnknown1 = HealthAiService.answerQuestionRich(
      question: 'rastgele bir şey sordum',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
      previousReplies: const [],
    );
    final rUnknown2 = HealthAiService.answerQuestionRich(
      question: 'bambaşka bir şey daha',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
      previousReplies: [rUnknown1.text],
    );

    expect(rShoulder.text.contains('Omuz'), true);
    expect(
      rShoulder.workoutPlan != null || rShoulder.actionType == 'schedule',
      true,
    );
    expect(rDiet.text.contains('Protein'), true);
    expect(rDiet.actionType, 'nutrition');
    expect(rUnknown1.text, isNot(rUnknown2.text));
  });

  test('AI Koç söylenen gün ve kaslara göre hareket listeli plan üretir ve çalışma yerine ekler', () async {
    final state = AppState();
    final reply = HealthAiService.answerQuestionRich(
      question: 'Salı günü için belimi yormayan omuz ve kol programı hazırla',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
      weeklySchedule: state.weeklySchedule,
    );

    expect(reply.workoutPlan, isNotNull);
    final plan = reply.workoutPlan!;
    expect(plan.targetWeekday, 2); // Salı
    expect(plan.slots, isNotEmpty);
    expect(plan.exerciseNames.length, plan.slots.length);

    await state.updateScheduleDay(
      WeeklyScheduleEntry(
        weekday: plan.targetWeekday,
        title: plan.title,
        customSlots: plan.slots,
      ),
    );
    expect(state.weeklySchedule[1].title, plan.title);
    expect(state.weeklySchedule[1].customSlots.length, plan.slots.length);
  });

  test('AI Koç belirli bir hareketin adını veya nasıl yapıldığını sorunca formu ve hareket kartını döner', () {
    final state = AppState();
    final r = HealthAiService.answerQuestionRich(
      question: 'Bench press nasıl yapılır?',
      profile: state.userProfile,
      sessions: state.sessions,
      macros: state.calibratedMacros,
      allExercises: coreExercisesData,
    );
    expect(r.referencedExercise, isNotNull);
    expect(r.referencedExercise!.id, 'barbell-bench-press');
    expect(r.text.contains('Nasıl Yapılır?'), true);
    expect(r.text.contains('Tempo:'), true);
  });

  test('Bilimsel program sıralaması bileşikleri başa alır ve hipertansiyonda yüksek tekrar/RIR 3 uygular', () {
    final exMap = {for (final e in coreExercisesData) e.id: e};
    final proposal = HealthAiService.buildAdaptedSchedule(
      profile: UserProfile(
        goal: 'strength',
        healthConditions: [HealthCondition.hypertensionHeart],
      ),
      allExercises: coreExercisesData,
      daysPerWeek: 4,
      environment: 'gym',
    );
    final firstActive = proposal.proposedSchedule.firstWhere((d) => !d.isRestDay);
    expect(firstActive.customSlots, isNotEmpty);
    expect(firstActive.customSlots.first.rir, 3);
    expect(firstActive.customSlots.first.repRange, '12-15');
    // Hipertansiyonda Valsalva tetikleyen conventional deadlift veya bench press olmamalı
    final ids = firstActive.customSlots.map((s) => s.exerciseId).toSet();
    expect(ids.contains('conventional-deadlift'), false);
    expect(ids.contains('barbell-bench-press'), false);
    // Bileşik hareketler izole hareketlerden önce gelmeli
    final firstEx = exMap[firstActive.customSlots.first.exerciseId]!;
    final lastEx = exMap[firstActive.customSlots.last.exerciseId]!;
    expect(
      firstEx.mechanic == 'compound' || lastEx.mechanic == 'isolation',
      true,
    );
  });

  test('Açık tema, hareket azaltma ve Supabase yerel fallback ayarları çalışır', () async {
    final state = AppState();
    expect(state.isDarkTheme, true);
    expect(state.reduceMotion, false);
    await state.setDarkTheme(false);
    await state.setReduceMotion(true);
    expect(state.isDarkTheme, false);
    expect(state.reduceMotion, true);
    expect(SupabaseSyncService.isConfigured, false);
  });

  test('Takviyeler (Kreatin +500ml su, Whey +24g protein) ve ilk kullanıcı boş ikiz kuralı çalışır', () async {
    final state = AppState();
    final baseWater = state.recommendedWaterMl;
    final whey = state.supplements.firstWhere((s) => s.id == 'sup-whey');
    expect(whey.takenToday, false);
    final baseP = state.consumedProtein;
    state.toggleSupplement('sup-whey');
    expect(state.consumedProtein, baseP + 24);
    expect(baseWater, (state.latestScan.weightKg * 42).round() + 500);

    await state.completeOnboarding(UserProfile(fullName: 'Deneme', isMale: false));
    expect(state.bodyScans.length, 1);
    expect(state.previousScan, isNull);
  });

  testWidgets('FocusFlow 3D Giriş Ekranı, Ana Sayfa ve Profil sekmesi çalışır', (tester) async {
    SharedPreferences.setMockInitialValues({'ff_onboarded_v1': false});
    await tester.pumpWidget(const FocusFlowFitApp());
    await tester.pumpAndSettle();
    final startBtn = find.text('Giriş Yap & Başla');
    await tester.scrollUntilVisible(
      startBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(startBtn, findsOneWidget);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();
    expect(find.text('Haftalık Hedefin'), findsOneWidget);
    expect(find.text('AI Koç'), findsOneWidget);

    // Profil sekmesine geçiş testi
    await tester.tap(find.byIcon(Icons.person_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Profilim'), findsOneWidget);
    expect(find.text('Düzenle'), findsOneWidget);
  });
}
