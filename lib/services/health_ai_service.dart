import '../models/fitness_models.dart';
import 'calculations.dart';

class ExerciseSafetyWarning {
  final HealthCondition condition;
  final String reasonTr;
  final String? saferAlternativeId;

  const ExerciseSafetyWarning({
    required this.condition,
    required this.reasonTr,
    this.saferAlternativeId,
  });
}

class AiProposal {
  final String title;
  final String rationaleTr;
  final List<WeeklyScheduleEntry> proposedSchedule;

  const AiProposal({
    required this.title,
    required this.rationaleTr,
    required this.proposedSchedule,
  });
}

class AiCustomWorkoutPlan {
  final String title;
  final int targetWeekday; // 1=Pazartesi ... 7=Pazar
  final List<ProgramExerciseSlot> slots;
  final List<String> exerciseNames;
  final String rationaleTr;

  const AiCustomWorkoutPlan({
    required this.title,
    required this.targetWeekday,
    required this.slots,
    required this.exerciseNames,
    required this.rationaleTr,
  });
}

class AiChatReply {
  final String text;
  final String? actionType; // 'schedule' | 'nutrition' | 'progress' | null
  final String? actionLabel;
  final AiCustomWorkoutPlan? workoutPlan;
  final Exercise? referencedExercise;

  const AiChatReply({
    required this.text,
    this.actionType,
    this.actionLabel,
    this.workoutPlan,
    this.referencedExercise,
  });
}

/// Rule-verified, explainable Health-Aware AI Coach Engine.
/// Never modifies user state without explicit user approval; never gives medical diagnosis.
class HealthAiService {
  static const Map<HealthCondition, Map<String, String>> _contraindications = {
    HealthCondition.lowerBackPain: {
      'conventional-deadlift': 'hip-thrust',
      'barbell-back-squat': 'leg-press',
      'barbell-row': 'single-arm-db-row',
      'barbell-incline-press': 'incline-dumbbell-press',
      'back-extension': 'dead-bug',
      'cable-crunch': 'dead-bug',
    },
    HealthCondition.kneePain: {
      'barbell-back-squat': 'hip-thrust',
      'bulgarian-split-squat': 'romanian-deadlift',
      'leg-extension': 'seated-leg-curl',
      'goblet-squat': 'hip-thrust',
    },
    HealthCondition.shoulderImpingement: {
      'overhead-press': 'face-pull',
      'barbell-bench-press': 'incline-dumbbell-press',
      'pull-up': 'lat-pulldown',
    },
    HealthCondition.wristElbowPain: {
      'barbell-curl': 'hammer-curl',
      'barbell-bench-press': 'cable-chest-fly',
      'push-up': 'cable-chest-fly',
    },
    HealthCondition.neckPain: {
      'neck-curl': 'chin-tuck',
      'neck-extension': 'chin-tuck',
      'barbell-shrug': 'face-pull',
      'overhead-press': 'cable-lateral-raise',
    },
    HealthCondition.hypertensionHeart: {
      'conventional-deadlift': 'hip-thrust',
      'barbell-back-squat': 'leg-press',
      'overhead-press': 'lateral-raise',
      'barbell-bench-press': 'cable-chest-fly',
    },
    HealthCondition.pregnancyNursing: {
      'conventional-deadlift': 'goblet-squat',
      'barbell-bench-press': 'cable-chest-fly',
      'cable-crunch': 'side-plank',
      'hanging-leg-raise': 'dead-bug',
    },
  };

  /// Checks if an exercise has a safety warning for the user's active health conditions.
  static ExerciseSafetyWarning? checkExerciseSafety(
    Exercise exercise,
    List<HealthCondition> conditions,
  ) {
    for (final c in conditions) {
      final map = _contraindications[c];
      if (map != null && map.containsKey(exercise.id)) {
        return ExerciseSafetyWarning(
          condition: c,
          reasonTr: _reasonFor(c),
          saferAlternativeId: map[exercise.id],
        );
      }
    }
    return null;
  }

  static String _reasonFor(HealthCondition c) {
    switch (c) {
      case HealthCondition.lowerBackPain:
        return 'Omurgaya yüksek aksiyel yük bindirir; bel fıtığı/ağrısı için destekli alternatif önerilir.';
      case HealthCondition.kneePain:
        return 'Diz eklemine yüksek kesme kuvveti uygular; kalça/arka zincir odaklı alternatif daha güvenlidir.';
      case HealthCondition.shoulderImpingement:
        return 'Baş üstü veya dar açıda omuz sıkışmasını tetikleyebilir; eklem dostu alternatif önerilir.';
      case HealthCondition.wristElbowPain:
        return 'Düz bar tutuşu bilek/dirsek tendonuna stres bindirir; nötr tutuşlu alternatif önerilir.';
      case HealthCondition.neckPain:
        return 'Servikal omurgaya doğrudan yük verir; hafif postür alternatifi tercih edilmelidir.';
      case HealthCondition.hypertensionHeart:
        return 'Yüksek Valsalva (nefes tutma) basıncı oluşturabilir; kontrollü nefesli alternatif önerilir.';
      case HealthCondition.pregnancyNursing:
        return 'Yüksek karın içi basınç veya sırtüstü uzun yüklenme risklidir; hekim onayıyla güvenli varyasyon seçin.';
      case HealthCondition.under18:
        return 'Gelişim çağında teknik önceliklidir; maksimal 1RM denemelerinden kaçının.';
      case HealthCondition.eatingDisorderHistory:
        return 'Performans ve sağlık odaklı dengeli antrenman önerilir.';
    }
  }

