import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/exercises_data.dart';
import '../data/programs_data.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../services/external_db_service.dart';

class DailyMealItem {
  final String id;
  final String name;
  final String portion;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  bool eatenToday;

  DailyMealItem({
    required this.id,
    required this.name,
    required this.portion,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.eatenToday = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'portion': portion,
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'eatenToday': eatenToday,
  };

  factory DailyMealItem.fromJson(Map<String, dynamic> j) => DailyMealItem(
    id: j['id'] as String,
    name: j['name'] as String,
    portion: j['portion'] as String? ?? '1 porsiyon',
    calories: (j['calories'] as num).toInt(),
    proteinG: (j['proteinG'] as num?)?.toInt() ?? 0,
    carbsG: (j['carbsG'] as num?)?.toInt() ?? 0,
    fatG: (j['fatG'] as num?)?.toInt() ?? 0,
    eatenToday: j['eatenToday'] as bool? ?? false,
  );
}

class ActiveWorkout {
  final String programName;
  final String dayName;
  final DateTime startedAt;
  final List<LoggedExercise> exercises;

  ActiveWorkout({
    required this.programName,
    required this.dayName,
    required this.startedAt,
    required this.exercises,
  });

  Map<String, dynamic> toJson() => {
    'programName': programName,
    'dayName': dayName,
    'startedAt': startedAt.toIso8601String(),
    'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
  };

  factory ActiveWorkout.fromJson(Map<String, dynamic> json) => ActiveWorkout(
    programName: json['programName'] as String,
    dayName: json['dayName'] as String,
    startedAt: DateTime.parse(json['startedAt'] as String),
    exercises: (json['exercises'] as List<dynamic>)
        .map((item) => LoggedExercise.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  double get totalVolume => exercises.fold(
    0.0,
    (sum, ex) =>
        sum +
        ex.sets
            .where((s) => s.completed && s.type != SetType.warmup)
            .fold(0.0, (sSum, s) => sSum + s.weightKg * s.reps),
  );
}

class AppState extends ChangeNotifier {
  static const _sessionsKey = 'ff_sessions_v1';
  static const _customExKey = 'ff_custom_ex_v1';
  static const _checkInsKey = 'ff_checkins_v1';
  static const _messagesKey = 'ff_messages_v1';
  static const _videosKey = 'ff_videos_v1';
  static const _customProgsKey = 'ff_custom_progs_v1';
  static const _energyKey = 'ff_daily_energy_v1';
  static const _scansKey = 'ff_body_scans_v1';
  static const _waterKey = 'ff_water_ml_v1';
  static const _planTierKey = 'ff_plan_tier_v1';
  static const _profileKey = 'ff_user_profile_v1';
  static const _scheduleKey = 'ff_weekly_schedule_v1';
  static const _athletesKey = 'ff_coach_athletes_v1';
  static const _activeWorkoutKey = 'ff_active_workout_v1';
  static const _mealsKey = 'ff_meals_v1';
  static const _darkThemeKey = 'ff_dark_theme_v1';
  static const _reduceMotionKey = 'ff_reduce_motion_v1';
  static const _onboardedKey = 'ff_onboarded_v1';

  int currentTab = 0;
  int progressSubTab = 0; // 0: Gelişimim, 1: Diyet & Beslenme
  bool isCoachMode = false;
  bool isDarkTheme = true;
  bool reduceMotion = false;
  bool hasCompletedOnboarding = false;
  String dailyEnergy = 'İyi';
  int waterMlToday = 1750;
  String activePlanTier = 'pro_3d'; // free | pro_3d | elite | coaching
  MuscleRegionId selectedMuscle = MuscleRegionId.chest;

  final List<DailyMealItem> dailyMeals = [
    DailyMealItem(
      id: 'meal-1',
      name: 'Yulaf Ezmesi & Yumurta',
      portion: '45g yulaf + 3 yumurta',
      calories: 420,
      proteinG: 28,
      carbsG: 44,
      fatG: 14,
      eatenToday: true,
    ),
    DailyMealItem(
      id: 'meal-2',
      name: 'Tavuk Göğsü & Pirinç',
      portion: '200g tavuk + 200g pilav',
      calories: 560,
      proteinG: 52,
      carbsG: 64,
      fatG: 8,
      eatenToday: true,
    ),
    DailyMealItem(
      id: 'meal-3',
      name: 'Mevsim Salata & Zeytinyağı',
      portion: '1 porsiyon',
      calories: 180,
      proteinG: 4,
      carbsG: 12,
      fatG: 13,
    ),
    DailyMealItem(
      id: 'meal-4',
      name: 'Somon / Kırmızı Et & Patates',
      portion: '180g + 200g patates',
      calories: 540,
      proteinG: 42,
      carbsG: 46,
      fatG: 18,
    ),
  ];

  int get consumedCalories =>
      dailyMeals
          .where((m) => m.eatenToday)
          .fold(0, (s, m) => s + m.calories) +
      (usesWhey ? 120 : 0);
  int get consumedProtein =>
      dailyMeals
          .where((m) => m.eatenToday)
          .fold(0, (s, m) => s + m.proteinG) +
      (usesWhey ? 24 : 0);
  int get consumedCarbs => dailyMeals
      .where((m) => m.eatenToday)
      .fold(0, (s, m) => s + m.carbsG);
  int get consumedFat => dailyMeals
      .where((m) => m.eatenToday)
      .fold(0, (s, m) => s + m.fatG);

  void toggleMealEaten(String id) {
    for (final m in dailyMeals) {
      if (m.id == id) m.eatenToday = !m.eatenToday;
    }
    _saveMeals();
    notifyListeners();
  }

  void applyDietTemplate(List<DailyMealItem> templateMeals) {
    dailyMeals
      ..clear()
      ..addAll(templateMeals);
    _saveMeals();
    notifyListeners();
  }

  void addCustomMeal(DailyMealItem item) {
    dailyMeals.add(item);
    _saveMeals();
    notifyListeners();
  }

  Future<void> _saveMeals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _mealsKey,
        jsonEncode(dailyMeals.map((m) => m.toJson()).toList()),
      );
    } catch (_) {}
  }

