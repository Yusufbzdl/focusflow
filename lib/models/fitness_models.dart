enum MuscleRegionId {
  headNeck,
  chest,
  shoulders,
  rotatorCuff,
  upperBack,
  back,
  biceps,
  triceps,
  forearms,
  core,
  lowerBack,
  glutes,
  quadriceps,
  hamstrings,
  adductors,
  calves,
}

class MuscleSubGroup {
  final String id;
  final String nameTr;
  final String latinName;
  final String functionTr;

  const MuscleSubGroup({
    required this.id,
    required this.nameTr,
    required this.latinName,
    required this.functionTr,
  });
}

class MuscleGroup {
  final MuscleRegionId id;
  final String nameTr;
  final String latinName;
  final String categoryTr;
  final String descriptionTr;
  final int mev;
  final String mav;
  final int mrv;
  final int recoveryHours;
  final String keyTipTr;
  final List<MuscleSubGroup> subGroups;

  const MuscleGroup({
    required this.id,
    required this.nameTr,
    required this.latinName,
    required this.categoryTr,
    required this.descriptionTr,
    required this.mev,
    required this.mav,
    required this.mrv,
    required this.recoveryHours,
    required this.keyTipTr,
    required this.subGroups,
  });
}

class Exercise {
  final String id;
  final String name;
  final String nameTr;
  final List<MuscleRegionId> primaryMuscles;
  final List<MuscleRegionId> secondaryMuscles;
  final String
  equipment; // barbell, dumbbell, cable, machine, bodyweight, kettlebell, bands, other
  final String level; // beginner, intermediate, expert
  final String mechanic; // compound, isolation
  final String environment; // gym, home, both
  final List<String> instructionsTr;
  final List<String> commonMistakesTr;
  final List<String> equipmentDetailsTr;
  final List<String> targetSubMuscles;
  final String tempoTr;
  final String breathingTr;
  final String gripStanceTr;
  final String recommendedSetsReps;
  final double efficiencyScore; // 1.0 - 10.0 EMG + stretch hypertrophy score
  final String
  recommendationBadge; // S+ Altın Standart | A Yüksek Verim | B Tamamlayıcı
  final String? imageUrl;
  final bool isCustom;

  const Exercise({
    required this.id,
    required this.name,
    required this.nameTr,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    required this.equipment,
    required this.level,
    required this.mechanic,
    this.environment = 'both',
    this.instructionsTr = const [],
    this.commonMistakesTr = const [],
    this.equipmentDetailsTr = const [],
    this.targetSubMuscles = const [],
    this.tempoTr = '2-1-1-0',
    this.breathingTr = 'İndirirken nefes al, iterken/çekerken nefes ver.',
    this.gripStanceTr = 'Doğal omuz genişliği, nötr bilekler.',
    this.recommendedSetsReps = '3-4 set × 8-12 tekrar',
    this.efficiencyScore = 8.5,
    this.recommendationBadge = 'A Yüksek Verim',
    this.imageUrl,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'nameTr': nameTr,
    'primaryMuscles': primaryMuscles.map((m) => m.name).toList(),
    'secondaryMuscles': secondaryMuscles.map((m) => m.name).toList(),
    'equipment': equipment,
    'level': level,
    'mechanic': mechanic,
    'environment': environment,
    'instructionsTr': instructionsTr,
    'commonMistakesTr': commonMistakesTr,
    'equipmentDetailsTr': equipmentDetailsTr,
    'targetSubMuscles': targetSubMuscles,
    'tempoTr': tempoTr,
    'breathingTr': breathingTr,
    'gripStanceTr': gripStanceTr,
    'recommendedSetsReps': recommendedSetsReps,
    'imageUrl': imageUrl,
    'isCustom': isCustom,
  };

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'] as String,
    name: json['name'] as String,
    nameTr: json['nameTr'] as String,
    primaryMuscles: (json['primaryMuscles'] as List<dynamic>)
        .map(
          (e) => MuscleRegionId.values.firstWhere(
            (m) => m.name == e,
            orElse: () => MuscleRegionId.core,
          ),
        )
        .toList(),
    secondaryMuscles: (json['secondaryMuscles'] as List<dynamic>? ?? [])
        .map(
          (e) => MuscleRegionId.values.firstWhere(
            (m) => m.name == e,
            orElse: () => MuscleRegionId.core,
          ),
        )
        .toList(),
    equipment: json['equipment'] as String? ?? 'other',
    level: json['level'] as String? ?? 'beginner',
    mechanic: json['mechanic'] as String? ?? 'compound',
    environment: json['environment'] as String? ?? 'both',
    instructionsTr: (json['instructionsTr'] as List<dynamic>? ?? [])
        .cast<String>(),
    commonMistakesTr: (json['commonMistakesTr'] as List<dynamic>? ?? [])
        .cast<String>(),
    equipmentDetailsTr: (json['equipmentDetailsTr'] as List<dynamic>? ?? [])
        .cast<String>(),
    targetSubMuscles: (json['targetSubMuscles'] as List<dynamic>? ?? [])
        .cast<String>(),
    tempoTr: json['tempoTr'] as String? ?? '2-1-1-0',
    breathingTr:
        json['breathingTr'] as String? ??
        'İndirirken nefes al, iterken/çekerken nefes ver.',
    gripStanceTr:
        json['gripStanceTr'] as String? ??
        'Doğal omuz genişliği, nötr bilekler.',
    recommendedSetsReps:
        json['recommendedSetsReps'] as String? ?? '3-4 set × 8-12 tekrar',
    imageUrl: json['imageUrl'] as String?,
    isCustom: json['isCustom'] as bool? ?? false,
  );
}

