import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../services/health_ai_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'athletic_widgets.dart';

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
  const _ChatMessage({required this.isUser, required this.text});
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
    final reply = HealthAiService.answerQuestion(
      question: q,
      profile: widget.state.userProfile,
      sessions: widget.state.sessions,
      macros: widget.state.calibratedMacros,
      allExercises: widget.state.allExercises,
    );
    setState(() {
      _chat.add(_ChatMessage(isUser: true, text: q));
      _chat.add(_ChatMessage(isUser: false, text: reply));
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
      'Bel ağrım var ne yapmalıyım?',
      'Kalori ve makro durumum nedir?',
      'Gelişim özetimi göster',
      'Göbek yağını nasıl eritirim?',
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
                    color: m.isUser
                        ? AppColors.voltSoft
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: m.isUser
                          ? const Color(0x55C6FF00)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    m.text,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.textPrimary,
                    ),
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