  UserProfile userProfile = UserProfile();

  final List<WeeklyScheduleEntry> weeklySchedule = [
    WeeklyScheduleEntry(
      weekday: 1,
      title: 'Üst A (Kuvvet)',
      programId: 'upper-lower-4d',
      dayId: 'ul-u1',
    ),
    WeeklyScheduleEntry(
      weekday: 2,
      title: 'Alt A (Quad & Kalça)',
      programId: 'upper-lower-4d',
      dayId: 'ul-l1',
    ),
    WeeklyScheduleEntry(weekday: 3, title: 'Aktif Dinlenme', isRestDay: true),
    WeeklyScheduleEntry(
      weekday: 4,
      title: 'Push (Göğüs & Omuz)',
      programId: 'ppl-6d',
      dayId: 'ppl-push',
    ),
    WeeklyScheduleEntry(
      weekday: 5,
      title: 'Pull (Sırt & Kol)',
      programId: 'ppl-6d',
      dayId: 'ppl-pull',
    ),
    WeeklyScheduleEntry(
      weekday: 6,
      title: 'Bacak & Core',
      programId: 'ppl-6d',
      dayId: 'ppl-legs',
    ),
    WeeklyScheduleEntry(weekday: 7, title: 'Dinlenme', isRestDay: true),
  ];

  final List<BodyScanSnapshot> bodyScans = [
    BodyScanSnapshot(
      id: 'scan-prev',
      date: DateTime.now().subtract(const Duration(days: 30)),
      weightKg: 79.4,
      heightCm: 178,
      shoulderCm: 118.5,
      chestCm: 100.0,
      waistCm: 84.8,
      hipCm: 97.5,
      armCm: 36.2,
      thighCm: 57.5,
      goal: 'hypertrophy',
    ),
    BodyScanSnapshot(
      id: 'scan-curr',
      date: DateTime.now().subtract(const Duration(days: 1)),
      weightKg: 78.3,
      heightCm: 178,
      shoulderCm: 120.0,
      chestCm: 101.6,
      waistCm: 82.9,
      hipCm: 97.0,
      armCm: 37.0,
      thighCm: 58.6,
      goal: 'hypertrophy',
    ),
  ];

  final List<SupplementReminder> supplements = [
    SupplementReminder(
      id: 'sup-creatine',
      name: 'Kreatin Monohidrat',
      dosage: '5 g',
      timing: 'Antrenman sonrası / günün herhangi bir saati (+500 ml su)',
      takenToday: true,
    ),
    SupplementReminder(
      id: 'sup-whey',
      name: 'Whey Protein Tozu',
      dosage: '1 ölçek (24g P)',
      timing: 'Antrenman sonrası veya eksik proteini tamamlamak için',
      takenToday: false,
    ),
    SupplementReminder(
      id: 'sup-d3',
      name: 'D3 + K2 Vitamini',
      dosage: '2000 IU',
      timing: 'Kahvaltı ile birlikte',
      takenToday: true,
    ),
    SupplementReminder(
      id: 'sup-omega',
      name: 'Omega-3 (EPA/DHA)',
      dosage: '2000 mg',
      timing: 'Ana öğün sonrası',
    ),
    SupplementReminder(
      id: 'sup-mag',
      name: 'Magnezyum Bisglisinat',
      dosage: '300 mg',
      timing: 'Uykudan 45 dk önce',
    ),
  ];

  bool get usesCreatine =>
      supplements.any((s) => s.id == 'sup-creatine' && s.takenToday);
  bool get usesWhey =>
      supplements.any((s) => s.id == 'sup-whey' && s.takenToday);
  int get recommendedWaterMl =>
      (latestScan.weightKg * 42).round() + (usesCreatine ? 500 : 0);
  int get daysSinceLastScan =>
      DateTime.now().difference(latestScan.date).inDays;
  bool get needsMonthlyUpdate => daysSinceLastScan >= 30;

  BodyScanSnapshot get latestScan => bodyScans.last;
  BodyScanSnapshot? get previousScan =>
      bodyScans.length >= 2 ? bodyScans[bodyScans.length - 2] : null;

  bool isLoadingExternal = false;
  String? externalError;
  final List<Exercise> _externalExercises = [];
  final List<Exercise> customExercises = [];
  final List<WorkoutProgram> customPrograms = [];

  List<WorkoutProgram> get programs => [
    ...customPrograms,
    ...programTemplatesData,
  ];

  ActiveWorkout? activeWorkout;