  /// Generates an explainable, science-based & health-adapted 7-day workout proposal
  /// (NSCA exercise order, RP volume landmarks, ExRx push/pull balance, ACSM/Mayo clinical rules).
  /// Applied ONLY after explicit user confirmation!
  static AiProposal buildAdaptedSchedule({
    required UserProfile profile,
    required List<Exercise> allExercises,
    required int daysPerWeek,
    required String environment, // gym | home
    Set<MuscleRegionId>? focusMuscles,
    String level = 'intermediate',
  }) {
    final exMap = {for (final e in allExercises) e.id: e};
    final hasClinical = profile.pauseAutoOverload;
    final isCardiacOrPregnant =
        profile.healthConditions.contains(HealthCondition.hypertensionHeart) ||
        profile.healthConditions.contains(HealthCondition.pregnancyNursing);

    String pickSafe(String preferredId) {
      var currentId = preferredId;
      for (var i = 0; i < 3; i++) {
        final ex = exMap[currentId];
        if (ex == null) break;
        final warn = checkExerciseSafety(ex, profile.healthConditions);
        if (warn?.saferAlternativeId != null &&
            exMap.containsKey(warn!.saferAlternativeId)) {
          currentId = warn.saferAlternativeId!;
        } else {
          break;
        }
      }
      final finalEx = exMap[currentId];
      if (finalEx != null &&
          environment == 'home' &&
          finalEx.environment == 'gym') {
        final homeAlt = allExercises.firstWhere(
          (e) =>
              e.environment != 'gym' &&
              e.primaryMuscles.any((m) => finalEx.primaryMuscles.contains(m)) &&
              checkExerciseSafety(e, profile.healthConditions) == null,
          orElse: () => finalEx,
        );
        return homeAlt.id;
      }
      return currentId;
    }

    // Clinical & Goal-Based Rep/RIR/Rest Calibration (NSCA, ACSM, Barbell Medicine)
    final rir = hasClinical ? 3 : 2;
    final compoundRep = isCardiacOrPregnant
        ? '12-15'
        : profile.goal == 'strength' && !hasClinical
            ? '5-6'
            : profile.goal == 'fat_loss'
                ? '10-12'
                : '6-10';
    final isoRep = isCardiacOrPregnant ? '12-15' : '12-15';
    final compoundSets = (hasClinical || level == 'beginner') ? 3 : 4;
    final isoSets = level == 'beginner' ? 2 : 3;

    // Optional focus-muscle booster IDs chosen by user in 7-Step Wizard
    final focusExtras = <String>[];
    if (focusMuscles != null && focusMuscles.isNotEmpty) {
      for (final region in focusMuscles) {
        final match = allExercises
            .where((e) =>
                e.primaryMuscles.contains(region) &&
                (environment != 'gym' || e.environment != 'home') &&
                checkExerciseSafety(e, profile.healthConditions) == null)
            .toList()
          ..sort((a, b) =>
              exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));
        if (match.isNotEmpty) focusExtras.add(match.first.id);
      }
    }

    // NSCA & Ağırsağlam Exercise Sequencing:
    // Compounds (large muscles) -> Accessories -> Isolations (small muscles & core)
    List<ProgramExerciseSlot> makeScientificSlots(List<String> ids) {
      final combined = [...ids, ...focusExtras.take(2)];
      final resolved = combined
          .map(pickSafe)
          .where((id) {
            final ex = exMap[id];
            if (ex == null) return true;
            return checkExerciseSafety(ex, profile.healthConditions) == null;
          })
          .toSet()
          .toList();

      resolved.sort((a, b) {
        final exA = exMap[a];
        final exB = exMap[b];
        if (exA == null || exB == null) return 0;
        return _exerciseOrderPriority(exA).compareTo(_exerciseOrderPriority(exB));
      });

      return resolved.map((id) {
        final ex = exMap[id];
        final isCompound = ex?.mechanic == 'compound';
        final rest = isCompound
            ? (profile.goal == 'strength' && !hasClinical ? 150 : 120)
            : 75;
        return ProgramExerciseSlot(
          exerciseId: id,
          sets: isCompound ? compoundSets : isoSets,
          repRange: isCompound ? compoundRep : isoRep,
          restSeconds: rest,
          rir: rir,
        );
      }).toList();
    }

    // ExRx / Jeff Nippard Push-Pull Balanced Upper (1:1.3 Pull-favored + Scapular Health)
    final upperSlots = makeScientificSlots([
      'barbell-bench-press',
      'barbell-row',
      'incline-dumbbell-press',
      'lat-pulldown',
      'cable-lateral-raise',
      'face-pull',
      'hammer-curl',
      'triceps-pushdown',
    ]);
    // ExRx Quad + Posterior Chain Balanced Lower + McGill Core
    final lowerSlots = makeScientificSlots([
      'barbell-back-squat',
      'romanian-deadlift',
      'hip-thrust',
      'seated-leg-curl',
      'standing-calf-raise',
      'dead-bug',
    ]);
    // Push / Pull / Legs for 5-day hybrid
    final pushSlots = makeScientificSlots([
      'barbell-bench-press',
      'overhead-press',
      'incline-dumbbell-press',
      'cable-lateral-raise',
      'triceps-pushdown',
    ]);
    final pullSlots = makeScientificSlots([
      'pull-up',
      'barbell-row',
      'lat-pulldown',
      'face-pull',
      'hammer-curl',
    ]);
    // 3-Day Full Body (48h recovery between sessions, RP MEV-MAV)
    final fullBodySlots = makeScientificSlots([
      'barbell-back-squat',
      'barbell-bench-press',
      'barbell-row',
      'romanian-deadlift',
      'cable-lateral-raise',
      'face-pull',
      'dead-bug',
    ]);

