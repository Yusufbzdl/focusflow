import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../services/health_ai_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'athletic_widgets.dart';
import 'exercise_detail_sheet.dart';

/// Opens the globally accessible AI Coach & Health Adaptation modal.
/// Clearly labeled as AI, non-medical, and requires explicit user confirmation
/// before modifying the weekly workout schedule.
void showAiCoachSheet(BuildContext context, AppState state) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.96,
      minChildSize: 0.55,
      builder: (_, scrollCtrl) =>
          _AiCoachContent(state: state, scrollCtrl: scrollCtrl),
    ),
  );
}

class _ChatMessage {
  final bool isUser;
  final String text;
  final String? actionType;
  final String? actionLabel;
  final AiCustomWorkoutPlan? workoutPlan;
  final Exercise? exercise;
  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.actionType,
    this.actionLabel,
    this.workoutPlan,
    this.exercise,
  });
}

class _AiCoachContent extends StatefulWidget {
  final AppState state;
  final ScrollController scrollCtrl;

  const _AiCoachContent({required this.state, required this.scrollCtrl});

  @override
  State<_AiCoachContent> createState() => _AiCoachContentState();
}

class _AiCoachContentState extends State<_AiCoachContent> {
  int _mode = 0; // 0: Sağlık & Plan Sihirbazı, 1: AI Sohbet
  int _daysPerWeek = 4;
  String _environment = 'gym'; // gym | home
  AiProposal? _proposal;
  final TextEditingController _chatCtrl = TextEditingController();
  final List<_ChatMessage> _chat = [];

  @override
  void initState() {
    super.initState();
    final p = widget.state.userProfile;
    final condText = p.healthConditions.isEmpty
        ? 'Kayıtlı sağlık kısıtın yok.'
        : 'Aktif sağlık kısıtların: ${p.healthConditions.map((c) => healthConditionLabels[c]).join(', ')}.';
    _chat.add(
      _ChatMessage(
        isUser: false,
        text:
            'Merhaba ${p.fullName}! Ben FocusFlow AI Koç.\n$condText\n'
            'Sana özel güvenli program taslağı üretebilir veya ölçü/beslenme/hareket sorularını yanıtlayabilirim. '
            'Onayın olmadan takvimini asla değiştirmem.',
      ),
    );
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }

  void _generateProposal() {
    final prop = HealthAiService.buildAdaptedSchedule(
      profile: widget.state.userProfile,
      allExercises: widget.state.allExercises,
      daysPerWeek: _daysPerWeek,
      environment: _environment,
    );
    setState(() => _proposal = prop);
  }