  final List<WorkoutSession> sessions = [
    WorkoutSession(
      id: 'seed-1',
      date: DateTime.now().subtract(const Duration(days: 1)),
      programName: 'Üst / Alt Vücut',
      dayName: 'Üst A (Kuvvet)',
      durationMinutes: 64,
      exercises: [
        LoggedExercise(
          exerciseId: 'barbell-bench-press',
          exerciseName: 'Halter Bench Press',
          sets: [
            LoggedSet(weightKg: 82.5, reps: 6, completed: true),
            LoggedSet(weightKg: 82.5, reps: 6, completed: true),
            LoggedSet(weightKg: 80, reps: 6, completed: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'barbell-row',
          exerciseName: 'Halter Eğilerek Çekiş (Barbell Row)',
          sets: [
            LoggedSet(weightKg: 70, reps: 10, completed: true),
            LoggedSet(weightKg: 70, reps: 9, completed: true),
          ],
        ),
      ],
    ),
    WorkoutSession(
      id: 'seed-2',
      date: DateTime.now().subtract(const Duration(days: 3)),
      programName: 'Üst / Alt Vücut',
      dayName: 'Alt A (Quad Odaklı)',
      durationMinutes: 70,
      exercises: [
        LoggedExercise(
          exerciseId: 'barbell-back-squat',
          exerciseName: 'Halter Back Squat',
          sets: [
            LoggedSet(weightKg: 110, reps: 6, completed: true),
            LoggedSet(weightKg: 110, reps: 6, completed: true),
            LoggedSet(weightKg: 110, reps: 5, completed: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'romanian-deadlift',
          exerciseName: 'Romen Deadlift (RDL)',
          sets: [
            LoggedSet(weightKg: 95, reps: 8, completed: true),
            LoggedSet(weightKg: 95, reps: 8, completed: true),
          ],
        ),
      ],
    ),
  ];

  final List<CheckInEntry> checkIns = [
    CheckInEntry(
      id: 'ci-1',
      date: DateTime.now().subtract(const Duration(days: 14)),
      weightKg: 79.4,
      waistCm: 84.5,
      sleepHours: 7.2,
      energy: 7,
      stress: 4,
    ),
    CheckInEntry(
      id: 'ci-2',
      date: DateTime.now().subtract(const Duration(days: 7)),
      weightKg: 78.8,
      waistCm: 83.8,
      sleepHours: 7.6,
      energy: 8,
      stress: 3,
    ),
    CheckInEntry(
      id: 'ci-3',
      date: DateTime.now().subtract(const Duration(days: 1)),
      weightKg: 78.3,
      waistCm: 83.2,
      sleepHours: 8.0,
      energy: 9,
      stress: 3,
    ),
  ];

  final List<CoachAthlete> athletes = [
    CoachAthlete(
      id: 'ath-1',
      name: 'Mert Kaya',
      goalTr: 'Kas Kütlesi + Kuvvet (Lean Bulk)',
      assignedProgramId: 'upper-lower-4d',
      dailyCalories: 2850,
      proteinGrams: 175,
      waterLiters: 3.5,
      stepsTarget: 10000,
      compliancePct: 94,
      supplements: ['Kreatin 5g', 'D3 Vitamini', 'Omega-3'],
    ),
    CoachAthlete(
      id: 'ath-2',
      name: 'Zeynep Aydın',
      goalTr: 'Rekompozisyon & Kalça Odaklı',
      assignedProgramId: 'agirsaglam-5x5',
      dailyCalories: 1950,
      proteinGrams: 130,
      waterLiters: 2.8,
      stepsTarget: 9000,
      compliancePct: 86,
      supplements: ['Kreatin 3g', 'Magnezyum'],
    ),
  ];

  final List<FormVideoReview> videoReviews = [
    FormVideoReview(
      id: 'vr-1',
      athleteName: 'Mert Kaya',
      exerciseName: 'Halter Back Squat',
      weightKg: 110,
      reps: 6,
      uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
      status: 'reviewed',
      feedback:
          'Derinlik çok iyi; 4. tekrardan sonra dizleri dışa sürmeye odaklan.',
    ),
    FormVideoReview(
      id: 'vr-2',
      athleteName: 'Zeynep Aydın',
      exerciseName: 'Romen Deadlift (RDL)',
      weightKg: 50,
      reps: 10,
      uploadedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  final List<CoachMessage> messages = [
    CoachMessage(
      id: 'm1',
      senderRole: 'coach',
      senderName: 'Koç Emre Demir',
      text:
          'Selam! Bu hafta Bench Press’te 82.5 kg x 6 yakalarsan gelecek hafta 85 kg’a çıkıyoruz.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      read: true,
    ),
    CoachMessage(
      id: 'm2',
      senderRole: 'athlete',
      senderName: 'Mert Kaya',
      text:
          'Harika hocam, Squat videosunu yükledim. Derinliği kontrol edebilir misiniz?',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      read: true,
    ),
  ];

  List<Exercise> get allExercises {
    final seen = <String>{};
    final out = <Exercise>[];
    for (final ex in [
      ...customExercises,
      ...coreExercisesData,
      ..._externalExercises,
    ]) {
      final key = ex.name.toLowerCase().trim();
      if (seen.add(key)) out.add(ex);
    }
    return out;
  }

  Map<String, Exercise> get exerciseMap => {
    for (final e in allExercises) e.id: e,
  };

  bool get hasExternalCatalog => _externalExercises.isNotEmpty;
  int get externalCatalogCount => _externalExercises.length;

  int get unreadMessageCount => messages.where((m) => !m.read).length;

  Future<void> loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    dailyEnergy = prefs.getString(_energyKey) ?? 'İyi';
    isDarkTheme = prefs.getBool(_darkThemeKey) ?? true;
    reduceMotion = prefs.getBool(_reduceMotionKey) ?? false;
    hasCompletedOnboarding = prefs.getBool(_onboardedKey) ?? false;
    waterMlToday = prefs.getInt(_waterKey) ?? 1750;
    activePlanTier = prefs.getString(_planTierKey) ?? 'pro_3d';
    final profileRaw = prefs.getString(_profileKey);
    if (profileRaw != null) {
      try {
        userProfile = UserProfile.fromJson(
          jsonDecode(profileRaw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    final scheduleRaw = prefs.getString(_scheduleKey);
    if (scheduleRaw != null) {
      try {
        final decoded = jsonDecode(scheduleRaw) as List<dynamic>;
        if (decoded.length == 7) {
          weeklySchedule
            ..clear()
            ..addAll(
              decoded.map(
                (e) => WeeklyScheduleEntry.fromJson(e as Map<String, dynamic>),
              ),
            );
        }
      } catch (_) {}
    }
    final athletesRaw = prefs.getString(_athletesKey);
    if (athletesRaw != null) {
      try {
        final decoded = jsonDecode(athletesRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          athletes
            ..clear()
            ..addAll(
              decoded.map(
                (item) => CoachAthlete.fromJson(item as Map<String, dynamic>),
              ),
            );
        }
      } catch (_) {}
    }
    final scansRaw = prefs.getString(_scansKey);
    if (scansRaw != null) {
      try {
        final decoded = jsonDecode(scansRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          bodyScans
            ..clear()
            ..addAll(
              decoded.map(
                (e) => BodyScanSnapshot.fromJson(e as Map<String, dynamic>),
              ),
            );
        }
      } catch (_) {}
    }

    final sessionsRaw = prefs.getString(_sessionsKey);
    if (sessionsRaw != null) {
      try {
        final decoded = jsonDecode(sessionsRaw) as List<dynamic>;
        sessions
          ..clear()
          ..addAll(
            decoded.map(
              (e) => WorkoutSession.fromJson(e as Map<String, dynamic>),
            ),
          );
      } catch (_) {}
    }
    final activeWorkoutRaw = prefs.getString(_activeWorkoutKey);
    if (activeWorkoutRaw != null) {
      try {
        activeWorkout = ActiveWorkout.fromJson(
          jsonDecode(activeWorkoutRaw) as Map<String, dynamic>,
        );
        currentTab = 4;
      } catch (_) {
        await prefs.remove(_activeWorkoutKey);
      }
    }
    final customRaw = prefs.getString(_customExKey);
    if (customRaw != null) {
      try {
        final decoded = jsonDecode(customRaw) as List<dynamic>;
        customExercises
          ..clear()
          ..addAll(
            decoded.map((e) => Exercise.fromJson(e as Map<String, dynamic>)),
          );
      } catch (_) {}
    }
    final checkInsRaw = prefs.getString(_checkInsKey);
    if (checkInsRaw != null) {
      try {
        final decoded = jsonDecode(checkInsRaw) as List<dynamic>;
        checkIns
          ..clear()
          ..addAll(
            decoded.map((e) {
              final m = e as Map<String, dynamic>;
              return CheckInEntry(
                id: m['id'] as String,
                date: DateTime.parse(m['date'] as String),
                weightKg: (m['weightKg'] as num).toDouble(),
                waistCm: (m['waistCm'] as num).toDouble(),
                sleepHours: (m['sleepHours'] as num).toDouble(),
                energy: (m['energy'] as num).toInt(),
                stress: (m['stress'] as num).toInt(),
                notes: m['notes'] as String? ?? '',
              );
            }),
          );
      } catch (_) {}
    }
    final messagesRaw = prefs.getString(_messagesKey);
    if (messagesRaw != null) {
      try {
        final decoded = jsonDecode(messagesRaw) as List<dynamic>;
        messages
          ..clear()
          ..addAll(
            decoded.map((e) {
              final m = e as Map<String, dynamic>;
              return CoachMessage(
                id: m['id'] as String,
                senderRole: m['senderRole'] as String,
                senderName: m['senderName'] as String,
                text: m['text'] as String,
                createdAt: DateTime.parse(m['createdAt'] as String),
                read: m['read'] as bool? ?? true,
              );
            }),
          );
      } catch (_) {}
    }
    final mealsRaw = prefs.getString(_mealsKey);
    if (mealsRaw != null) {
      try {
        final decoded = jsonDecode(mealsRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          dailyMeals
            ..clear()
            ..addAll(
              decoded.map(
                (e) => DailyMealItem.fromJson(e as Map<String, dynamic>),
              ),
            );
        }
      } catch (_) {}
    }
    final videosRaw = prefs.getString(_videosKey);
    if (videosRaw != null) {
      try {
        final decoded = jsonDecode(videosRaw) as List<dynamic>;
        videoReviews
          ..clear()
          ..addAll(
            decoded.map((e) {
              final m = e as Map<String, dynamic>;
              return FormVideoReview(
                id: m['id'] as String,
                athleteName: m['athleteName'] as String,
                exerciseName: m['exerciseName'] as String,
                weightKg: (m['weightKg'] as num).toDouble(),
                reps: (m['reps'] as num).toInt(),
                uploadedAt: DateTime.parse(m['uploadedAt'] as String),
                status: m['status'] as String? ?? 'pending',
                feedback: m['feedback'] as String?,
                mediaPath: m['mediaPath'] as String?,
              );
            }),
          );
      } catch (_) {}
    }
    final progsRaw = prefs.getString(_customProgsKey);
    if (progsRaw != null) {
      try {
        final decoded = jsonDecode(progsRaw) as List<dynamic>;
        customPrograms
          ..clear()
          ..addAll(
            decoded.map((e) {
              final m = e as Map<String, dynamic>;
              final daysList = (m['days'] as List<dynamic>).map((d) {
                final dm = d as Map<String, dynamic>;
                final slots = (dm['exercises'] as List<dynamic>).map((s) {
                  final sm = s as Map<String, dynamic>;
                  return ProgramExerciseSlot(
                    exerciseId: sm['exerciseId'] as String,
                    sets: (sm['sets'] as num).toInt(),
                    repRange: sm['repRange'] as String,
                    restSeconds: (sm['restSeconds'] as num?)?.toInt() ?? 90,
                  );
                }).toList();
                return ProgramDay(
                  id: dm['id'] as String,
                  name: dm['name'] as String,
                  focusTr: dm['focusTr'] as String,
                  exercises: slots,
                );
              }).toList();
              return WorkoutProgram(
                id: m['id'] as String,
                name: m['name'] as String,
                subtitle: m['subtitle'] as String,
                descriptionTr: m['descriptionTr'] as String,
                level: m['level'] as String,
                daysPerWeek: (m['daysPerWeek'] as num).toInt(),
                goalTr: m['goalTr'] as String,
                days: daysList,
              );
            }),
          );
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _sessionsKey,
      jsonEncode(sessions.map((s) => s.toJson()).toList()),
    );
  }

  Future<void> _saveCustomExercises() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customExKey,
      jsonEncode(customExercises.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveCheckIns() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _checkInsKey,
      jsonEncode(
        checkIns
            .map(
              (c) => {
                'id': c.id,
                'date': c.date.toIso8601String(),
                'weightKg': c.weightKg,
                'waistCm': c.waistCm,
                'sleepHours': c.sleepHours,
                'energy': c.energy,
                'stress': c.stress,
                'notes': c.notes,
              },
            )
            .toList(),
      ),
    );
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _messagesKey,
      jsonEncode(
        messages
            .map(
              (m) => {
                'id': m.id,
                'senderRole': m.senderRole,
                'senderName': m.senderName,
                'text': m.text,
                'createdAt': m.createdAt.toIso8601String(),
                'read': m.read,
              },
            )
            .toList(),
      ),
    );
  }

  Future<void> _saveVideos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _videosKey,
      jsonEncode(
        videoReviews
            .map(
              (v) => {
                'id': v.id,
                'athleteName': v.athleteName,
                'exerciseName': v.exerciseName,
                'weightKg': v.weightKg,
                'reps': v.reps,
                'uploadedAt': v.uploadedAt.toIso8601String(),
                'status': v.status,
                'feedback': v.feedback,
                'mediaPath': v.mediaPath,
              },
            )
            .toList(),
      ),
    );
  }

  Future<void> _saveCustomPrograms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _customProgsKey,
      jsonEncode(
        customPrograms
            .map(
              (p) => {
                'id': p.id,
                'name': p.name,
                'subtitle': p.subtitle,
                'descriptionTr': p.descriptionTr,
                'level': p.level,
                'daysPerWeek': p.daysPerWeek,
                'goalTr': p.goalTr,
                'days': p.days
                    .map(
                      (d) => {
                        'id': d.id,
                        'name': d.name,
                        'focusTr': d.focusTr,
                        'exercises': d.exercises
                            .map(
                              (s) => {
                                'exerciseId': s.exerciseId,
                                'sets': s.sets,
                                'repRange': s.repRange,
                                'restSeconds': s.restSeconds,
                              },
                            )
                            .toList(),
                      },
                    )
                    .toList(),
              },
            )
            .toList(),
      ),
    );
  }

  void setTab(int idx) {
    currentTab = idx;
    if (idx == 4 || idx == 7) markMessagesRead();
    notifyListeners();
  }

  void setProgressSubTab(int sub) {
    progressSubTab = sub;
    notifyListeners();
  }

  void openDietTab() {
    currentTab = 3;
    progressSubTab = 1;
    notifyListeners();
  }

  void setDailyEnergy(String level) async {
    dailyEnergy = level;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_energyKey, level);
  }

  Future<void> completeOnboarding(UserProfile profile) async {
    // First-time user: start with a single initial scan so "Güncel İkiz"
    // stays empty until their next monthly scan / progress update!
    final hasOnlySeedScans = bodyScans.every(
      (s) => s.id == 'scan-prev' || s.id == 'scan-curr' || s.id == 'scan-init',
    );
    if (hasOnlySeedScans) {
      bodyScans
        ..clear()
        ..add(
          BodyScanSnapshot(
            id: 'scan-init',
            date: DateTime.now(),
            weightKg: profile.weightKg,
            heightCm: profile.heightCm,
            shoulderCm: profile.shoulderCm,
            chestCm: profile.chestCm,
            waistCm: profile.waistCm,
            hipCm: profile.hipCm,
            armCm: profile.armCm,
            thighCm: profile.thighCm,
            goal: profile.goal,
          ),
        );
    }
    await updateUserProfile(profile);
    hasCompletedOnboarding = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardedKey, true);
    } catch (_) {}
  }

  Future<void> signOutToOnboarding() async {
    hasCompletedOnboarding = false;
    currentTab = 0;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardedKey, false);
    } catch (_) {}
  }

  Future<void> setDarkTheme(bool dark) async {
    isDarkTheme = dark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkThemeKey, dark);
    } catch (_) {}
  }

  Future<void> setReduceMotion(bool reduce) async {
    reduceMotion = reduce;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_reduceMotionKey, reduce);
    } catch (_) {}
  }

  void toggleCoachMode(bool value) {
    isCoachMode = value;
    notifyListeners();
  }

  void selectMuscle(MuscleRegionId id) {
    selectedMuscle = id;
    notifyListeners();
  }

  Future<void> downloadWorldwideExercises() async {
    if (isLoadingExternal) return;
    isLoadingExternal = true;
    externalError = null;
    notifyListeners();
    try {
      final list = await ExternalDbService.fetchWorldwideExercises();
      _externalExercises
        ..clear()
        ..addAll(list);
    } catch (e) {
      externalError = e.toString();
    } finally {
      isLoadingExternal = false;
      notifyListeners();
    }
  }

  void addCustomExercise(Exercise ex) {
    customExercises.insert(0, ex);
    _saveCustomExercises();
    notifyListeners();
  }

  void addCustomProgram(WorkoutProgram prog) {
    customPrograms.insert(0, prog);
    _saveCustomPrograms();
    notifyListeners();
  }

  void deleteCustomProgram(String id) {
    customPrograms.removeWhere((p) => p.id == id);
    _saveCustomPrograms();
    notifyListeners();
  }

  void startWorkout(ActiveWorkout workout) {
    activeWorkout = workout;
    currentTab = 2; // Antrenman sekmesi
    _saveActiveWorkout();
    notifyListeners();
  }

  Future<void> _saveActiveWorkout() async {
    final prefs = await SharedPreferences.getInstance();
    final workout = activeWorkout;
    if (workout == null) {
      await prefs.remove(_activeWorkoutKey);
    } else {
      await prefs.setString(_activeWorkoutKey, jsonEncode(workout.toJson()));
    }
  }

  bool startProgramDay(WorkoutProgram program, ProgramDay day) {
    if (activeWorkout != null) return false;
    final map = exerciseMap;
    startWorkout(
      ActiveWorkout(
        programName: program.name,
        dayName: day.name,
        startedAt: DateTime.now(),
        exercises: day.exercises.map((slot) {
          final ex = map[slot.exerciseId];
          final prev = lastBestSetForExercise(sessions, slot.exerciseId);
          final target = suggestNextTarget(
            lastBestWeightKg: prev?.weightKg ?? 0,
            lastBestReps: prev?.reps ?? 0,
            repRange: slot.repRange,
          );
          final safeWeight = userProfile.pauseAutoOverload && prev != null
              ? prev.weightKg
              : target.suggestedWeightKg;
          final safeReps = userProfile.pauseAutoOverload && prev != null
              ? prev.reps
              : target.suggestedReps;
          final prevNote = userProfile.pauseAutoOverload
              ? (prev != null
                    ? 'Önceki: ${prev.weightKg}kg × ${prev.reps} • Sağlık kısıtı nedeniyle otomatik ağırlık artışı duraklatıldı'
                    : 'Hedef: ${slot.sets}×${slot.repRange} • Kontrollü ve ağrısız formda uygula')
              : (prev != null
                    ? 'Önceki: ${prev.weightKg}kg × ${prev.reps} • ${target.summaryTr}'
                    : 'Hedef: ${slot.sets}×${slot.repRange} • ${target.summaryTr}');
          return LoggedExercise(
            exerciseId: slot.exerciseId,
            exerciseName: ex?.nameTr ?? slot.exerciseId,
            note: prevNote,
            sets: List.generate(
              slot.sets,
              (_) => LoggedSet(
                weightKg: safeWeight,
                reps: safeReps,
                rir: slot.rir,
              ),
            ),
          );
        }).toList(),
      ),
    );
    return true;
  }

  void swapExerciseInActiveWorkout(int index, Exercise replacement) {
    final w = activeWorkout;
    if (w == null || index < 0 || index >= w.exercises.length) return;
    final old = w.exercises[index];
    final prev = lastBestSetForExercise(sessions, replacement.id);
    w.exercises[index] = LoggedExercise(
      exerciseId: replacement.id,
      exerciseName: replacement.nameTr,
      note: prev != null
          ? 'Değiştirildi • Önceki: ${prev.weightKg}kg × ${prev.reps}'
          : 'Değiştirildi • Alternatif hareket',
      sets: old.sets
          .map(
            (s) => LoggedSet(
              weightKg: prev?.weightKg ?? s.weightKg,
              reps: prev?.reps ?? s.reps,
              rir: s.rir,
            ),
          )
          .toList(),
    );
    _saveActiveWorkout();
    notifyListeners();
  }

  void notifyWorkoutChanged() {
    _saveActiveWorkout();
    notifyListeners();
  }

  void finishWorkout() {
    final w = activeWorkout;
    if (w == null) return;
    final hasCompletedSet = w.exercises.any((exercise) => exercise.sets.any(
          (set) => set.completed && set.type != SetType.warmup,
        ));
    if (!hasCompletedSet) return;
    final mins = DateTime.now().difference(w.startedAt).inMinutes.clamp(1, 300);
    sessions.insert(
      0,
      WorkoutSession(
        id: 'ws-${DateTime.now().millisecondsSinceEpoch}',
        date: DateTime.now(),
        programName: w.programName,
        dayName: w.dayName,
        durationMinutes: mins,
        exercises: w.exercises,
      ),
    );
    activeWorkout = null;
    _saveActiveWorkout();
    currentTab = 2; // Antrenman / Analitik
    _saveSessions();
    notifyListeners();
  }

  void cancelWorkout() {
    activeWorkout = null;
    _saveActiveWorkout();
    notifyListeners();
  }

  void addCheckIn(CheckInEntry entry) {
    checkIns.add(entry);
    _saveCheckIns();
    notifyListeners();
  }

  void addMessage(String text) {
    if (text.trim().isEmpty) return;
    messages.add(
      CoachMessage(
        id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
        senderRole: isCoachMode ? 'coach' : 'athlete',
        senderName: isCoachMode ? 'Koç Emre Demir' : 'Mert Kaya',
        text: text.trim(),
        createdAt: DateTime.now(),
      ),
    );
    _saveMessages();
    notifyListeners();
  }

  void markMessagesRead() {
    var changed = false;
    for (final m in messages) {
      if (!m.read) {
        m.read = true;
        changed = true;
      }
    }
    if (changed) _saveMessages();
  }

  void addVideoReview({
    required String exerciseName,
    required double weightKg,
    required int reps,
    required String athleteName,
    String? mediaPath,
  }) {
    videoReviews.insert(
      0,
      FormVideoReview(
        id: 'vr-${DateTime.now().millisecondsSinceEpoch}',
        athleteName: athleteName,
        exerciseName: exerciseName,
        weightKg: weightKg,
        reps: reps,
        uploadedAt: DateTime.now(),
        mediaPath: mediaPath,
      ),
    );
    _saveVideos();
    notifyListeners();
  }

  void submitVideoFeedback(String id, String feedback) {
    for (final v in videoReviews) {
      if (v.id == id) {
        v.status = 'reviewed';
        v.feedback = feedback;
      }
    }
    _saveVideos();
    notifyListeners();
  }

  void assignProgram(String athleteId, String programId) {
    for (final a in athletes) {
      if (a.id == athleteId) a.assignedProgramId = programId;
    }
    _saveAthletes();
    notifyListeners();
  }

  void updateAthleteCalories(String athleteId, int calories) {
    for (final a in athletes) {
      if (a.id == athleteId) a.dailyCalories = calories;
    }
    _saveAthletes();
    notifyListeners();
  }

  Future<void> _saveAthletes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _athletesKey,
      jsonEncode(athletes.map((athlete) => athlete.toJson()).toList()),
    );
  }

  Future<void> addBodyScan(BodyScanSnapshot scan) async {
    bodyScans.add(scan);
    final estimatedFat = calculateNavyBodyFat(
      isMale: userProfile.isMale,
      heightCm: scan.heightCm,
      neckCm: userProfile.neckCm,
      waistCm: scan.waistCm,
      hipCm: scan.hipCm,
    );
    userProfile = UserProfile(
      fullName: userProfile.fullName,
      isMale: userProfile.isMale,
      age: userProfile.age,
      heightCm: scan.heightCm,
      weightKg: scan.weightKg,
      neckCm: userProfile.neckCm,
      shoulderCm: scan.shoulderCm,
      chestCm: scan.chestCm,
      waistCm: scan.waistCm,
      hipCm: scan.hipCm,
      armCm: scan.armCm,
      thighCm: scan.thighCm,
      bodyFatPct: estimatedFat > 0 ? estimatedFat : userProfile.bodyFatPct,
      goal: scan.goal,
      avatarStyle: userProfile.avatarStyle,
      healthConditions: userProfile.healthConditions,
      photosPrivateByDefault: userProfile.photosPrivateByDefault,
      shareMeasurementsWithCoach: userProfile.shareMeasurementsWithCoach,
    );
    // Also add corresponding check-in so analytics & coaching stay in sync
    checkIns.add(
      CheckInEntry(
        id: 'ci-scan-${scan.id}',
        date: scan.date,
        weightKg: scan.weightKg,
        waistCm: scan.waistCm,
        sleepHours: 7.5,
        energy: 8,
        stress: 3,
        notes: 'Aylık 3D Dijital İkiz Kalibrasyonu',
      ),
    );
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scansKey,
      jsonEncode(bodyScans.map((s) => s.toJson()).toList()),
    );
    await prefs.setString(_profileKey, jsonEncode(userProfile.toJson()));
    await _saveCheckIns();
  }

  Future<void> addWaterMl(int deltaMl) async {
    waterMlToday = (waterMlToday + deltaMl).clamp(0, 6000);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_waterKey, waterMlToday);
  }

  void toggleSupplement(String id) {
    for (final s in supplements) {
      if (s.id == id) s.takenToday = !s.takenToday;
    }
    notifyListeners();
  }

  Future<void> setPlanTier(String tier) async {
    activePlanTier = tier;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_planTierKey, tier);
  }

  Future<void> updateUserProfile(UserProfile updated) async {
    userProfile = updated;
    if (bodyScans.isNotEmpty) {
      final current = latestScan;
      bodyScans[bodyScans.length - 1] = BodyScanSnapshot(
        id: current.id,
        date: current.date,
        weightKg: updated.weightKg,
        heightCm: updated.heightCm,
        shoulderCm: updated.shoulderCm,
        chestCm: updated.chestCm,
        waistCm: updated.waistCm,
        hipCm: updated.hipCm,
        armCm: updated.armCm,
        thighCm: updated.thighCm,
        goal: updated.goal,
        frontPhotoPath: current.frontPhotoPath,
        sidePhotoPath: current.sidePhotoPath,
        backPhotoPath: current.backPhotoPath,
      );
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(userProfile.toJson()));
    await prefs.setString(
      _scansKey,
      jsonEncode(bodyScans.map((scan) => scan.toJson()).toList()),
    );
  }

  Future<void> updateScheduleDay(WeeklyScheduleEntry entry) async {
    final idx = weeklySchedule.indexWhere((e) => e.weekday == entry.weekday);
    if (idx != -1) {
      weeklySchedule[idx] = entry;
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scheduleKey,
      jsonEncode(weeklySchedule.map((e) => e.toJson()).toList()),
    );
  }

  /// Applies an AI-generated weekly schedule ONLY after explicit user approval.
  Future<void> applyAiSchedule(List<WeeklyScheduleEntry> proposed) async {
    if (proposed.length != 7) return;
    weeklySchedule
      ..clear()
      ..addAll(proposed);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _scheduleKey,
      jsonEncode(weeklySchedule.map((e) => e.toJson()).toList()),
    );
  }

  /// Privacy & KVKK (PDF Section 14): deletes all locally persisted personal data
  /// and resets profile/scans/sessions to a clean default state.
  Future<void> clearAllLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    userProfile = UserProfile();
    waterMlToday = 0;
    for (final m in dailyMeals) {
      m.eatenToday = false;
    }
    sessions.clear();
    checkIns.clear();
    customExercises.clear();
    customPrograms.clear();
    videoReviews.clear();
    messages.clear();
    bodyScans
      ..clear()
      ..add(
        BodyScanSnapshot(
          id: 'scan-reset',
          date: DateTime.now(),
          weightKg: userProfile.weightKg,
          heightCm: userProfile.heightCm,
          shoulderCm: userProfile.shoulderCm,
          chestCm: userProfile.chestCm,
          waistCm: userProfile.waistCm,
          hipCm: userProfile.hipCm,
          armCm: userProfile.armCm,
          thighCm: userProfile.thighCm,
          goal: userProfile.goal,
        ),
      );
    activeWorkout = null;
    notifyListeners();
  }

  bool startScheduleDay(int weekday) {
    final entry = weeklySchedule.firstWhere(
      (e) => e.weekday == weekday,
      orElse: () => weeklySchedule.first,
    );
    if (entry.isRestDay) return false;
    if (entry.customSlots.isNotEmpty) {
      final day = ProgramDay(
        id: 'sched-$weekday',
        name: '${turkishWeekdays[weekday - 1]} • ${entry.title}',
        focusTr: '${entry.customSlots.length} Hareket',
        exercises: entry.customSlots,
      );
      final dummyProg = WorkoutProgram(
        id: 'sched-prog',
        name: 'Haftalık Takvim',
        subtitle: turkishWeekdays[weekday - 1],
        descriptionTr: '',
        level: 'intermediate',
        daysPerWeek: 5,
        goalTr: userProfile.goal,
        days: [day],
      );
      return startProgramDay(dummyProg, day);
    }
    if (entry.programId != null && entry.dayId != null) {
      for (final p in programs) {
        if (p.id == entry.programId) {
          for (final d in p.days) {
            if (d.id == entry.dayId) {
              return startProgramDay(p, d);
            }
          }
        }
      }
    }
    return false;
  }

  /// Auto-calibrated daily calories & macros based on latest BodyScanSnapshot
  Map<String, int> get calibratedMacros {
    final scan = latestScan;
    final bmr = calculateBmr(
      isMale: userProfile.isMale,
      weightKg: scan.weightKg,
      heightCm: scan.heightCm,
      age: userProfile.age,
    );
    final tdee = (bmr * 1.55).round();
    int offset = 0;
    if (scan.goal == 'fat_loss') offset = -450;
    if (scan.goal == 'hypertrophy') offset = 250;
    if (scan.goal == 'strength') offset = 350;

    // Auto-recalibration if waist grew > 1.5 cm in the last 30 days
    final prev = previousScan;
    if (prev != null && (scan.waistCm - prev.waistCm) > 1.5) {
      offset -= 200;
    }

    // Safety guardrail (PDF Section 9 & 14): never recommend calorie deficits
    // for under-18, pregnant/nursing, or eating-disorder-history profiles.
    if (userProfile.restrictCalorieDeficit && offset < 0) {
      offset = 0;
    }

    final calories = (tdee + offset).clamp(1500, 4200);
    final protein = (scan.weightKg * 2.1).round();
    final fat = ((calories * 0.25) / 9).round();
    final carbs = ((calories - protein * 4 - fat * 9) / 4).round().clamp(
      60,
      700,
    );
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'bmr': bmr.round(),
      'tdee': tdee,
    };
  }

  String exportBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'FocusFlow Fit',
      'exportedAt': DateTime.now().toIso8601String(),
      'sessionsCount': sessions.length,
      'sessions': sessions.map((s) => s.toJson()).toList(),
      'customExercises': customExercises.map((e) => e.toJson()).toList(),
      'checkInsCount': checkIns.length,
    });
  }
}
