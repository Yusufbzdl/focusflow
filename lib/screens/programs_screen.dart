import 'package:flutter/material.dart';
import '../data/muscles_data.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../services/health_ai_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

/// Weekly Calendar (Pazartesi -> Pazar) + Day-by-Day Custom Plan Builder + Program Templates
class ProgramsScreen extends StatelessWidget {
  final AppState state;
  const ProgramsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final exMap = state.exerciseMap;
    final todayWeekday = DateTime.now().weekday; // 1..7

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      children: [
        // Weekly Schedule Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HAFTALIK ÇALIŞMA TAKVİMİ',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppColors.volt,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Planım & Takvim',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
              ],
            ),
            FilledButton.icon(
              onPressed: () =>
                  _showDayPlanBuilder(context, state, todayWeekday),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.volt,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Gün Planla',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Görsel Ekran 6: 5 Adımlı Program Oluşturucu Sihirbazı Kartı
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          onTap: () => _showProgramWizard(context, state),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_fix_high_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7 Adımlı Program Oluşturucu',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Hedef, kas grubu, ekipman, seviye, süre ve sağlık kısıtına göre kur.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.volt),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 7-Day Weekly Calendar (Pazartesi -> Pazar)
        ...state.weeklySchedule.map((entry) {
          final isToday = entry.weekday == todayWeekday;
          final dayLabel = turkishWeekdays[entry.weekday - 1];

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BentoCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderColor: isToday ? AppColors.borderStrong : AppColors.border,
              color: isToday ? const Color(0xFF1A1432) : AppColors.surface,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.volt
                          : entry.isRestDay
                          ? AppColors.bg
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dayLabel.substring(0, 3).toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: isToday
                            ? Colors.white
                            : entry.isRestDay
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              dayLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.voltSoft,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: const Text(
                                  'BUGÜN',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.volt,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: entry.isRestDay
                                ? AppColors.textSecondary
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (entry.customSlots.isNotEmpty)
                          Text(
                            '${entry.customSlots.length} özel hareket • ${entry.customSlots.fold<int>(0, (s, e) => s + e.sets)} toplam set',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.cyan,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bu günü düzenle',
                    onPressed: () =>
                        _showDayPlanBuilder(context, state, entry.weekday),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (!entry.isRestDay)
                    FilledButton(
                      onPressed: () {
                        if (!state.startScheduleDay(entry.weekday)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Önce açık antrenmanı tamamlayın veya iptal edin.',
                              ),
                            ),
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.volt,
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text(
                        'Başlat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 22),

        // Ready-Made Scientific Templates
        const SectionLabel('Hazır Bilimsel Program Şablonları'),
        const SizedBox(height: 10),
        ...state.programs.map(
          (prog) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${levelLabels[prog.level] ?? prog.level} • ${prog.daysPerWeek} GÜN/HAFTA',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.volt,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prog.name,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prog.descriptionTr,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...prog.days.map(
                    (day) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    day.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    day.focusTr,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              FilledButton.icon(
                                onPressed: () {
                                  if (!state.startProgramDay(prog, day)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Önce açık antrenmanı tamamlayın veya iptal edin.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.volt,
                                  foregroundColor: Colors.white,
                                  visualDensity: VisualDensity.compact,
                                ),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Başlat',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: day.exercises
                                .map(
                                  (s) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Text(
                                      '${exMap[s.exerciseId]?.nameTr ?? s.exerciseId} ${s.sets}×${s.repRange}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Full Day-by-Day Custom Plan Builder:
  /// Pick weekday (Pazartesi..Pazar), filter by muscle (e.g. Omuz), pick exercises,
  /// set exact Set count & Rep range, or mark as Rest Day!
  void _showDayPlanBuilder(
    BuildContext context,
    AppState state,
    int initialWeekday,
  ) {
    var weekday = initialWeekday;
    final current = state.weeklySchedule.firstWhere(
      (e) => e.weekday == weekday,
    );
    final titleCtrl = TextEditingController(text: current.title);
    final exerciseQueryCtrl = TextEditingController();
    var isRest = current.isRestDay;
    MuscleRegionId? muscleFilter;
    final slots = List<ProgramExerciseSlot>.from(current.customSlots);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final filteredEx =
              state.allExercises.where((e) {
                if (!e.nameTr.toLowerCase().contains(
                  exerciseQueryCtrl.text.trim().toLowerCase(),
                )) {
                  return false;
                }
                if (muscleFilter == null) return true;
                return e.primaryMuscles.contains(muscleFilter);
              }).toList()..sort(
                (a, b) => exerciseEfficiencyScore(
                  b,
                ).compareTo(exerciseEfficiencyScore(a)),
              );

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.9,
            maxChildSize: 0.96,
            builder: (_, scrollCtrl) => Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Haftalık Gün Planlayıcı',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          key: ValueKey(weekday),
                          initialValue: weekday,
                          decoration: const InputDecoration(labelText: 'Gün'),
                          items: List.generate(
                            7,
                            (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text(turkishWeekdays[i]),
                            ),
                          ),
                          onChanged: (v) {
                            if (v != null) {
                              final nextDay = state.weeklySchedule.firstWhere(
                                (entry) => entry.weekday == v,
                              );
                              setModalState(() {
                                weekday = v;
                                titleCtrl.text = nextDay.title;
                                isRest = nextDay.isRestDay;
                                slots
                                  ..clear()
                                  ..addAll(nextDay.customSlots);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Antrenman Adı (ör. Omuz & Kol)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Dinlenme Günü Olarak İşaretle',
                      style: TextStyle(fontSize: 13),
                    ),
                    value: isRest,
                    activeThumbColor: AppColors.volt,
                    onChanged: (v) => setModalState(() => isRest = v),
                  ),
                  if (!isRest) ...[
                    // Selected exercises with editable set counts!
                    if (slots.isNotEmpty) ...[
                      Text(
                        'Seçilen Hareketler (${slots.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.volt,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 112,
                        child: ListView.builder(
                          itemCount: slots.length,
                          itemBuilder: (_, idx) {
                            final sl = slots[idx];
                            final exName =
                                state.exerciseMap[sl.exerciseId]?.nameTr ??
                                sl.exerciseId;
                            return Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    exName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 18,
                                  ),
                                  onPressed: () => setModalState(() {
                                    if (sl.sets > 1) {
                                      slots[idx] = ProgramExerciseSlot(
                                        exerciseId: sl.exerciseId,
                                        sets: sl.sets - 1,
                                        repRange: sl.repRange,
                                      );
                                    } else {
                                      slots.removeAt(idx);
                                    }
                                  }),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Tekrar aralığını seç',
                                  initialValue: sl.repRange,
                                  onSelected: (repRange) => setModalState(() {
                                    slots[idx] = ProgramExerciseSlot(
                                      exerciseId: sl.exerciseId,
                                      sets: sl.sets,
                                      repRange: repRange,
                                    );
                                  }),
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: '5-8',
                                      child: Text('5–8 tekrar'),
                                    ),
                                    PopupMenuItem(
                                      value: '6-10',
                                      child: Text('6–10 tekrar'),
                                    ),
                                    PopupMenuItem(
                                      value: '8-12',
                                      child: Text('8–12 tekrar'),
                                    ),
                                    PopupMenuItem(
                                      value: '10-15',
                                      child: Text('10–15 tekrar'),
                                    ),
                                    PopupMenuItem(
                                      value: '12-20',
                                      child: Text('12–20 tekrar'),
                                    ),
                                  ],
                                  child: Text(
                                    '${sl.sets}×${sl.repRange}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.volt,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 18,
                                  ),
                                  onPressed: () => setModalState(() {
                                    slots[idx] = ProgramExerciseSlot(
                                      exerciseId: sl.exerciseId,
                                      sets: (sl.sets + 1).clamp(1, 10),
                                      repRange: sl.repRange,
                                    );
                                  }),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    // Muscle Filter for picking exercises
                    SizedBox(
                      height: 34,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ChoiceChip(
                            label: const Text(
                              'Tümü',
                              style: TextStyle(fontSize: 11),
                            ),
                            selected: muscleFilter == null,
                            onSelected: (_) =>
                                setModalState(() => muscleFilter = null),
                          ),
                          ...muscleGroupsData.map(
                            (m) => Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: ChoiceChip(
                                label: Text(
                                  m.nameTr,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: muscleFilter == m.id,
                                onSelected: (_) =>
                                    setModalState(() => muscleFilter = m.id),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: exerciseQueryCtrl,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'Hareket ara',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        itemCount: filteredEx.length,
                        itemBuilder: (_, i) {
                          final ex = filteredEx[i];
                          final score = exerciseEfficiencyScore(ex);
                          final added = slots.any((s) => s.exerciseId == ex.id);
                          return ListTile(
                            dense: true,
                            title: Text(
                              ex.nameTr,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '★ ${score.toStringAsFixed(1)} • ${equipmentLabels[ex.equipment] ?? ex.equipment}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Icon(
                              added
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                              color: added ? AppColors.emerald : AppColors.volt,
                            ),
                            onTap: () => setModalState(() {
                              if (added) {
                                slots.removeWhere((s) => s.exerciseId == ex.id);
                              } else {
                                slots.add(
                                  ProgramExerciseSlot(
                                    exerciseId: ex.id,
                                    sets: 4,
                                    repRange: '8-12',
                                  ),
                                );
                              }
                            }),
                          );
                        },
                      ),
                    ),
                  ] else
                    const Spacer(),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      onPressed: () {
                        state.updateScheduleDay(
                          WeeklyScheduleEntry(
                            weekday: weekday,
                            title: isRest
                                ? 'Aktif Dinlenme'
                                : (titleCtrl.text.trim().isEmpty
                                      ? 'Özel Antrenman'
                                      : titleCtrl.text.trim()),
                            isRestDay: isRest,
                            customSlots: isRest ? const [] : slots,
                          ),
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${turkishWeekdays[weekday - 1]} planı kaydedildi!',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.volt,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'Takvime Kaydet',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showProgramWizard(BuildContext context, AppState state) {
    var step = 1;
    var goal = state.userProfile.goal;
    final selectedMuscles = <MuscleRegionId>{
      MuscleRegionId.chest,
      MuscleRegionId.back,
      MuscleRegionId.shoulders,
      MuscleRegionId.quadriceps,
    };
    var env = 'gym';
    var level = 'intermediate';
    var daysPerWeek = 4;
    var sessionMins = 60;
    final selectedConds = List<HealthCondition>.from(
      state.userProfile.healthConditions,
    );
    final nameCtrl = TextEditingController(text: 'Kişisel Bilimsel Programım');

    const goals = [
      ('hypertrophy', 'Kas Kazanımı', 'Daha fazla kas kütlesi', Icons.fitness_center_rounded),
      ('fat_loss', 'Yağ Kaybı', 'Daha fit bir görünüm', Icons.local_fire_department_rounded),
      ('strength', 'Güç Kazanımı', 'Daha fazla kaldırma gücü', Icons.bolt_rounded),
    ];
    const muscleChoices = [
      (MuscleRegionId.chest, 'Göğüs'),
      (MuscleRegionId.back, 'Sırt'),
      (MuscleRegionId.shoulders, 'Omuz'),
      (MuscleRegionId.biceps, 'Biceps'),
      (MuscleRegionId.triceps, 'Triceps'),
      (MuscleRegionId.quadriceps, 'Ön Bacak'),
      (MuscleRegionId.hamstrings, 'Arka Bacak'),
      (MuscleRegionId.glutes, 'Kalça'),
      (MuscleRegionId.core, 'Karın & Core'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final previewProfile = UserProfile(
            fullName: state.userProfile.fullName,
            isMale: state.userProfile.isMale,
            age: state.userProfile.age,
            heightCm: state.userProfile.heightCm,
            weightKg: state.userProfile.weightKg,
            neckCm: state.userProfile.neckCm,
            shoulderCm: state.userProfile.shoulderCm,
            chestCm: state.userProfile.chestCm,
            waistCm: state.userProfile.waistCm,
            hipCm: state.userProfile.hipCm,
            armCm: state.userProfile.armCm,
            thighCm: state.userProfile.thighCm,
            bodyFatPct: state.userProfile.bodyFatPct,
            goal: goal,
            avatarStyle: state.userProfile.avatarStyle,
            healthConditions: selectedConds,
            photosPrivateByDefault: state.userProfile.photosPrivateByDefault,
            shareMeasurementsWithCoach:
                state.userProfile.shareMeasurementsWithCoach,
          );
          final proposal = HealthAiService.buildAdaptedSchedule(
            profile: previewProfile,
            allExercises: state.allExercises,
            daysPerWeek: daysPerWeek,
            environment: env,
            focusMuscles: selectedMuscles,
            level: level,
          );

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => SingleChildScrollView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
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
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'Program Oluşturucu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // 7 Step Circles (PDF Bölüm 7)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(7, (i) {
                      final idx = i + 1;
                      final active = idx == step;
                      final done = idx < step;
                      return Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: (active || done)
                                  ? AppColors.primaryGradient
                                  : null,
                              color: (active || done)
                                  ? null
                                  : AppColors.surfaceElevated,
                            ),
                            child: Text(
                              '$idx',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: (active || done)
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                            ),
                          ),
                          if (i < 6)
                            Container(
                              width: 12,
                              height: 2,
                              color: done
                                  ? AppColors.volt
                                  : AppColors.borderStrong,
                            ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(height: 20),

                  if (step == 1) ...[
                    const Center(
                      child: Text(
                        'Hedefini Seç',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Center(
                      child: Text(
                        'Amacına uygun en iyi programı oluşturalım.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...goals.map((g) {
                      final sel = goal == g.$1;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BentoCard(
                          onTap: () => setModalState(() => goal = g.$1),
                          borderColor:
                              sel ? AppColors.volt : AppColors.border,
                          color: sel
                              ? const Color(0xFF1F1638)
                              : AppColors.surfaceElevated,
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.voltSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(g.$4, color: AppColors.volt),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      g.$2,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      g.$3,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (sel)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.volt,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ] else if (step == 2) ...[
                    const Text(
                      'Odak Kas Gruplarını Seç',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Öncelik vermek istediğin kas bölgelerini işaretle.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: muscleChoices.map((mc) {
                        final active = selectedMuscles.contains(mc.$1);
                        return FilterChip(
                          label: Text(mc.$2),
                          selected: active,
                          selectedColor: AppColors.voltSoft,
                          onSelected: (v) => setModalState(() {
                            if (v) {
                              selectedMuscles.add(mc.$1);
                            } else if (selectedMuscles.length > 1) {
                              selectedMuscles.remove(mc.$1);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                  ] else if (step == 3) ...[
                    const Text(
                      'Ekipman & Ortam',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'gym', label: Text('Spor Salonu')),
                        ButtonSegment(value: 'home', label: Text('Evde Antrenman')),
                      ],
                      selected: {env},
                      onSelectionChanged: (s) =>
                          setModalState(() => env = s.first),
                    ),
                  ] else if (step == 4) ...[
                    const Text(
                      'Deneyim Seviyesi',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'beginner', label: Text('Başlangıç')),
                        ButtonSegment(value: 'intermediate', label: Text('Orta')),
                        ButtonSegment(value: 'expert', label: Text('İleri')),
                      ],
                      selected: {level},
                      onSelectionChanged: (s) =>
                          setModalState(() => level = s.first),
                    ),
                  ] else if (step == 5) ...[
                    const Text(
                      'Takvim & Seans Süresi',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 3, label: Text('3 Gün')),
                        ButtonSegment(value: 4, label: Text('4 Gün')),
                        ButtonSegment(value: 5, label: Text('5 Gün')),
                      ],
                      selected: {daysPerWeek},
                      onSelectionChanged: (s) =>
                          setModalState(() => daysPerWeek = s.first),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 45, label: Text('45 dk')),
                        ButtonSegment(value: 60, label: Text('60 dk')),
                        ButtonSegment(value: 75, label: Text('75 dk')),
                      ],
                      selected: {sessionMins},
                      onSelectionChanged: (s) =>
                          setModalState(() => sessionMins = s.first),
                    ),
                  ] else if (step == 6) ...[
                    const Text(
                      'Sağlık Kontrolü & Önizleme',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: HealthCondition.values.map((c) {
                        final active = selectedConds.contains(c);
                        return FilterChip(
                          label: Text(
                            healthConditionLabels[c] ?? c.name,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: active,
                          selectedColor: AppColors.coralSoft,
                          onSelected: (v) => setModalState(() {
                            if (v) {
                              if (!selectedConds.contains(c)) {
                                selectedConds.add(c);
                              }
                            } else {
                              selectedConds.remove(c);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      proposal.rationaleTr,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...proposal.proposedSchedule.map((d) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          '• ${turkishWeekdays[d.weekday - 1]}: ${d.title}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      );
                    }),
                  ] else ...[
                    const Text(
                      'Programına İsim Ver & Kaydet',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Program Adı',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Seçilenler: $daysPerWeek gün/hafta • $sessionMins dk • ${env == 'home' ? 'Ev' : 'Salon'} • ${levelLabels[level] ?? level}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (step > 1)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setModalState(() => step--),
                            child: const Text('Geri'),
                          ),
                        ),
                      if (step > 1) const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () async {
                              if (step < 7) {
                                setModalState(() => step++);
                              } else {
                                final progName = nameCtrl.text.trim().isEmpty
                                    ? proposal.title
                                    : nameCtrl.text.trim();
                                await state.updateUserProfile(previewProfile);
                                await state.applyAiSchedule(
                                  proposal.proposedSchedule,
                                );
                                state.addCustomProgram(
                                  WorkoutProgram(
                                    id: 'wiz-${DateTime.now().millisecondsSinceEpoch}',
                                    name: progName,
                                    subtitle:
                                        '$daysPerWeek Gün • $sessionMins dk',
                                    descriptionTr: proposal.rationaleTr,
                                    level: level,
                                    daysPerWeek: daysPerWeek,
                                    goalTr: goal,
                                    days: proposal.proposedSchedule
                                        .where((d) => !d.isRestDay)
                                        .map(
                                          (d) => ProgramDay(
                                            id: 'wiz-d-${d.weekday}',
                                            name:
                                                '${turkishWeekdays[d.weekday - 1]} • ${d.title}',
                                            focusTr:
                                                '${d.customSlots.length} Hareket',
                                            exercises: d.customSlots,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"$progName" kaydedildi ve takvime uygulandı!',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            child: Text(
                              step < 7
                                  ? 'Devam Et →'
                                  : 'Onayla, Kaydet & Takvime Uygula',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