  void _sendQuestion(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    _chatCtrl.clear();
    final st = widget.state;
    final prevAi = _chat.where((m) => !m.isUser).map((m) => m.text).toList();
    final reply = HealthAiService.answerQuestionRich(
      question: q,
      profile: st.userProfile,
      sessions: st.sessions,
      macros: st.calibratedMacros,
      allExercises: st.allExercises,
      weeklySchedule: st.weeklySchedule,
      consumedCalories: st.consumedCalories,
      consumedProtein: st.consumedProtein,
      waterMlToday: st.waterMlToday,
      activeSupplements: st.supplements
          .where((s) => s.takenToday)
          .map((s) => s.name)
          .toList(),
      previousReplies: prevAi,
    );
    setState(() {
      _chat.add(_ChatMessage(isUser: true, text: q));
      _chat.add(
        _ChatMessage(
          isUser: false,
          text: reply.text,
          actionType: reply.actionType,
          actionLabel: reply.actionLabel,
          workoutPlan: reply.workoutPlan,
          exercise: reply.referencedExercise,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = state.userProfile;
    final exMap = state.exerciseMap;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x668B5CF6),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Koç',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Her zaman yanında, her adımda destekçin • Tıbbi tavsiye değildir',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  icon: Icon(Icons.health_and_safety_rounded, size: 16),
                  label: Text('Sağlık & Plan'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: Icon(Icons.chat_bubble_outline_rounded, size: 16),
                  label: Text('AI Sohbet'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _mode == 0
                ? _buildPlannerTab(p, exMap)
                : _buildChatTab(),
          ),
        ],
      ),
    );
  }

  Widget _buildPlannerTab(UserProfile p, Map<String, Exercise> exMap) {
    final state = widget.state;
    return ListView(
      controller: widget.scrollCtrl,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        // Medical Disclaimer Banner
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0x1AFF9F1C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x55FF9F1C)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.medical_information_rounded,
                color: AppColors.orange,
                size: 18,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'AI Koç tıbbi tavsiye vermez. Ağrı, fıtık, kalp/tansiyon veya hamilelik gibi durumlarda önce hekim veya fizyoterapist onayı alın.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Quick Health Condition Toggles directly inside AI Coach too!
        const SectionLabel('Sağlık Durumların & Kısıtların'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: HealthCondition.values.map((cond) {
            final selected = p.healthConditions.contains(cond);
            return FilterChip(
              label: Text(
                healthConditionLabels[cond] ?? cond.name,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              selected: selected,
              selectedColor: AppColors.coralSoft,
              checkmarkColor: AppColors.coral,
              side: BorderSide(
                color: selected ? AppColors.coral : AppColors.border,
              ),
              onSelected: (val) {
                final updatedList = List<HealthCondition>.from(
                  p.healthConditions,
                );
                if (val) {
                  if (!updatedList.contains(cond)) updatedList.add(cond);
                } else {
                  updatedList.remove(cond);
                }
                state.updateUserProfile(
                  UserProfile(
                    fullName: p.fullName,
                    isMale: p.isMale,
                    age: p.age,
                    heightCm: p.heightCm,
                    weightKg: p.weightKg,
                    neckCm: p.neckCm,
                    shoulderCm: p.shoulderCm,
                    chestCm: p.chestCm,
                    waistCm: p.waistCm,
                    hipCm: p.hipCm,
                    armCm: p.armCm,
                    thighCm: p.thighCm,
                    bodyFatPct: p.bodyFatPct,
                    goal: p.goal,
                    avatarStyle: p.avatarStyle,
                    healthConditions: updatedList,
                    photosPrivateByDefault: p.photosPrivateByDefault,
                    shareMeasurementsWithCoach: p.shareMeasurementsWithCoach,
                  ),
                );
                setState(() => _proposal = null);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // Plan Controls
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Haftalık Antrenman Günü & Ortam',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 3, label: Text('3 Gün')),
                  ButtonSegment(value: 4, label: Text('4 Gün')),
                  ButtonSegment(value: 5, label: Text('5 Gün')),
                ],
                selected: {_daysPerWeek},
                onSelectionChanged: (s) =>
                    setState(() => _daysPerWeek = s.first),
              ),
              const SizedBox(height: 10),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'gym', label: Text('Spor Salonu')),
                  ButtonSegment(value: 'home', label: Text('Evde Antrenman')),
                ],
                selected: {_environment},
                onSelectionChanged: (s) =>
                    setState(() => _environment = s.first),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _generateProposal,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.volt,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: const Text(
                    'Sağlığıma Uygun AI Plan Taslağı Üret',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_proposal != null) ...[
          const SizedBox(height: 16),
          BentoCard(
            borderColor: const Color(0x66C6FF00),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.volt,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _proposal!.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _proposal!.rationaleTr,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                ..._proposal!.proposedSchedule.map((day) {
                  final dayName = turkishWeekdays[day.weekday - 1];
                  final exNames = day.customSlots
                      .map((s) => exMap[s.exerciseId]?.nameTr ?? s.exerciseId)
                      .join(', ');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$dayName — ${day.title}',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: day.isRestDay
                                  ? AppColors.textMuted
                                  : AppColors.volt,
                            ),
                          ),
                          if (!day.isRestDay && exNames.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              exNames,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await state.applyAiSchedule(_proposal!.proposedSchedule);
                      if (!mounted) return;
                      Navigator.pop(context);
                      state.setTab(2);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'AI planı onaylandı ve haftalık takvimine uygulandı.',
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.check_circle_rounded, size: 18),
                    label: const Text(
                      'Onayla & Takvime Uygula',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildChatTab() {
    const quickPrompts = [
      'Bench press nasıl yapılır?',
      'Salı omuz ve kol programı yap',
      'Evde ekipmansız bacak listesi hazırla',
      'Kalori ve protein durumum',
      'Bel ağrım var ne yapmalıyım?',
    ];

    return Column(
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: quickPrompts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => ActionChip(
              label: Text(
                quickPrompts[i],
                style: const TextStyle(fontSize: 11.5),
              ),
              onPressed: () => _sendQuestion(quickPrompts[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            controller: widget.scrollCtrl,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            itemCount: _chat.length,
            itemBuilder: (_, i) {
              final m = _chat[i];
              return Align(
                alignment:
                    m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(13),
                  constraints: const BoxConstraints(maxWidth: 420),
                  decoration: BoxDecoration(
                    gradient: m.isUser ? AppColors.primaryGradient : null,
                    color: m.isUser ? null : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: m.isUser
                          ? AppColors.borderStrong
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.text,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: m.isUser
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (!m.isUser && m.exercise != null) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => showExerciseDetailSheet(
                            context,
                            widget.state,
                            m.exercise!,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: AppColors.heroCardGradient,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.borderStrong),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    color: AppColors.bg,
                                    child: m.exercise!.imageUrl != null
                                        ? Image.network(
                                            m.exercise!.imageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                              Icons.fitness_center_rounded,
                                              color: AppColors.volt,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.fitness_center_rounded,
                                            color: AppColors.volt,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.exercise!.nameTr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${m.exercise!.recommendedSetsReps} • Görsel & Form Detayı >',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.volt,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: AppColors.volt,
                                  size: 26,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (!m.isUser && m.workoutPlan != null) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () async {
                              final plan = m.workoutPlan!;
                              final st = widget.state;
                              final dayName =
                                  turkishWeekdays[plan.targetWeekday - 1];
                              await st.updateScheduleDay(
                                WeeklyScheduleEntry(
                                  weekday: plan.targetWeekday,
                                  title: plan.title,
                                  customSlots: plan.slots,
                                ),
                              );
                              st.addCustomProgram(
                                WorkoutProgram(
                                  id: 'ai-prog-${DateTime.now().millisecondsSinceEpoch}',
                                  name: plan.title,
                                  subtitle: '$dayName • AI Özel Plan',
                                  descriptionTr: plan.rationaleTr,
                                  level: 'intermediate',
                                  daysPerWeek: 1,
                                  goalTr: st.userProfile.goal,
                                  days: [
                                    ProgramDay(
                                      id: 'ai-day-${DateTime.now().millisecondsSinceEpoch}',
                                      name: '$dayName • ${plan.title}',
                                      focusTr:
                                          '${plan.slots.length} Hareket • AI Tarafından Üretildi',
                                      exercises: plan.slots,
                                    ),
                                  ],
                                ),
                              );
                              if (!mounted) return;
                              Navigator.pop(context);
                              st.setTab(2);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${plan.title} ($dayName) çalışma yerine eklendi!',
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.emerald,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: const Icon(
                              Icons.playlist_add_check_rounded,
                              size: 18,
                            ),
                            label: Text(
                              'Çalışma Yerine Ekle (${turkishWeekdays[m.workoutPlan!.targetWeekday - 1]})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (!m.isUser &&
                          m.actionType != null &&
                          m.actionLabel != null) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () {
                            if (m.actionType == 'schedule') {
                              _generateProposal();
                              setState(() => _mode = 0);
                            } else if (m.actionType == 'nutrition') {
                              Navigator.pop(context);
                              widget.state.openDietTab();
                            } else if (m.actionType == 'progress') {
                              Navigator.pop(context);
                              widget.state.setProgressSubTab(0);
                              widget.state.setTab(3);
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.heroCardGradient,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderStrong),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  m.actionType == 'nutrition'
                                      ? Icons.restaurant_rounded
                                      : m.actionType == 'progress'
                                          ? Icons.bar_chart_rounded
                                          : Icons.auto_fix_high_rounded,
                                  size: 16,
                                  color: AppColors.volt,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    m.actionLabel!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: AppColors.volt,
                                ),
                              ],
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
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatCtrl,
                  onSubmitted: _sendQuestion,
                  decoration: const InputDecoration(
                    hintText: 'AI Koça sor (ör. diz ağrısı, protein, program)...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _sendQuestion(_chatCtrl.text),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.volt,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