    final schedule = <WeeklyScheduleEntry>[];
    for (var d = 1; d <= 7; d++) {
      if (daysPerWeek <= 3) {
        if (d == 1 || d == 3 || d == 5) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Bilimsel Tüm Vücut (${d == 1 ? 'A' : d == 3 ? 'B' : 'C'})',
            customSlots: fullBodySlots,
          ));
        } else {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Aktif Dinlenme & Mobilite',
            isRestDay: true,
          ));
        }
      } else if (daysPerWeek == 4) {
        if (d == 1 || d == 4) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Üst Vücut (İtme/Çekme Dengeli)',
            customSlots: upperSlots,
          ));
        } else if (d == 2 || d == 5) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Alt Vücut (Quad/Arka Zincir) & Core',
            customSlots: lowerSlots,
          ));
        } else {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Aktif Dinlenme & Mobilite',
            isRestDay: true,
          ));
        }
      } else {
        // 5-day Upper / Lower / Rest / Push / Pull / Legs / Rest
        if (d == 1) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Üst Vücut (Kuvvet & Denge)',
            customSlots: upperSlots,
          ));
        } else if (d == 2) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Alt Vücut & Core',
            customSlots: lowerSlots,
          ));
        } else if (d == 4) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Push (Göğüs, Omuz, Triceps)',
            customSlots: pushSlots,
          ));
        } else if (d == 5) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Pull (Sırt, Arka Omuz, Biceps)',
            customSlots: pullSlots,
          ));
        } else if (d == 6) {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Bacak & Core (Hipertrofi)',
            customSlots: lowerSlots,
          ));
        } else {
          schedule.add(WeeklyScheduleEntry(
            weekday: d,
            title: 'Aktif Dinlenme & Mobilite',
            isRestDay: true,
          ));
        }
      }
    }

    final condText = profile.healthConditions.isEmpty
        ? 'NSCA egzersiz sırası (bileşik → izole), ExRx itme/çekme dengesi ve RP haftalık hacim (10–16 set/kas) uygulandı.'
        : 'ACSM/Mayo/Barbell Medicine klinik kuralları (${profile.healthConditions.map((c) => healthConditionLabels[c]).join(', ')}) uygulandı: riskli yükler güvenli alternatiflerle değiştirildi, RIR $rir (düşük eklem stresi) seçildi.';

    return AiProposal(
      title: 'Bilimsel $daysPerWeek Günlük Plan',
      rationaleTr:
          '$condText Bileşik tekrar: $compoundRep, izole: $isoRep. Ardışık günlerde aynı kas grubu yüklenmez (48+ saat toparlanma).',
      proposedSchedule: schedule,
    );
  }

  /// NSCA & Stronger By Science exercise order priority (lower = earlier in session).
  static int _exerciseOrderPriority(Exercise ex) {
    final isCompound = ex.mechanic == 'compound';
    final primary = ex.primaryMuscles.isNotEmpty
        ? ex.primaryMuscles.first
        : MuscleRegionId.core;
    if (isCompound) {
      if (primary == MuscleRegionId.quadriceps ||
          primary == MuscleRegionId.hamstrings ||
          primary == MuscleRegionId.glutes) {
        return 1; // Heavy lower-body compounds first
      }
      if (primary == MuscleRegionId.chest ||
          primary == MuscleRegionId.back ||
          primary == MuscleRegionId.upperBack) {
        return 2; // Upper-body primary pushes & pulls
      }
      return 3; // Secondary compounds (shoulders/arms)
    }
    if (primary == MuscleRegionId.shoulders ||
        primary == MuscleRegionId.rotatorCuff ||
        primary == MuscleRegionId.chest ||
        primary == MuscleRegionId.back) {
      return 4; // Mid-session isolations / prehab
    }
    if (primary == MuscleRegionId.biceps ||
        primary == MuscleRegionId.triceps ||
        primary == MuscleRegionId.forearms ||
        primary == MuscleRegionId.calves) {
      return 5; // Small-muscle finishers
    }
    return 6; // Core / neck last so spinal stability isn't pre-fatigued
  }

  /// Context-aware Turkish AI Coach reply engine.
  /// Handles greetings, specific muscles, home workouts, today's schedule,
  /// cardio, water/supplements, sleep/recovery, nutrition/diet, pain/health,
  /// and avoids repeating identical boilerplate answers.
  static AiChatReply answerQuestionRich({
    required String question,
    required UserProfile profile,
    required List<WorkoutSession> sessions,
    required Map<String, int> macros,
    required List<Exercise> allExercises,
    List<WeeklyScheduleEntry> weeklySchedule = const [],
    int consumedCalories = 0,
    int consumedProtein = 0,
    int waterMlToday = 0,
    List<String> activeSupplements = const [],
    List<String> previousReplies = const [],
  }) {
    final q = question.toLowerCase().trim();
    final exMap = {for (final e in allExercises) e.id: e};

    bool hasAny(List<String> keys) => keys.any((k) => q.contains(k));

    // 1. Greetings / conversational openings
    if (hasAny(['merhaba', 'selam', 'günaydın', 'iyi akşamlar', 'nasılsın', 'kimsin'])) {
      final todayTitle = weeklySchedule.isNotEmpty
          ? weeklySchedule[DateTime.now().weekday - 1].title
          : 'Antrenman';
      return AiChatReply(
        text:
            'Merhaba ${profile.fullName}! Bugünkü takviminde **$todayTitle** görünüyor.\n'
            'Hedefin (${_goalLabel(profile.goal)}) ve ölçülerin (${profile.weightKg} kg, Bel ${profile.waistCm} cm) üzerinden sana özel kas/hareket önerisi, diyet dengesi veya sağlık uyarlaması yapabilirim. Ne üzerine konuşalım?',
      );
    }

    // 1.5. Specific exercise lookup & form coaching ("Bench press nasıl yapılır?", "Squat formu")
    final matchedEx = _findExerciseFromQuery(q, allExercises);
    final asksHowTo = hasAny([
      'nasıl',
      'yapılır',
      'form',
      'tekni',
      'detay',
      'nedir',
      'göster',
      'anlat',
    ]);
    if (matchedEx != null && (asksHowTo || q.split(' ').length <= 4)) {
      final safety = checkExerciseSafety(matchedEx, profile.healthConditions);
      final stepsText = matchedEx.instructionsTr.isNotEmpty
          ? matchedEx.instructionsTr
              .asMap()
              .entries
              .take(4)
              .map((e) => '${e.key + 1}. ${e.value}')
              .join('\n')
          : 'Kontrollü tempoyla tam eklem açıklığında uygula.';
      final warnText = safety != null
          ? '\n\n⚠️ **Sağlık Uyarısı (${healthConditionLabels[safety.condition]}):** ${safety.reasonTr}'
          : '';
      return AiChatReply(
        text:
            '🏋️ **${matchedEx.nameTr}** (${matchedEx.recommendedSetsReps})\n'
            '• **Tempo:** ${matchedEx.tempoTr}\n'
            '• **Nefes:** ${matchedEx.breathingTr}\n'
            '• **Tutuş & Duruş:** ${matchedEx.gripStanceTr}\n\n'
            '**Nasıl Yapılır?**\n$stepsText$warnText',
        referencedExercise: matchedEx,
      );
    }

    // 2. Medical / pain / joint guardrail (region-specific!)
    if (hasAny(['ağrı', 'fıtık', 'sakat', 'tansiyon', 'kalp', 'hamile', 'hastalık', 'menisküs', 'incin', 'acı'])) {
      final activeConds = profile.healthConditions
          .map((c) => healthConditionLabels[c])
          .join(', ');
      HealthCondition? mentioned;
      if (hasAny(['bel', 'fıtık'])) mentioned = HealthCondition.lowerBackPain;
      if (hasAny(['diz', 'menisküs'])) mentioned = HealthCondition.kneePain;
      if (hasAny(['omuz'])) mentioned = HealthCondition.shoulderImpingement;
      if (hasAny(['bilek', 'dirsek'])) mentioned = HealthCondition.wristElbowPain;
      if (hasAny(['boyun'])) mentioned = HealthCondition.neckPain;

      String swapHint = '';
      if (mentioned != null && _contraindications.containsKey(mentioned)) {
        final pairs = _contraindications[mentioned]!.entries.take(3).map((e) {
          final risky = exMap[e.key]?.nameTr ?? e.key;
          final safe = exMap[e.value]?.nameTr ?? e.value;
          return '• $risky yerine → **$safe**';
        }).join('\n');
        swapHint = '\n\nBu bölge için otomatik kaçındığım hareketler:\n$pairs';
      }

      return AiChatReply(
        text:
            '⚠️ [Tıbbi tavsiye değildir]\n'
            'Ağrı veya sakatlık durumunda kesin teşhis için önce hekim/fizyoterapist onayı almalısın.\n'
            'Kayıtlı kısıtların: ${activeConds.isEmpty ? "Seçili değil (Profil > Sağlık Kısıtları bölümünden ekleyebilirsin)" : activeConds}.$swapHint',
        actionType: 'schedule',
        actionLabel: 'Sağlığa Uygun Plan Taslağını Gör',
      );
    }

    // 2.5. Direct workout/list creation from user prompt
    // e.g. "Salı günü için bel dostu omuz ve kol programı hazırla", "evde bacak listesi yap"
    final wantsPlan = hasAny([
      'yap',
      'oluştur',
      'hazırla',
      'ekle',
      'yaz',
      'çıkar',
      'liste',
      'program',
      'plan',
    ]);
    final detectedMuscles = _detectAllMusclesFromQuery(q);
    final isHomePrompt = hasAny(['evde', 'ekipmansız', 'dambıl', 'salonsuz']);
    if (wantsPlan && (detectedMuscles.isNotEmpty || isHomePrompt)) {
      final plan = buildCustomPlanFromPrompt(
        prompt: question,
        profile: profile,
        allExercises: allExercises,
      );
      final bulletList = plan.slots
          .asMap()
          .entries
          .map(
            (e) =>
                '${e.key + 1}. **${plan.exerciseNames[e.key]}** — ${e.value.sets} set × ${e.value.repRange}',
          )
          .join('\n');
      final dayName = turkishWeekdays[plan.targetWeekday - 1];
      return AiChatReply(
        text:
            '**${plan.title}** ($dayName için hazırlandı):\n\n$bulletList\n\n${plan.rationaleTr}',
        workoutPlan: plan,
      );
    }

    // 3. Specific muscle-group targeting
    final muscleMatch = _detectMuscleFromQuery(q);
    if (muscleMatch != null) {
      final safeList = allExercises
          .where((e) =>
              e.primaryMuscles.contains(muscleMatch.$1) &&
              checkExerciseSafety(e, profile.healthConditions) == null)
          .toList()
        ..sort((a, b) =>
            exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));

      final riskyList = allExercises
          .where((e) =>
              e.primaryMuscles.contains(muscleMatch.$1) &&
              checkExerciseSafety(e, profile.healthConditions) != null)
          .toList();

      final offset = previousReplies.length % 2 == 1 && safeList.length > 3 ? 2 : 0;
      final picks = safeList.skip(offset).take(4).toList();
      final lines = picks
          .map((e) =>
              '• **${e.nameTr}** (${e.recommendedSetsReps} • ★ ${exerciseEfficiencyScore(e).toStringAsFixed(1)})')
          .join('\n');
      final warnNote = riskyList.isNotEmpty
          ? '\n\n⚠️ Sağlık kısıtın nedeniyle ${riskyList.map((e) => e.nameTr).take(2).join(', ')} listeden çıkarıldı.'
          : '';

      return AiChatReply(
        text:
            '**${muscleMatch.$2}** için senin profiline uygun en verimli hareketler:\n$lines$warnNote',
        actionType: 'schedule',
        actionLabel: 'Bu Bölgeyi İçeren Plan Taslağı Üret',
      );
    }

    // 4. Home / bodyweight workouts
    if (hasAny(['evde', 'ekipmansız', 'dambıl', 'vücut ağırlığı', 'salonsuz'])) {
      final homePicks = allExercises
          .where((e) =>
              e.environment != 'gym' &&
              checkExerciseSafety(e, profile.healthConditions) == null)
          .toList()
        ..sort((a, b) =>
            exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));
      final lines = homePicks
          .take(5)
          .map((e) => '• **${e.nameTr}** (${e.recommendedSetsReps})')
          .join('\n');
      return AiChatReply(
        text:
            'Ev ortamı için sağlık kısıtlarına uygun seçtiğim hareketler:\n$lines\n\nAşağıdan **"Evde Antrenman"** ortamıyla 7 günlük plan taslağı oluşturabilirsin.',
        actionType: 'schedule',
        actionLabel: 'Evde Antrenman Planı Oluştur',
      );
    }

    // 5. Today's workout / schedule
    if (hasAny(['bugün', 'takvim', 'ne çalış', 'hangi gün', 'split'])) {
      if (weeklySchedule.isNotEmpty) {
        final today = weeklySchedule[DateTime.now().weekday - 1];
        final dayName = turkishWeekdays[today.weekday - 1];
        return AiChatReply(
          text:
              'Bugün **$dayName** — Takvimindeki plan: **${today.title}**.\n'
              '${today.isRestDay ? "Bugün aktif dinlenme günü; hafif yürüyüş ve mobilite çalışması yapabilirsin." : "Antrenman sekmesinden tek dokunuşla canlı seansı başlatabilirsin."}',
          actionType: 'schedule',
          actionLabel: 'Haftalık Planı Düzenle / Yenile',
        );
      }
    }

    // 6. Fat loss / belly fat myth guardrail
    if (hasAny(['göbek', 'bölgesel', 'yağ yak', 'zayıfla', 'kilo ver', 'incel'])) {
      if (profile.restrictCalorieDeficit) {
        return const AiChatReply(
          text:
              '⚠️ [Güvenlik Sınırı]\nProfilindeki yaş veya sağlık bilgilerine göre kalori açığı önerisi güvenlik nedeniyle kapalıdır. Beslenme planın için lütfen bir diyetisyen veya hekimle görüş.',
          actionType: 'nutrition',
          actionLabel: 'Diyet & Beslenme Ekranını Aç',
        );
      }
      final remCal = (macros['calories'] ?? 2200) - consumedCalories;
      return AiChatReply(
        text:
            'Bilimsel olarak seçilen bir kası çalıştırmak yalnızca o bölgedeki yağı eritmez (bölgesel yağ yakımı yoktur).\n'
            'Hedef kalorin **${macros['calories']} kcal**, bugün şu ana kadar **$consumedCalories kcal** işaretledin (kalan: **${remCal.clamp(0, 9999)} kcal**).\n'
            'Düzenli direnç antrenmanı + günlük adım/kardiyo ile genel yağ oranı düştükçe bel çevren de incelir.',
        actionType: 'nutrition',
        actionLabel: 'Diyet & Öğün Takibini Aç',
      );
    }

    // 7. Diet / nutrition / macros / protein
    if (hasAny(['kalori', 'makro', 'beslen', 'diyet', 'protein', 'öğün', 'karbonhidrat', 'yemek'])) {
      if (profile.restrictCalorieDeficit) {
        return const AiChatReply(
          text:
              '⚠️ 18 yaş altı, hamilelik/emzirme veya yeme bozukluğu öyküsü durumunda otomatik kalori açığı reçetesi sunmuyorum. Lütfen bir diyetisyene danış.',
          actionType: 'nutrition',
          actionLabel: 'Beslenme Ekranına Git',
        );
      }
      final targetP = macros['protein'] ?? 150;
      final remP = (targetP - consumedProtein).clamp(0, 999);
      final supNote = activeSupplements.isEmpty
          ? ''
          : '\n• Aktif Takviyelerin: **${activeSupplements.join(', ')}** (Whey/Kreatin diyet ve su hedefine dahil edildi).';
      return AiChatReply(
        text:
            'Bugünkü beslenme durumun:\n'
            '• Tüketilen / Hedef Kalori: **$consumedCalories / ${macros['calories']} kcal**\n'
            '• Protein: **$consumedProtein / $targetP g** (kalan: **$remP g**)\n'
            '• Karbonhidrat: **${macros['carbs']} g** • Yağ: **${macros['fat']} g**$supNote\n\n'
            'Diyet sekmesinden hedefe uygun hazır diyet planını tek tıkla öğünlerine yükleyebilirsin.',
        actionType: 'nutrition',
        actionLabel: 'Hazır Diyet Planlarını Gör',
      );
    }

    // 8. Water & supplements
    if (hasAny(['su', 'kreatin', 'whey', 'takviye', 'magnezyum', 'omega', 'vitamin'])) {
      final waterTarget = (profile.weightKg * 42).round();
      final remWater = (waterTarget - waterMlToday).clamp(0, 9000);
      return AiChatReply(
        text:
            'Su & Takviye Özeti:\n'
            '• Bugün içilen su: **${(waterMlToday / 1000).toStringAsFixed(2)} L** / Hedef: **${(waterTarget / 1000).toStringAsFixed(1)} L** (kalan $remWater ml)\n'
            '• Temel kanıtlı takviyeler: **Kreatin Monohidrat (3–5g/gün)**, ihtiyaca göre **D3+K2** ve **Omega-3**.\n'
            'Böbrek veya kalp rahatsızlığın varsa takviye öncesi hekimine danış.',
        actionType: 'nutrition',
        actionLabel: 'Su & Takviye Takibini Aç',
      );
    }

    // 9. Cardio / conditioning
    if (hasAny(['kardiyo', 'koşu', 'yürüyüş', 'bisiklet', 'kondisyon', 'adım'])) {
      final lowImpact = profile.healthConditions.contains(HealthCondition.kneePain) ||
          profile.healthConditions.contains(HealthCondition.hypertensionHeart);
      return AiChatReply(
        text: lowImpact
            ? 'Sağlık kısıtların nedeniyle yüksek darbeli koşu/HIIT yerine **eğimli yürüyüş, eliptik veya sabit bisiklet** (günde 7.000–9.000 adım, Zone 2 nefes nefese bırakmayan tempo) çok daha güvenlidir.'
            : 'Hedefin (${_goalLabel(profile.goal)}) için haftada 2–3 kez antrenman sonrası **20–30 dk tempolu yürüyüş veya bisiklet** (Zone 2) toparlanmayı bozmadan yağ yakımını ve kondisyonu destekler.',
      );
    }

    // 10. Sleep / recovery / progress summary
    if (hasAny(['gelişim', 'durum', 'özet', 'toparlan', 'uyku', 'yorgun', 'dinlen', 'rekor', '1rm'])) {
      if (sessions.isEmpty) {
        return const AiChatReply(
          text:
              'Henüz kayıtlı antrenman seansın yok; veri olmadan tahmin üretmiyorum. İlk antrenmanını tamamladığında hacim, 1RM ve toparlanma analizini burada özetleyeceğim.',
        );
      }
      final last = sessions.first;
      return AiChatReply(
        text:
            'Gelişim & Toparlanma Özeti:\n'
            '• Toplam kayıtlı seans: **${sessions.length}**\n'
            '• Son antrenman: **${last.dayName}** (${last.totalVolume.round()} kg tonaj)\n'
            '• Ölçülerin: **${profile.weightKg} kg**, Bel **${profile.waistCm} cm**, Tahmini Yağ **%${profile.bodyFatPct.toStringAsFixed(1)}**\n\n'
            'Kas gelişimi için 7–8 saat uyku ve aynı kas grubu için ~48 saat dinlenme önerilir.',
        actionType: 'progress',
        actionLabel: 'Gelişimim & 1RM Rekorlarını Gör',
      );
    }

    // 11. Smart varied fallback for arbitrary free-text questions
    final variant = previousReplies.length % 3;
    if (variant == 0) {
      return AiChatReply(
        text:
            '"$question" soruna doğrudan yardımcı olabilmem için bir konu seçebilir veya daha spesifik sorabilirsin:\n'
            '• Kas/hareket: *"Omuz için ne yapmalıyım?"* veya *"Evde sırt hareketleri"*\n'
            '• Beslenme/diyet: *"Bugün kaç protein kaldı?"* veya *"Yağ yakım diyeti"*\n'
            '• Sağlık: *"Diz ağrım var squat yerine ne yapayım?"*',
      );
    } else if (variant == 1) {
      final today = weeklySchedule.isNotEmpty
          ? weeklySchedule[DateTime.now().weekday - 1].title
          : 'Günlük Plan';
      return AiChatReply(
        text:
            'Bunu netleştirelim: Şu an profilinde hedef **${_goalLabel(profile.goal)}**, bugünkü planın **$today** ve kalan kalorin **${((macros['calories'] ?? 2200) - consumedCalories).clamp(0, 9999)} kcal**.\n'
            'İstersen antrenman, hareket formu, diyet veya ağrı/kısıt uyarlaması hakkında net bir soru sorabilirsin.',
      );
    } else {
      return AiChatReply(
        text:
            'Sorunu doğru yönlendirmek isterim: Antrenman programı kurmak için aşağıdaki **"Sağlığıma Uygun Plan Oluştur"** butonunu kullanabilir, ya da çalışmak istediğin kas adını (ör. *göğüs, sırt, bacak, kol*) yazabilirsin.',
        actionType: 'schedule',
        actionLabel: 'Sağlığıma Uygun Plan Taslağı Üret',
      );
    }
  }

  /// Backwards-compatible text-only wrapper.
  static String answerQuestion({
    required String question,
    required UserProfile profile,
    required List<WorkoutSession> sessions,
    required Map<String, int> macros,
    required List<Exercise> allExercises,
  }) =>
      answerQuestionRich(
        question: question,
        profile: profile,
        sessions: sessions,
        macros: macros,
        allExercises: allExercises,
      ).text;

  static String _goalLabel(String goal) {
    switch (goal) {
      case 'fat_loss':
        return 'Yağ Yakımı';
      case 'strength':
        return 'Güç Kazanımı';
      default:
        return 'Kas Kazanımı (Hipertrofi)';
    }
  }

  /// Builds a concrete, health-adapted exercise list + target weekday
  /// directly from the user's natural-language prompt.
  static AiCustomWorkoutPlan buildCustomPlanFromPrompt({
    required String prompt,
    required UserProfile profile,
    required List<Exercise> allExercises,
  }) {
    final q = prompt.toLowerCase();
    final targetWeekday = _detectWeekdayFromQuery(q) ?? DateTime.now().weekday;
    final muscles = _detectAllMusclesFromQuery(q);
    final isHome = q.contains('evde') ||
        q.contains('ekipmansız') ||
        q.contains('salonsuz');

    // Also include inline health hints from the prompt (e.g. "belimi yormayan")
    final effectiveConditions = List<HealthCondition>.from(
      profile.healthConditions,
    );
    if ((q.contains('bel') || q.contains('fıtık')) &&
        !effectiveConditions.contains(HealthCondition.lowerBackPain)) {
      effectiveConditions.add(HealthCondition.lowerBackPain);
    }
    if ((q.contains('diz') || q.contains('menisküs')) &&
        !effectiveConditions.contains(HealthCondition.kneePain)) {
      effectiveConditions.add(HealthCondition.kneePain);
    }
    if (q.contains('omuz ağrı') &&
        !effectiveConditions.contains(HealthCondition.shoulderImpingement)) {
      effectiveConditions.add(HealthCondition.shoulderImpingement);
    }

    final targetRegions = muscles.isNotEmpty
        ? muscles.map((m) => m.$1).toSet()
        : {
            MuscleRegionId.chest,
            MuscleRegionId.back,
            MuscleRegionId.shoulders,
            MuscleRegionId.quadriceps,
            MuscleRegionId.core,
          };

    final chosen = <Exercise>[];
    final perRegion = targetRegions.length <= 2 ? 3 : 2;
    for (final region in targetRegions) {
      final candidates = allExercises
          .where((e) =>
              e.primaryMuscles.contains(region) &&
              (!isHome || e.environment != 'gym') &&
              checkExerciseSafety(e, effectiveConditions) == null)
          .toList()
        ..sort((a, b) =>
            exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));
      for (final ex in candidates.take(perRegion)) {
        if (!chosen.any((c) => c.id == ex.id)) {
          chosen.add(ex);
        }
      }
    }

    // Fallback if strict filter left fewer than 3 exercises
    if (chosen.length < 3) {
      final extras = allExercises
          .where((e) =>
              (!isHome || e.environment != 'gym') &&
              checkExerciseSafety(e, effectiveConditions) == null &&
              !chosen.any((c) => c.id == e.id))
          .take(4 - chosen.length);
      chosen.addAll(extras);
    }

    // NSCA & Ağırsağlam Scientific Sequencing:
    // Compounds (large muscles) first -> Accessories -> Isolations & Core last
    chosen.sort(
      (a, b) => _exerciseOrderPriority(a).compareTo(_exerciseOrderPriority(b)),
    );
    final ordered = chosen.take(6).toList();
    final hasClinical = effectiveConditions.any(
      (c) =>
          c != HealthCondition.under18 &&
          c != HealthCondition.eatingDisorderHistory,
    );
    final isCardiacOrPregnant =
        effectiveConditions.contains(HealthCondition.hypertensionHeart) ||
        effectiveConditions.contains(HealthCondition.pregnancyNursing);
    final rir = hasClinical ? 3 : 2;
    final compoundRep = isCardiacOrPregnant
        ? '12-15'
        : profile.goal == 'strength' && !hasClinical
            ? '5-6'
            : profile.goal == 'fat_loss'
                ? '10-12'
                : '6-10';

    final slots = ordered.map((ex) {
      final isComp = ex.mechanic == 'compound';
      return ProgramExerciseSlot(
        exerciseId: ex.id,
        sets: isComp ? (hasClinical ? 3 : 4) : 3,
        repRange: isComp ? compoundRep : '12-15',
        restSeconds: isComp
            ? (profile.goal == 'strength' && !hasClinical ? 150 : 120)
            : 75,
        rir: rir,
      );
    }).toList();

    final titleParts = muscles.isNotEmpty
        ? muscles.map((m) => m.$2).take(2).join(' & ')
        : (isHome ? 'Evde Tüm Vücut' : 'Özel Karma');
    final title = 'AI $titleParts Planı';

    final condNote = effectiveConditions.isEmpty
        ? 'NSCA sıralamasına göre (bileşik → izole), RIR $rir ile oluşturuldu.'
        : 'ACSM/ACE/Mayo kurallarına (${effectiveConditions.map((c) => healthConditionLabels[c]).join(', ')}) uygun güvenli hareketler, RIR $rir ile sıralandı.';

    return AiCustomWorkoutPlan(
      title: title,
      targetWeekday: targetWeekday,
      slots: slots,
      exerciseNames: ordered.map((e) => e.nameTr).toList(),
      rationaleTr: condNote,
    );
  }

  static Exercise? _findExerciseFromQuery(
    String q,
    List<Exercise> allExercises,
  ) {
    // Direct Turkish/English name or ID match (prefer longest match)
    Exercise? best;
    var bestLen = 0;
    for (final ex in allExercises) {
      final candidates = [
        ex.nameTr.toLowerCase(),
        ex.name.toLowerCase(),
        ex.id.replaceAll('-', ' '),
      ];
      for (final c in candidates) {
        if (c.length >= 4 && q.contains(c) && c.length > bestLen) {
          best = ex;
          bestLen = c.length;
        }
      }
    }
    if (best != null) return best;

    // Common short aliases users type in chat
    const aliases = <(String, String)>[
      ('bench', 'barbell-bench-press'),
      ('squat', 'barbell-back-squat'),
      ('deadlift', 'conventional-deadlift'),
      ('rdl', 'romanian-deadlift'),
      ('barfiks', 'pull-up'),
      ('şınav', 'push-up'),
      ('lateral raise', 'lateral-raise'),
      ('face pull', 'face-pull'),
      ('hip thrust', 'hip-thrust'),
      ('plank', 'side-plank'),
      ('curl', 'barbell-curl'),
      ('pushdown', 'triceps-pushdown'),
    ];
    for (final a in aliases) {
      if (q.contains(a.$1)) {
        for (final ex in allExercises) {
          if (ex.id == a.$2) return ex;
        }
      }
    }
    return null;
  }

  static int? _detectWeekdayFromQuery(String q) {
    const days = <(String, int)>[
      ('pazartesi', 1),
      ('salı', 2),
      ('çarşamba', 3),
      ('perşembe', 4),
      ('cuma', 5),
      ('cumartesi', 6),
      ('pazar', 7),
    ];
    for (final d in days) {
      if (q.contains(d.$1)) return d.$2;
    }
    return null;
  }

  static List<(MuscleRegionId, String)> _detectAllMusclesFromQuery(String q) {
    const map = <(List<String>, MuscleRegionId, String)>[
      (['göğüs', 'chest', 'bench'], MuscleRegionId.chest, 'Göğüs'),
      (['omuz', 'deltoid'], MuscleRegionId.shoulders, 'Omuz'),
      (['sırt', 'kanat', 'lat'], MuscleRegionId.back, 'Sırt'),
      (['biceps', 'pazu'], MuscleRegionId.biceps, 'Biceps'),
      (['triceps', 'arka kol'], MuscleRegionId.triceps, 'Triceps'),
      (['kol'], MuscleRegionId.biceps, 'Kol'),
      (['bilek', 'kavrama', 'forearm'], MuscleRegionId.forearms, 'Ön Kol'),
      (['bacak', 'quad', 'ön bacak', 'squat'], MuscleRegionId.quadriceps, 'Bacak'),
      (['arka bacak', 'hamstring'], MuscleRegionId.hamstrings, 'Arka Bacak'),
      (['kalça', 'popo', 'glute'], MuscleRegionId.glutes, 'Kalça'),
      (['baldır', 'kalf', 'calf'], MuscleRegionId.calves, 'Baldır'),
      (['karın', 'baklava', 'core', 'six pack'], MuscleRegionId.core, 'Karın'),
      (['boyun', 'ense'], MuscleRegionId.headNeck, 'Boyun'),
    ];
    final out = <(MuscleRegionId, String)>[];
    final seen = <MuscleRegionId>{};
    for (final item in map) {
      if (item.$1.any((k) => q.contains(k)) && seen.add(item.$2)) {
        out.add((item.$2, item.$3));
      }
    }
    return out;
  }

  static (MuscleRegionId, String)? _detectMuscleFromQuery(String q) {
    final all = _detectAllMusclesFromQuery(q);
    return all.isNotEmpty ? all.first : null;
  }
}
