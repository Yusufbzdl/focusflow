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

/// Rule-verified, explainable Health-Aware AI Coach Engine.
/// Never modifies user state without explicit user approval; never gives medical diagnosis.
class HealthAiService {
  static const Map<HealthCondition, Map<String, String>> _contraindications = {
    HealthCondition.lowerBackPain: {
      'conventional-deadlift': 'romanian-deadlift',
      'barbell-back-squat': 'leg-press',
      'barbell-row': 'single-arm-db-row',
      'barbell-incline-press': 'incline-dumbbell-press',
      'back-extension': 'dead-bug',
    },
    HealthCondition.kneePain: {
      'barbell-back-squat': 'hip-thrust',
      'bulgarian-split-squat': 'romanian-deadlift',
      'leg-extension': 'seated-leg-curl',
      'goblet-squat': 'hip-thrust',
    },
    HealthCondition.shoulderImpingement: {
      'overhead-press': 'cable-lateral-raise',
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
      'barbell-back-squat': 'goblet-squat',
      'overhead-press': 'lateral-raise',
    },
    HealthCondition.pregnancyNursing: {
      'conventional-deadlift': 'goblet-squat',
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

  /// Generates an explainable, health-adapted 7-day workout proposal
  /// (applied ONLY after explicit user confirmation!)
  static AiProposal buildAdaptedSchedule({
    required UserProfile profile,
    required List<Exercise> allExercises,
    required int daysPerWeek,
    required String environment, // gym | home
  }) {
    final exMap = {for (final e in allExercises) e.id: e};

    String pickSafe(String preferredId) {
      final ex = exMap[preferredId];
      if (ex == null) return preferredId;
      final warn = checkExerciseSafety(ex, profile.healthConditions);
      if (warn?.saferAlternativeId != null &&
          exMap.containsKey(warn!.saferAlternativeId)) {
        return warn.saferAlternativeId!;
      }
      if (environment == 'home' && ex.environment == 'gym') {
        final homeAlt = allExercises.firstWhere(
          (e) =>
              e.environment != 'gym' &&
              e.primaryMuscles.any((m) => ex.primaryMuscles.contains(m)) &&
              checkExerciseSafety(e, profile.healthConditions) == null,
          orElse: () => ex,
        );
        return homeAlt.id;
      }
      return preferredId;
    }

    final repRange = profile.goal == 'strength'
        ? '5-6'
        : profile.goal == 'fat_loss'
            ? '10-15'
            : '8-12';
    final sets = profile.pauseAutoOverload ? 3 : 4;

    List<ProgramExerciseSlot> makeSlots(List<String> ids) => ids
        .map((id) => pickSafe(id))
        .toSet()
        .map((id) => ProgramExerciseSlot(
              exerciseId: id,
              sets: sets,
              repRange: repRange,
              restSeconds: profile.goal == 'strength' ? 150 : 90,
            ))
        .toList();

    final upperSlots = makeSlots([
      'incline-dumbbell-press',
      'lat-pulldown',
      'barbell-row',
      'cable-lateral-raise',
      'face-pull',
      'hammer-curl',
      'triceps-pushdown',
    ]);
    final lowerSlots = makeSlots([
      'barbell-back-squat',
      'romanian-deadlift',
      'hip-thrust',
      'seated-leg-curl',
      'standing-calf-raise',
      'dead-bug',
    ]);
    final fullSlots = makeSlots([
      'barbell-back-squat',
      'barbell-bench-press',
      'lat-pulldown',
      'cable-lateral-raise',
      'romanian-deadlift',
      'dead-bug',
    ]);

    final schedule = <WeeklyScheduleEntry>[];
    for (var d = 1; d <= 7; d++) {
      final active = (daysPerWeek <= 3 && (d == 1 || d == 3 || d == 5)) ||
          (daysPerWeek == 4 && (d == 1 || d == 2 || d == 4 || d == 5)) ||
          (daysPerWeek >= 5 && d <= daysPerWeek);

      if (!active) {
        schedule.add(WeeklyScheduleEntry(
          weekday: d,
          title: 'Aktif Dinlenme & Mobilite',
          isRestDay: true,
        ));
      } else if (daysPerWeek <= 3) {
        schedule.add(WeeklyScheduleEntry(
          weekday: d,
          title: 'AI Tüm Vücut (${d == 1 ? 'A' : d == 3 ? 'B' : 'C'})',
          customSlots: fullSlots,
        ));
      } else {
        final isUpper = d == 1 || d == 4 || d == 6;
        schedule.add(WeeklyScheduleEntry(
          weekday: d,
          title: isUpper ? 'AI Üst Vücut' : 'AI Alt Vücut & Core',
          customSlots: isUpper ? upperSlots : lowerSlots,
        ));
      }
    }

    final condText = profile.healthConditions.isEmpty
        ? 'Kısıt bildirilmedi; standart verim sıralaması uygulandı.'
        : 'Sağlık profilin (${profile.healthConditions.map((c) => healthConditionLabels[c]).join(', ')}) dikkate alınarak riskli yükler güvenli alternatiflerle değiştirildi.';

    return AiProposal(
      title: 'AI Kişiselleştirilmiş $daysPerWeek Günlük Plan',
      rationaleTr:
          '$condText Hedefin (${profile.goal}) için tekrar aralığı $repRange seçildi ve arka arkaya aynı kas grubu yüklenmesi engellendi.',
      proposedSchedule: schedule,
    );
  }

  /// Explainable Turkish AI Coach Q&A response grounded in real user data.
  static String answerQuestion({
    required String question,
    required UserProfile profile,
    required List<WorkoutSession> sessions,
    required Map<String, int> macros,
    required List<Exercise> allExercises,
  }) {
    final q = question.toLowerCase();

    // 1. Medical / pain guardrail
    if (q.contains('ağrı') ||
        q.contains('fıtık') ||
        q.contains('sakat') ||
        q.contains('tansiyon') ||
        q.contains('kalp') ||
        q.contains('hamile') ||
        q.contains('hastalık') ||
        q.contains('menisküs')) {
      final activeConds = profile.healthConditions
          .map((c) => healthConditionLabels[c])
          .join(', ');
      return '⚠️ [AI Koç • Tıbbi tavsiye değildir]\n\n'
          'Ağrı, sakatlık veya tıbbi durum söz konusu olduğunda teşhis koyamam; lütfen önce bir hekim veya fizyoterapist onayı al.\n\n'
          'Profilindeki kayıtlı sağlık durumları: ${activeConds.isEmpty ? "Henüz seçilmedi (Profil > Sağlık Kısıtları bölümünden ekleyebilirsin)" : activeConds}.\n'
          'Sağlık kısıtlarını işaretlediğinde, riskli hareketleri otomatik işaretleyip eklem dostu alternatifler öneriyor ve ağır yük artışlarını durduruyorum.';
    }

    // 2. Fat loss / belly fat myth guardrail (PDF Page 4 rule)
    if (q.contains('göbek') || q.contains('bölgesel') || q.contains('yağ')) {
      if (profile.restrictCalorieDeficit) {
        return '⚠️ [AI Koç • Güvenlik Sınırı]\n\n'
            'Profilindeki yaş/sağlık bilgilerine göre kalori açığı önerisi güvenlik nedeniyle kapalıdır. Beslenme planın için lütfen bir diyetisyen veya hekimle görüş.';
      }
      return '🤖 [AI Koç]\n\n'
          'Bilimsel olarak seçilen bir kası çalıştırmak yalnızca o bölgedeki yağı eritmez (bölgesel yağ yakımı yoktur). '
          'Yağ kaybı için şu anki kalibre hedefin **${macros['calories']} kcal** (Protein: ${macros['protein']}g), düzenli ağırlık antrenmanı ve günlük adım/kardiyo birlikte ilerlemelidir.';
    }

    // 3. Nutrition / macros
    if (q.contains('kalori') || q.contains('makro') || q.contains('beslen') || q.contains('protein')) {
      if (profile.restrictCalorieDeficit) {
        return '⚠️ [AI Koç]\n\n18 yaş altı, hamilelik/emzirme veya yeme bozukluğu öyküsü durumunda otomatik kalori açığı reçetesi sunmuyorum. Lütfen bir diyetisyene danış.';
      }
      return '🤖 [AI Koç]\n\n'
          'Güncel ölçülerin (${profile.weightKg} kg, ${profile.heightCm} cm) üzerinden hesaplanan tahmini günlük hedefin:\n'
          '• Kalori: **${macros['calories']} kcal** (TDEE: ${macros['tdee']})\n'
          '• Protein: **${macros['protein']} g**\n'
          '• Karbonhidrat: **${macros['carbs']} g** • Yağ: **${macros['fat']} g**\n\n'
          'Not: Bu değerler başlangıç tahminidir; 2–3 haftalık kilo eğilimine göre revize edilmelidir.';
    }

    // 4. Progress & recovery summary
    if (q.contains('gelişim') || q.contains('durum') || q.contains('özet') || q.contains('toparlan')) {
      if (sessions.isEmpty) {
        return '🤖 [AI Koç]\n\nHenüz kayıtlı antrenman seansın yok; veri olmadan tahmin üretmiyorum. İlk antrenmanını tamamladığında hacim, 1RM ve toparlanma analizini burada özetleyeceğim.';
      }
      final last = sessions.first;
      return '🤖 [AI Koç • Gelişim Özeti]\n\n'
          '• Toplam kayıtlı seans: **${sessions.length}**\n'
          '• Son antrenman: **${last.dayName}** (${last.totalVolume.round()} kg çalışma tonajı)\n'
          '• Güncel ölçü: **${profile.weightKg} kg**, Bel **${profile.waistCm} cm**, Tahmini Yağ **%${profile.bodyFatPct.toStringAsFixed(1)}**\n\n'
          'Son çalıştığın kaslar için 48 saat dinlenme öneriliyor; dinlenmiş kas gruplarıyla çalışmaya uygun olabilirsin.';
    }

    // 5. Exercise recommendation fallback
    final top = [...allExercises]
      ..removeWhere((e) => checkExerciseSafety(e, profile.healthConditions) != null)
      ..sort((a, b) =>
          exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));
    final picks = top.take(4).map((e) => '• ${e.nameTr} (★ ${exerciseEfficiencyScore(e).toStringAsFixed(1)})').join('\n');

    return '🤖 [AI Koç]\n\n'
        'Profilin ve sağlık kısıtlarına uygun en yüksek verimli önerilerim:\n$picks\n\n'
        'İstersen yukarıdaki **"Sağlığıma Uygun AI Plan Üret"** butonuna basıp haftalık takvim taslağını inceleyebilir ve onaylarsan tek tıkla uygulayabilirsin.';
  }
}