class ProgramExerciseSlot {
  final String exerciseId;
  final int sets;
  final String repRange;
  final int restSeconds;
  final int rir;

  const ProgramExerciseSlot({
    required this.exerciseId,
    required this.sets,
    required this.repRange,
    this.restSeconds = 90,
    this.rir = 2,
  });
}

class ProgramDay {
  final String id;
  final String name;
  final String focusTr;
  final List<ProgramExerciseSlot> exercises;

  const ProgramDay({
    required this.id,
    required this.name,
    required this.focusTr,
    required this.exercises,
  });
}

class WorkoutProgram {
  final String id;
  final String name;
  final String subtitle;
  final String descriptionTr;
  final String level;
  final int daysPerWeek;
  final String goalTr;
  final List<ProgramDay> days;

  const WorkoutProgram({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.descriptionTr,
    required this.level,
    required this.daysPerWeek,
    required this.goalTr,
    required this.days,
  });
}

enum SetType { warmup, working, dropset }

class LoggedSet {
  double weightKg;
  int reps;
  int rir;
  bool completed;
  SetType type;

  LoggedSet({
    required this.weightKg,
    required this.reps,
    this.rir = 2,
    this.completed = false,
    this.type = SetType.working,
  });

  Map<String, dynamic> toJson() => {
    'weightKg': weightKg,
    'reps': reps,
    'rir': rir,
    'completed': completed,
    'type': type.name,
  };

  factory LoggedSet.fromJson(Map<String, dynamic> j) => LoggedSet(
    weightKg: (j['weightKg'] as num).toDouble(),
    reps: (j['reps'] as num).toInt(),
    rir: (j['rir'] as num?)?.toInt() ?? 2,
    completed: j['completed'] as bool? ?? false,
    type: SetType.values.firstWhere(
      (t) => t.name == (j['type'] as String? ?? 'working'),
      orElse: () => SetType.working,
    ),
  );
}

class LoggedExercise {
  final String exerciseId;
  final String exerciseName;
  final String? note;
  final int restSeconds;
  final List<LoggedSet> sets;

  LoggedExercise({
    required this.exerciseId,
    required this.exerciseName,
    this.note,
    this.restSeconds = 90,
    required this.sets,
  });

  Map<String, dynamic> toJson() => {
    'exerciseId': exerciseId,
    'exerciseName': exerciseName,
    'note': note,
    'restSeconds': restSeconds,
    'sets': sets.map((s) => s.toJson()).toList(),
  };

