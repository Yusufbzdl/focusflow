import 'dart:async';
import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

class LiveWorkoutScreen extends StatefulWidget {
  final AppState state;
  const LiveWorkoutScreen({super.key, required this.state});

  @override
  State<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends State<LiveWorkoutScreen> {
  int _restSeconds = 0;
  Timer? _timer;

  void _startRest([int secs = 90]) {
    _timer?.cancel();
    setState(() => _restSeconds = secs);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_restSeconds <= 1) {
        t.cancel();
        setState(() => _restSeconds = 0);
      } else {
        setState(() => _restSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showSwapSheet(BuildContext context, AppState state, int exIndex) {
    final current = state.activeWorkout!.exercises[exIndex];
    final meta = state.exerciseMap[current.exerciseId];
    final targetMuscles = meta?.primaryMuscles ?? const [];
    final alternatives = state.allExercises.where((e) {
      if (e.id == current.exerciseId) return false;
      if (targetMuscles.isEmpty) return true;
      return e.primaryMuscles.any((m) => targetMuscles.contains(m));
    }).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alternatif Hareket Seç (${current.exerciseName})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: alternatives.length.clamp(0, 12),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final alt = alternatives[i];
                  return BentoCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    onTap: () {
                      state.swapExerciseInActiveWorkout(exIndex, alt);
                      Navigator.pop(context);
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(alt.nameTr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(
                                equipmentLabels[alt.equipment] ?? alt.equipment,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.swap_horiz_rounded,
                            color: AppColors.volt),
                      ],
                    ),
                  );
                },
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
    final w = state.activeWorkout;

    if (w == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: BentoCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.voltSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      size: 40, color: AppColors.volt),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Aktif Seans Yok',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Programlardan veya Kas Haritasından tek dokunuşla antrenman başlat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => state.setTab(2),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.volt,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Program Seç',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 150),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CANLI ANTRENMAN',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.volt,
                        ),
                      ),
                      Text(
                        w.dayName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${w.programName} • Tonaj: ${w.totalVolume.round()} kg',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: w.exercises.any((exercise) => exercise.sets.any(
                        (set) => set.completed && set.type != SetType.warmup,
                      ))
                      ? () {
                          final completedSets = w.exercises.fold<int>(
                            0,
                            (s, ex) =>
                                s +
                                ex.sets
                                    .where((x) =>
                                        x.completed && x.type != SetType.warmup)
                                    .length,
                          );
                          final mins = DateTime.now()
                              .difference(w.startedAt)
                              .inMinutes
                              .clamp(1, 300);
                          showDialog(
                            context: context,
                            builder: (dCtx) => AlertDialog(
                              backgroundColor: AppColors.surface,
                              title: const Text('Antrenmanı Tamamla'),
                              content: Text(
                                '${w.dayName}\n'
                                '• Süre: $mins dk\n'
                                '• Tamamlanan Set: $completedSets\n'
                                '• Toplam Tonaj: ${w.totalVolume.round()} kg\n\n'
                                'Antrenmanı kaydedip bitirmek istiyor musun?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx),
                                  child: const Text('Devam Et'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.emerald,
                                    foregroundColor: Colors.black,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(dCtx);
                                    state.finishWorkout();
                                  },
                                  child: const Text('Kaydet & Bitir'),
                                ),
                              ],
                            ),
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Bitir',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...w.exercises.asMap().entries.map((exEntry) {
              final exIdx = exEntry.key;
              final ex = exEntry.value;
              final prev1RM = bestHistorical1RM(state.sessions, ex.exerciseId);

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ex.exerciseName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (ex.note != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    ex.note!,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.cyan,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Alternatif hareketle değiştir',
                            onPressed: () =>
                                _showSwapSheet(context, state, exIdx),
                            icon: const Icon(Icons.swap_horiz_rounded,
                                size: 20, color: AppColors.textSecondary),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              final last =
                                  ex.sets.isNotEmpty ? ex.sets.last : null;
                              ex.sets.add(LoggedSet(
                                weightKg: last?.weightKg ?? 0,
                                reps: last?.reps ?? 8,
                              ));
                              state.notifyWorkoutChanged();
                            },
                            icon: const Icon(Icons.add_rounded,
                                size: 16, color: AppColors.volt),
                            label: const Text(
                              'Set',
                              style: TextStyle(color: AppColors.volt),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...ex.sets.asMap().entries.map((entry) {
                        final i = entry.key;
                        final s = entry.value;
                        final e1rm = estimate1RMEpley(s.weightKg, s.reps);
                        final isPR = s.completed &&
                            prev1RM > 0 &&
                            e1rm > prev1RM;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isPR
                                ? AppColors.voltSoft
                                : s.completed
                                    ? const Color(0x1800E676)
                                    : AppColors.bg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isPR
                                  ? AppColors.volt
                                  : s.completed
                                      ? const Color(0x4400E676)
                                      : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  s.type = s.type == SetType.working
                                      ? SetType.warmup
                                      : s.type == SetType.warmup
                                          ? SetType.dropset
                                          : SetType.working;
                                  state.notifyWorkoutChanged();
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 34,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 4, horizontal: 4),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: s.type == SetType.warmup
                                        ? AppColors.cyanSoft
                                        : s.type == SetType.dropset
                                            ? AppColors.coralSoft
                                            : AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    s.type == SetType.warmup
                                        ? 'ISN'
                                        : s.type == SetType.dropset
                                            ? 'DRP'
                                            : '${i + 1}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: s.type == SetType.warmup
                                          ? AppColors.cyan
                                          : s.type == SetType.dropset
                                              ? AppColors.coral
                                              : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: TextFormField(
                                  key: ValueKey(
                                      '${ex.exerciseId}-$i-w-${s.weightKg}'),
                                  initialValue: s.weightKg == 0
                                      ? ''
                                      : s.weightKg.toString(),
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    hintText: 'kg',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    fillColor: Colors.transparent,
                                  ),
                                  onChanged: (v) {
                                    s.weightKg = double.tryParse(v) ?? 0;
                                    state.notifyWorkoutChanged();
                                  },
                                ),
                              ),
                              const Text('×',
                                  style: TextStyle(color: AppColors.textMuted)),
                              Expanded(
                                child: TextFormField(
                                  key: ValueKey(
                                      '${ex.exerciseId}-$i-r-${s.reps}'),
                                  initialValue: s.reps.toString(),
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    hintText: 'tekrar',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    fillColor: Colors.transparent,
                                  ),
                                  onChanged: (v) {
                                    s.reps = int.tryParse(v) ?? 0;
                                    state.notifyWorkoutChanged();
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 58,
                                child: Text(
                                  isPR
                                      ? 'PR!'
                                      : e1rm > 0
                                          ? '${e1rm.round()}kg'
                                          : '—',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isPR
                                        ? AppColors.volt
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  s.completed = !s.completed;
                                  if (s.completed) _startRest(90);
                                  state.notifyWorkoutChanged();
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: s.completed
                                        ? AppColors.emerald
                                        : AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: s.completed
                                        ? Colors.black
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            }),
            TextButton.icon(
              onPressed: state.cancelWorkout,
              style: TextButton.styleFrom(foregroundColor: AppColors.coral),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Seansı İptal Et'),
            ),
          ],
        ),
        if (_restSeconds > 0)
          Positioned(
            left: 24,
            right: 24,
            bottom: 92,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x5500E5FF)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.timer_rounded,
                          color: AppColors.cyan, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'DİNLENME',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.cyan,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '0:${_restSeconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      _timer?.cancel();
                      setState(() => _restSeconds = 0);
                    },
                    child: const Text('Atla',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
