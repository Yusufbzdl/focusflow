import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/fitness_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/exercise_demo_player.dart';
import '../widgets/local_video_player.dart';
import '../widgets/packages_section.dart';

class CoachingScreen extends StatefulWidget {
  final AppState state;
  const CoachingScreen({super.key, required this.state});

  @override
  State<CoachingScreen> createState() => _CoachingScreenState();
}

class _CoachingScreenState extends State<CoachingScreen> {
  final _msgCtrl = TextEditingController();
  final _fbCtrls = <String, TextEditingController>{};
  final _weightCtrl = TextEditingController(text: '78');
  final _waistCtrl = TextEditingController(text: '83');
  final _sleepCtrl = TextEditingController(text: '7.5');
  final _reviewWeightCtrl = TextEditingController(text: '60');
  final _reviewRepsCtrl = TextEditingController(text: '8');
  String _reviewExerciseId = 'barbell-back-squat';
  double _energy = 7;
  double _stress = 3;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _weightCtrl.dispose();
    _waistCtrl.dispose();
    _sleepCtrl.dispose();
    _reviewWeightCtrl.dispose();
    _reviewRepsCtrl.dispose();
    for (final c in _fbCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _buildCheckInCard(AppState state) {
    final last = state.checkIns.isEmpty ? null : state.checkIns.last;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: BentoCard(
        borderColor: const Color(0x4439D6FF),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SectionLabel('Haftalık kontrol'),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        state.addMessage(
                          '📅 Randevu Talebi: Bu hafta 15 dk form & program görüşmesi planlamak istiyorum.',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Randevu talebin koça iletildi.'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: AppColors.volt,
                      ),
                      label: const Text(
                        'Randevu',
                        style: TextStyle(fontSize: 11.5, color: AppColors.volt),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Koçu Şikâyet Et / Engelle',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (dCtx) => AlertDialog(
                            backgroundColor: AppColors.surface,
                            title: const Text('Koç Güvenliği & Şikâyet'),
                            content: const Text(
                              'Uygunsuz davranış veya tıbbi sınır ihlali durumunda koç bağlantısını hemen sonlandırabilir ve ölçüm paylaşımını kapatabilirsin.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dCtx),
                                child: const Text('Vazgeç'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.coral,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  final p = state.userProfile;
                                  p.shareMeasurementsWithCoach = false;
                                  state.updateUserProfile(p);
                                  Navigator.pop(dCtx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Koçla veri paylaşımı kapatıldı ve bildirim kaydedildi.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Paylaşımı Kes & Bildir'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.flag_outlined,
                        size: 18,
                        color: AppColors.coral,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              last == null
                  ? 'Bu hafta için ölçüm kaydı ekle.'
                  : 'Son kayıt: ${last.date.day}.${last.date.month}.${last.date.year} • ${last.weightKg.toStringAsFixed(1)} kg • uyku ${last.sleepHours.toStringAsFixed(1)} saat',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Kilo (kg)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _waistCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Bel (cm)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _sleepCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Uyku (saat)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ratingSlider(
              'Enerji',
              _energy,
              AppColors.volt,
              (value) => setState(() => _energy = value),
            ),
            _ratingSlider(
              'Stres',
              _stress,
              AppColors.coral,
              (value) => setState(() => _stress = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  double? parse(String text) =>
                      double.tryParse(text.trim().replaceAll(',', '.'));
                  final weight = parse(_weightCtrl.text);
                  final waist = parse(_waistCtrl.text);
                  final sleep = parse(_sleepCtrl.text);
                  if (weight == null ||
                      waist == null ||
                      sleep == null ||
                      weight <= 0 ||
                      waist <= 0 ||
                      sleep < 0 ||
                      sleep > 24) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Kilo, bel ve uyku bilgilerini kontrol et.',
                        ),
                      ),
                    );
                    return;
                  }
                  state.addCheckIn(
                    CheckInEntry(
                      id: 'ci-${DateTime.now().millisecondsSinceEpoch}',
                      date: DateTime.now(),
                      weightKg: weight,
                      waistCm: waist,
                      sleepHours: sleep,
                      energy: _energy.round(),
                      stress: _stress.round(),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Haftalık kontrol kaydedildi.'),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.cyan,
                  foregroundColor: Colors.black,
                ),
                icon: const Icon(Icons.check_rounded),
                label: const Text('Kontrolü kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ratingSlider(
    String label,
    double value,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 54,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: color,
            onChanged: onChanged,
          ),
        ),
        Text(
          value.round().toString(),
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _buildVideoSubmissionCard(AppState state, CoachAthlete athlete) {
    final exercises = state.allExercises;
    if (exercises.isEmpty) return const SizedBox.shrink();
    if (!exercises.any((e) => e.id == _reviewExerciseId)) {
      _reviewExerciseId = exercises.first.id;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BentoCard(
        borderColor: const Color(0x44C6FF00),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionLabel('Form videosu gönder'),
            const SizedBox(height: 8),
            const Text(
              'Video bu cihazda seçilir. Koç ve sporcu aynı cihazı kullanıyorsa inceleme burada açılır; bu demo sunucuya video yüklemez.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _reviewExerciseId,
              decoration: const InputDecoration(labelText: 'Hareket'),
              items: exercises
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.id,
                      child: Text(e.nameTr, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _reviewExerciseId = value);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reviewWeightCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Ağırlık kg'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _reviewRepsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tekrar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final result = await FilePicker.pickFiles(
                    type: FileType.video,
                    allowMultiple: false,
                  );
                  if (!mounted || result == null) return;
                  final file = result.files.single;
                  if (file.path == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Bu platform seçilen videonun dosya yolunu paylaşmadı.',
                        ),
                      ),
                    );
                    return;
                  }
                  final weight =
                      double.tryParse(
                        _reviewWeightCtrl.text.replaceAll(',', '.'),
                      ) ??
                      0;
                  final reps = int.tryParse(_reviewRepsCtrl.text) ?? 0;
                  if (reps <= 0 || weight < 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Ağırlık ve tekrar değerlerini kontrol et.',
                        ),
                      ),
                    );
                    return;
                  }
                  final exercise = exercises.firstWhere(
                    (e) => e.id == _reviewExerciseId,
                  );
                  state.addVideoReview(
                    athleteName: athlete.name,
                    exerciseName: exercise.nameTr,
                    weightKg: weight,
                    reps: reps,
                    mediaPath: file.path,
                  );
                  final tip = exercise.commonMistakesTr.isNotEmpty
                      ? exercise.commonMistakesTr.first
                      : 'Nötr omurga ve kontrollü tempo koru.';
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Video eklendi! AI Teknik İpucu (teşhis değildir): $tip',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.video_library_outlined),
                label: const Text('Cihazdan video seç'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final athlete = state.athletes.first;
    final visibleAthletes = state.isCoachMode
        ? state.athletes
        : state.athletes.where((a) => a.id == athlete.id);
    final visibleReviews = state.isCoachMode
        ? state.videoReviews
        : state.videoReviews.where((v) => v.athleteName == athlete.name);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BİREBİR KOÇLUK',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppColors.coral,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state.isCoachMode ? 'Koç Merkezi' : 'Sporcu Alanı',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
              ],
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Sporcu')),
                ButtonSegment(value: true, label: Text('Koç')),
              ],
              selected: {state.isCoachMode},
              onSelectionChanged: (s) => state.toggleCoachMode(s.first),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (!state.isCoachMode) _buildCheckInCard(state),
        SectionLabel(state.isCoachMode ? 'Sporcu Takibi' : 'Antrenman Planım'),
        const SizedBox(height: 10),
        ...visibleAthletes.map(
          (a) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.voltSoft,
                        child: Text(
                          a.name[0],
                          style: const TextStyle(
                            color: AppColors.volt,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              a.goalTr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x1F00E676),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '%${a.compliancePct}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: a.assignedProgramId,
                    decoration: const InputDecoration(
                      labelText: 'Atanan Program',
                    ),
                    items: state.programs
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name),
                          ),
                        )
                        .toList(),
                    onChanged: state.isCoachMode
                        ? (v) {
                            if (v != null) state.assignProgram(a.id, v);
                          }
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _Tag('${a.dailyCalories} kcal', AppColors.volt),
                      _Tag('P ${a.proteinGrams}g', AppColors.emerald),
                      _Tag('${a.waterLiters} L Su', AppColors.cyan),
                      _Tag('${a.stepsTarget} adım', AppColors.textSecondary),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionLabel('Form Video İnceleme'),
        const SizedBox(height: 10),
        if (!state.isCoachMode) _buildVideoSubmissionCard(state, athlete),
        ...visibleReviews.map((v) {
          final ctrl = _fbCtrls.putIfAbsent(
            v.id,
            () => TextEditingController(),
          );
          final reviewed = v.status == 'reviewed';
          final matchingExercises = state.allExercises
              .where(
                (exercise) =>
                    exercise.nameTr == v.exerciseName ||
                    exercise.name == v.exerciseName,
              )
              .toList();
          final referenceExercise = matchingExercises.isNotEmpty
              ? matchingExercises.first
              : state.allExercises.first;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${v.exerciseName} • ${v.weightKg}kg × ${v.reps}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _Tag(
                        reviewed ? 'İncelendi' : 'Bekliyor',
                        reviewed ? AppColors.emerald : AppColors.volt,
                      ),
                    ],
                  ),
                  Text(
                    '${v.athleteName} • ${v.uploadedAt.day}.${v.uploadedAt.month}.${v.uploadedAt.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (v.mediaPath != null)
                    LocalVideoPlayer(path: v.mediaPath!)
                  else ...[
                    const Text(
                      'Hareket referans görselleri',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ExerciseDemoPlayer(
                      exercise: referenceExercise,
                      height: 160,
                    ),
                  ],
                  if (v.feedback != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        v.feedback!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                  if (state.isCoachMode && !reviewed) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            decoration: const InputDecoration(
                              hintText: 'Teknik geri bildirim...',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            if (ctrl.text.trim().isEmpty) return;
                            state.submitVideoFeedback(v.id, ctrl.text.trim());
                            ctrl.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Koç geri bildirimi kaydedildi.'),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.volt,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text(
                            'Gönder',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        const SectionLabel('Mesajlar'),
        const SizedBox(height: 10),
        BentoCard(
          child: Column(
            children: [
              ...state.messages.map((m) {
                final mine =
                    (state.isCoachMode && m.senderRole == 'coach') ||
                    (!state.isCoachMode && m.senderRole == 'athlete');
                return Align(
                  alignment: mine
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: mine ? AppColors.volt : AppColors.bg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: mine ? FontWeight.w600 : FontWeight.w400,
                        color: mine ? Colors.black : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Mesaj yaz...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () {
                      state.addMessage(_msgCtrl.text);
                      _msgCtrl.clear();
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.volt,
                      foregroundColor: Colors.black,
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        PackagesSection(state: state),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