  factory LoggedExercise.fromJson(Map<String, dynamic> j) => LoggedExercise(
    exerciseId: j['exerciseId'] as String,
    exerciseName: j['exerciseName'] as String,
    note: j['note'] as String?,
    restSeconds: (j['restSeconds'] as num?)?.toInt() ?? 90,
    sets: (j['sets'] as List<dynamic>)
        .map((s) => LoggedSet.fromJson(s as Map<String, dynamic>))
        .toList(),
  );
}

class WorkoutSession {
  final String id;
  final DateTime date;
  final String programName;
  final String dayName;
  final int durationMinutes;
  final List<LoggedExercise> exercises;

  WorkoutSession({
    required this.id,
    required this.date,
    required this.programName,
    required this.dayName,
    required this.durationMinutes,
    required this.exercises,
  });

  double get totalVolume => exercises.fold(
    0.0,
    (sum, ex) =>
        sum +
        ex.sets
            .where((s) => s.completed && s.type != SetType.warmup)
            .fold(0.0, (sSum, s) => sSum + s.weightKg * s.reps),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'programName': programName,
    'dayName': dayName,
    'durationMinutes': durationMinutes,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  factory WorkoutSession.fromJson(Map<String, dynamic> j) => WorkoutSession(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    programName: j['programName'] as String,
    dayName: j['dayName'] as String,
    durationMinutes: (j['durationMinutes'] as num).toInt(),
    exercises: (j['exercises'] as List<dynamic>)
        .map((e) => LoggedExercise.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

enum HealthCondition {
  lowerBackPain,
  kneePain,
  shoulderImpingement,
  wristElbowPain,
  neckPain,
  hypertensionHeart,
  pregnancyNursing,
  under18,
  eatingDisorderHistory,
}

const Map<HealthCondition, String> healthConditionLabels = {
  HealthCondition.lowerBackPain: 'Bel Fıtığı / Bel Ağrısı',
  HealthCondition.kneePain: 'Diz Ağrısı / Menisküs',
  HealthCondition.shoulderImpingement: 'Omuz Sıkışması / Rotator Cuff',
  HealthCondition.wristElbowPain: 'Bilek / Dirsek Ağrısı',
  HealthCondition.neckPain: 'Boyun Fıtığı / Boyun Ağrısı',
  HealthCondition.hypertensionHeart: 'Yüksek Tansiyon / Kalp Rahatsızlığı',
  HealthCondition.pregnancyNursing: 'Hamilelik / Emzirme',
  HealthCondition.under18: '18 Yaş Altı (Gelişim Çağı)',
  HealthCondition.eatingDisorderHistory: 'Yeme Bozukluğu Öyküsü',
};

class UserProfile {
  String fullName;
  bool isMale;
  int age;
  double heightCm;
  double weightKg;
  double neckCm;
  double shoulderCm;
  double chestCm;
  double waistCm;
  double hipCm;
  double armCm;
  double thighCm;
  double bodyFatPct;
  String goal; // fat_loss | hypertrophy | strength
  String avatarStyle; // atlas | realistic
  List<HealthCondition> healthConditions;
  bool photosPrivateByDefault;
  bool shareMeasurementsWithCoach;

  UserProfile({
    this.fullName = 'Sporcu',
    this.isMale = true,
    this.age = 26,
    this.heightCm = 178,
    this.weightKg = 78.3,
    this.neckCm = 39,
    this.shoulderCm = 120.0,
    this.chestCm = 101.6,
    this.waistCm = 82.9,
    this.hipCm = 97.0,
    this.armCm = 37.0,
    this.thighCm = 58.6,
    this.bodyFatPct = 15.5,
    this.goal = 'hypertrophy',
    this.avatarStyle = 'realistic',
    List<HealthCondition>? healthConditions,
    this.photosPrivateByDefault = true,
    this.shareMeasurementsWithCoach = false,
  }) : healthConditions = List<HealthCondition>.from(
         healthConditions ?? const [],
       );

  /// Safety guardrail (PDF Section 9 & 14):
  /// Never recommend calorie deficits for under-18, pregnant/nursing,
  /// or users with eating disorder history.
  bool get restrictCalorieDeficit =>
      age < 18 ||
      healthConditions.contains(HealthCondition.under18) ||
      healthConditions.contains(HealthCondition.pregnancyNursing) ||
      healthConditions.contains(HealthCondition.eatingDisorderHistory);

  /// Pause automatic progressive overload weight bumps when pain/cardiac
  /// or pregnancy conditions are active.
  bool get pauseAutoOverload => healthConditions.any(
    (c) =>
        c == HealthCondition.lowerBackPain ||
        c == HealthCondition.kneePain ||
        c == HealthCondition.shoulderImpingement ||
        c == HealthCondition.wristElbowPain ||
        c == HealthCondition.neckPain ||
        c == HealthCondition.hypertensionHeart ||
        c == HealthCondition.pregnancyNursing,
  );

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'isMale': isMale,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'neckCm': neckCm,
    'shoulderCm': shoulderCm,
    'chestCm': chestCm,
    'waistCm': waistCm,
    'hipCm': hipCm,
    'armCm': armCm,
    'thighCm': thighCm,
    'bodyFatPct': bodyFatPct,
    'goal': goal,
    'avatarStyle': avatarStyle,
    'healthConditions': healthConditions.map((c) => c.name).toList(),
    'photosPrivateByDefault': photosPrivateByDefault,
    'shareMeasurementsWithCoach': shareMeasurementsWithCoach,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    fullName: j['fullName'] as String? ?? 'Sporcu',
    isMale: j['isMale'] as bool? ?? true,
    age: (j['age'] as num?)?.toInt() ?? 26,
    heightCm: (j['heightCm'] as num?)?.toDouble() ?? 178,
    weightKg: (j['weightKg'] as num?)?.toDouble() ?? 78.3,
    neckCm: (j['neckCm'] as num?)?.toDouble() ?? 39,
    shoulderCm: (j['shoulderCm'] as num?)?.toDouble() ?? 120.0,
    chestCm: (j['chestCm'] as num?)?.toDouble() ?? 101.6,
    waistCm: (j['waistCm'] as num?)?.toDouble() ?? 82.9,
    hipCm: (j['hipCm'] as num?)?.toDouble() ?? 97.0,
    armCm: (j['armCm'] as num?)?.toDouble() ?? 37.0,
    thighCm: (j['thighCm'] as num?)?.toDouble() ?? 58.6,
    bodyFatPct: (j['bodyFatPct'] as num?)?.toDouble() ?? 15.5,
    goal: j['goal'] as String? ?? 'hypertrophy',
    avatarStyle: j['avatarStyle'] as String? ?? 'realistic',
    healthConditions: (j['healthConditions'] as List<dynamic>? ?? const [])
        .map(
          (e) => HealthCondition.values.where((c) => c.name == e).firstOrNull,
        )
        .whereType<HealthCondition>()
        .toList(),
    photosPrivateByDefault: j['photosPrivateByDefault'] as bool? ?? true,
    shareMeasurementsWithCoach:
        j['shareMeasurementsWithCoach'] as bool? ?? false,
  );
}

class WeeklyScheduleEntry {
  final int weekday; // 1=Pzt ... 7=Paz
  String title;
  String? programId;
  String? dayId;
  List<ProgramExerciseSlot> customSlots;
  bool isRestDay;

  WeeklyScheduleEntry({
    required this.weekday,
    required this.title,
    this.programId,
    this.dayId,
    this.customSlots = const [],
    this.isRestDay = false,
  });

  Map<String, dynamic> toJson() => {
    'weekday': weekday,
    'title': title,
    'programId': programId,
    'dayId': dayId,
    'isRestDay': isRestDay,
    'customSlots': customSlots
        .map(
          (s) => {
            'exerciseId': s.exerciseId,
            'sets': s.sets,
            'repRange': s.repRange,
            'restSeconds': s.restSeconds,
          },
        )
        .toList(),
  };

  factory WeeklyScheduleEntry.fromJson(Map<String, dynamic> j) =>
      WeeklyScheduleEntry(
        weekday: (j['weekday'] as num).toInt(),
        title: j['title'] as String? ?? 'Dinlenme',
        programId: j['programId'] as String?,
        dayId: j['dayId'] as String?,
        isRestDay: j['isRestDay'] as bool? ?? false,
        customSlots: (j['customSlots'] as List<dynamic>? ?? []).map((s) {
          final m = s as Map<String, dynamic>;
          return ProgramExerciseSlot(
            exerciseId: m['exerciseId'] as String,
            sets: (m['sets'] as num).toInt(),
            repRange: m['repRange'] as String? ?? '8-12',
            restSeconds: (m['restSeconds'] as num?)?.toInt() ?? 90,
          );
        }).toList(),
      );
}

const List<String> turkishWeekdays = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

class BodyScanSnapshot {
  final String id;
  final DateTime date;
  final double weightKg;
  final double heightCm;
  final double shoulderCm;
  final double chestCm;
  final double waistCm;
  final double hipCm;
  final double armCm;
  final double thighCm;
  final String goal; // strength | hypertrophy | fat_loss
  final String? frontPhotoPath;
  final String? sidePhotoPath;
  final String? backPhotoPath;

  const BodyScanSnapshot({
    required this.id,
    required this.date,
    required this.weightKg,
    required this.heightCm,
    required this.shoulderCm,
    required this.chestCm,
    required this.waistCm,
    required this.hipCm,
    required this.armCm,
    required this.thighCm,
    this.goal = 'hypertrophy',
    this.frontPhotoPath,
    this.sidePhotoPath,
    this.backPhotoPath,
  });

  double get shoulderWaistRatio =>
      waistCm > 0 ? ((shoulderCm / waistCm) * 100).roundToDouble() / 100 : 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'heightCm': heightCm,
    'shoulderCm': shoulderCm,
    'chestCm': chestCm,
    'waistCm': waistCm,
    'hipCm': hipCm,
    'armCm': armCm,
    'thighCm': thighCm,
    'goal': goal,
    'frontPhotoPath': frontPhotoPath,
    'sidePhotoPath': sidePhotoPath,
    'backPhotoPath': backPhotoPath,
  };

  factory BodyScanSnapshot.fromJson(Map<String, dynamic> j) => BodyScanSnapshot(
    id: j['id'] as String,
    date: DateTime.parse(j['date'] as String),
    weightKg: (j['weightKg'] as num).toDouble(),
    heightCm: (j['heightCm'] as num).toDouble(),
    shoulderCm: (j['shoulderCm'] as num).toDouble(),
    chestCm: (j['chestCm'] as num).toDouble(),
    waistCm: (j['waistCm'] as num).toDouble(),
    hipCm: (j['hipCm'] as num).toDouble(),
    armCm: (j['armCm'] as num).toDouble(),
    thighCm: (j['thighCm'] as num).toDouble(),
    goal: j['goal'] as String? ?? 'hypertrophy',
    frontPhotoPath: j['frontPhotoPath'] as String?,
    sidePhotoPath: j['sidePhotoPath'] as String?,
    backPhotoPath: j['backPhotoPath'] as String?,
  );
}

class SupplementReminder {
  final String id;
  final String name;
  final String dosage;
  final String timing;
  bool takenToday;

  SupplementReminder({
    required this.id,
    required this.name,
    required this.dosage,
    required this.timing,
    this.takenToday = false,
  });
}

class CheckInEntry {
  final String id;
  final DateTime date;
  final double weightKg;
  final double waistCm;
  final double sleepHours;
  final int energy;
  final int stress;
  final String notes;

  CheckInEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    required this.waistCm,
    required this.sleepHours,
    required this.energy,
    required this.stress,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'waistCm': waistCm,
    'sleepHours': sleepHours,
    'energy': energy,
    'stress': stress,
    'notes': notes,
  };

  factory CheckInEntry.fromJson(Map<String, dynamic> json) => CheckInEntry(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    weightKg: (json['weightKg'] as num).toDouble(),
    waistCm: (json['waistCm'] as num).toDouble(),
    sleepHours: (json['sleepHours'] as num).toDouble(),
    energy: (json['energy'] as num).toInt(),
    stress: (json['stress'] as num).toInt(),
    notes: json['notes'] as String? ?? '',
  );
}

class CoachMessage {
  final String id;
  final String senderRole; // coach | athlete
  final String senderName;
  final String text;
  final DateTime createdAt;
  bool read;

