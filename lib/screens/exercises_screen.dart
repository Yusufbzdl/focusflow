import 'package:flutter/material.dart';
import '../data/muscles_data.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/exercise_detail_sheet.dart';

class ExercisesScreen extends StatefulWidget {
  final AppState state;
  const ExercisesScreen({super.key, required this.state});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  String _query = '';
  MuscleRegionId? _muscle;
  String? _equipment;
  int _visibleCount = 60;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final list = state.allExercises.where((e) {
      if (_muscle != null &&
          !e.primaryMuscles.contains(_muscle) &&
          !e.secondaryMuscles.contains(_muscle)) {
        return false;
      }
      if (_equipment != null && e.equipment != _equipment) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return e.nameTr.toLowerCase().contains(q) ||
            e.name.toLowerCase().contains(q);
      }
      return true;
    }).toList()
      ..sort((a, b) =>
          exerciseEfficiencyScore(b).compareTo(exerciseEfficiencyScore(a)));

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
                  'KÜTÜPHANE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: AppColors.cyan,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hareketler (${list.length}/${state.allExercises.length})',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton.filled(
                  tooltip: 'Özel Hareket Ekle',
                  onPressed: () => _showCreateExerciseModal(context, state),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.volt,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 20),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: state.isLoadingExternal
                      ? null
                      : () => state.downloadWorldwideExercises(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.cyan,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: state.isLoadingExternal
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.cloud_download_rounded, size: 17),
                  label: Text(
                    state.hasExternalCatalog ? 'Güncellendi' : 'Açık DB ekle',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (state.externalError != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.coralSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x44FF4D4F)),
            ),
            child: Text(
              'Açık hareket kütüphanesi yüklenemedi: ${state.externalError}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
        if (state.hasExternalCatalog) ...[
          const SizedBox(height: 8),
          Text(
            '${state.externalCatalogCount} açık kaynak hareket kaydı yüklendi.',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Bench Press, Squat, RDL, Şınav ara...',
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 12),
        // Kas Bölgesi Filtresi
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'Tüm Kaslar',
                selected: _muscle == null,
                onTap: () => setState(() => _muscle = null),
              ),
              ...muscleGroupsData.map(
                (m) => _FilterChip(
                  label: m.nameTr,
                  selected: _muscle == m.id,
                  onTap: () => setState(() => _muscle = m.id),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Ekipman / Alet Filtresi
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'Tüm Aletler',
                selected: _equipment == null,
                accent: AppColors.cyan,
                onTap: () => setState(() => _equipment = null),
              ),
              ...equipmentLabels.entries.map(
                (e) => _FilterChip(
                  label: e.value,
                  selected: _equipment == e.key,
                  accent: AppColors.cyan,
                  onTap: () => setState(() => _equipment = e.key),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...list
            .take(_visibleCount)
            .map(
              (ex) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: BentoCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => showExerciseDetailSheet(context, state, ex),
                  child: Row(
                    children: [
                      // Görsel Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 62,
                          height: 62,
                          color: AppColors.bg,
                          child: ex.imageUrl != null
                              ? Image.network(
                                  ex.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.fitness_center_rounded,
                                    color: AppColors.volt,
                                    size: 22,
                                  ),
                                )
                              : const Icon(
                                  Icons.fitness_center_rounded,
                                  color: AppColors.volt,
                                  size: 22,
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex.nameTr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${ex.primaryMuscles.map((m) => muscleMap[m]?.nameTr ?? '').join(', ')} • ${equipmentLabels[ex.equipment] ?? ex.equipment}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  ex.recommendedSetsReps,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.volt,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tempo ${ex.tempoTr}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        color: AppColors.volt,
                        size: 28,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        if (list.length > _visibleCount) ...[
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: () => setState(() => _visibleCount += 60),
            icon: const Icon(Icons.expand_more_rounded),
            label: Text(
              '60 hareket daha göster (${list.length - _visibleCount} kaldı)',
            ),
          ),
        ],
      ],
    );
  }

  void _showCreateExerciseModal(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController();
    final stepsCtrl = TextEditingController();
    var primary = MuscleRegionId.chest;
    var equipment = 'dumbbell';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Özel Hareket Ekle',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Hareket Adı (örn. Landmine Press)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<MuscleRegionId>(
                      initialValue: primary,
                      decoration: const InputDecoration(labelText: 'Ana Kas'),
                      items: muscleGroupsData
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.id,
                              child: Text(m.nameTr),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => primary = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: equipment,
                      decoration: const InputDecoration(labelText: 'Alet'),
                      items: equipmentLabels.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => equipment = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: stepsCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Yapılış Adımları (her satıra 1 adım)',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    if (name.isEmpty) return;
                    final steps = stepsCtrl.text
                        .split('\n')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    state.addCustomExercise(
                      Exercise(
                        id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        nameTr: name,
                        primaryMuscles: [primary],
                        equipment: equipment,
                        level: 'intermediate',
                        mechanic: 'compound',
                        instructionsTr: steps.isEmpty
                            ? ['Kontrollü form ve tam eklem açıklığıyla uygula.']
                            : steps,
                        isCustom: true,
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.volt,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text(
                    'Kaydet',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    this.accent = AppColors.volt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? accent : AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? accent : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.black : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