  CoachMessage({
    required this.id,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.createdAt,
    this.read = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderRole': senderRole,
    'senderName': senderName,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'read': read,
  };

  factory CoachMessage.fromJson(Map<String, dynamic> json) => CoachMessage(
    id: json['id'] as String,
    senderRole: json['senderRole'] as String,
    senderName: json['senderName'] as String,
    text: json['text'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    read: json['read'] as bool? ?? false,
  );
}

class FormVideoReview {
  final String id;
  final String athleteName;
  final String exerciseName;
  final double weightKg;
  final int reps;
  final DateTime uploadedAt;
  String status; // pending | reviewed
  String? feedback;
  String? mediaPath;

  FormVideoReview({
    required this.id,
    required this.athleteName,
    required this.exerciseName,
    required this.weightKg,
    required this.reps,
    required this.uploadedAt,
    this.status = 'pending',
    this.feedback,
    this.mediaPath,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'athleteName': athleteName,
    'exerciseName': exerciseName,
    'weightKg': weightKg,
    'reps': reps,
    'uploadedAt': uploadedAt.toIso8601String(),
    'status': status,
    'feedback': feedback,
    'mediaPath': mediaPath,
  };

  factory FormVideoReview.fromJson(Map<String, dynamic> json) =>
      FormVideoReview(
        id: json['id'] as String,
        athleteName: json['athleteName'] as String,
        exerciseName: json['exerciseName'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
        reps: (json['reps'] as num).toInt(),
        uploadedAt: DateTime.parse(json['uploadedAt'] as String),
        status: json['status'] as String? ?? 'pending',
        feedback: json['feedback'] as String?,
        mediaPath: json['mediaPath'] as String?,
      );
}

class CoachAthlete {
  final String id;
  final String name;
  final String goalTr;
  String assignedProgramId;
  int dailyCalories;
  final int proteinGrams;
  final double waterLiters;
  final int stepsTarget;
  final int compliancePct;
  final List<String> supplements;

  CoachAthlete({
    required this.id,
    required this.name,
    required this.goalTr,
    required this.assignedProgramId,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.waterLiters,
    required this.stepsTarget,
    required this.compliancePct,
    required this.supplements,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'goalTr': goalTr,
    'assignedProgramId': assignedProgramId,
    'dailyCalories': dailyCalories,
    'proteinGrams': proteinGrams,
    'waterLiters': waterLiters,
    'stepsTarget': stepsTarget,
    'compliancePct': compliancePct,
    'supplements': supplements,
  };

  factory CoachAthlete.fromJson(Map<String, dynamic> json) => CoachAthlete(
    id: json['id'] as String,
    name: json['name'] as String,
    goalTr: json['goalTr'] as String,
    assignedProgramId: json['assignedProgramId'] as String,
    dailyCalories: (json['dailyCalories'] as num).toInt(),
    proteinGrams: (json['proteinGrams'] as num).toInt(),
    waterLiters: (json['waterLiters'] as num).toDouble(),
    stepsTarget: (json['stepsTarget'] as num).toInt(),
    compliancePct: (json['compliancePct'] as num).toInt(),
    supplements: (json['supplements'] as List<dynamic>? ?? [])
        .map((value) => value.toString())
        .toList(),
  );
}

const Map<String, String> equipmentLabels = {
  'barbell': 'Halter',
  'dumbbell': 'Dambıl',
  'cable': 'Kablo',
  'machine': 'Makine',
  'bodyweight': 'Vücut Ağırlığı',
  'kettlebell': 'Kettlebell',
  'bands': 'Direnç Bandı',
  'foam_roll': 'Foam Roller',
  'other': 'Diğer',
};

const Map<String, String> levelLabels = {
  'beginner': 'Başlangıç',
  'intermediate': 'Orta',
  'expert': 'İleri',
};
