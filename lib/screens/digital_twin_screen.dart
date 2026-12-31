import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:muscle_mapper/muscle_mapper.dart' as mm;
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';
import '../widgets/character_3d_viewer.dart';

/// Public helper so ProfileScreen & ProgressScreen can open the same
/// Profile, Health Conditions & KVKK Privacy modal.
void showProfileSettingsModal(BuildContext context, AppState state) =>
    _DigitalTwinScreenState._showProfileModalStatic(context, state);

void showMonthlyCalibrationModal(BuildContext context, AppState state) =>
    _DigitalTwinScreenState._showMonthlyCalibrationSheetStatic(context, state);

/// Ekran 5 — Gelişimim (Vücut / Güç / Ölçüler alt sekmeleri,
/// İlk Gün vs Bugün 3D Karşılaştırma, 1RM Rekorları ve Ölçü Tablosu)
class DigitalTwinScreen extends StatefulWidget {
  final AppState state;
  const DigitalTwinScreen({super.key, required this.state});

  @override
  State<DigitalTwinScreen> createState() => _DigitalTwinScreenState();
}

class _DigitalTwinScreenState extends State<DigitalTwinScreen> {
  int _subTab = 0; // 0: Vücut, 1: Güç, 2: Ölçüler

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final profile = state.userProfile;
    final curr = state.latestScan;
    final prev = state.previousScan;
    final macros = state.calibratedMacros;
    final isRealistic = profile.avatarStyle == 'realistic';
    final weightDiff = prev != null ? curr.weightKg - prev.weightKg : 0.0;
    final waistDiff = prev != null ? curr.waistCm - prev.waistCm : 0.0;
    final shoulderDiff = prev != null ? curr.shoulderCm - prev.shoulderCm : 0.0;
    final chestDiff = prev != null ? curr.chestCm - prev.chestCm : 0.0;
    final armDiff = prev != null ? curr.armCm - prev.armCm : 0.0;
    final hipDiff = prev != null ? curr.hipCm - prev.hipCm : 0.0;

    final prevFat = calculateNavyBodyFat(
      isMale: profile.isMale,
      heightCm: (prev ?? curr).heightCm,
      neckCm: profile.neckCm,
      waistCm: (prev ?? curr).waistCm,
    );
    final currFat = profile.bodyFatPct;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 110),
      children: [
        // Header + Profile & Monthly Scan Actions
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GELİŞİMİM & DİJİTAL İKİZ',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: AppColors.volt,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Gelişimim',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Profil & Sağlık Kısıtları',
                  onPressed: () => _showProfileModalStatic(context, state),
                  style: IconButton.styleFrom(
                    side: const BorderSide(color: AppColors.borderStrong),
                  ),
                  icon: const Icon(Icons.tune_rounded, size: 20),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FilledButton.icon(
                    onPressed: () =>
                        _showMonthlyCalibrationSheetStatic(context, state),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt_rounded, size: 17),
                    label: const Text(
                      'Aylık Tarama',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Görsel Ekran 5: Vücut | Güç | Ölçüler alt sekmeleri
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Vücut')),
            ButtonSegment(value: 1, label: Text('Güç (1RM)')),
            ButtonSegment(value: 2, label: Text('Ölçüler')),
          ],
          selected: {_subTab},
          onSelectionChanged: (s) => setState(() => _subTab = s.first),
        ),
        const SizedBox(height: 14),

        if (_subTab == 0) ...[
          if (state.needsMonthlyUpdate) ...[
            BentoCard(
              borderColor: const Color(0x66F59E0B),
              onTap: () => _showMonthlyCalibrationSheetStatic(context, state),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_repeat_rounded,
                    color: AppColors.orange,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Aylık Güncelleme Zamanı! Son taramadan ${state.daysSinceLastScan} gün geçti. Güncel ölçülerini gir.',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Avatar Style Switcher (Anatomik Atlas vs Gerçekçi Vücut vs Blender 3D GLB)
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'atlas',
                icon: Icon(Icons.accessibility_new_rounded, size: 15),
                label: Text('Atlas'),
              ),
              ButtonSegment(
                value: 'realistic',
                icon: Icon(Icons.person_rounded, size: 15),
                label: Text('Gerçekçi'),
              ),
              ButtonSegment(
                value: '3d',
                icon: Icon(Icons.view_in_ar_rounded, size: 15),
                label: Text('3D GLB'),
              ),
            ],
            selected: {profile.avatarStyle},
            onSelectionChanged: (s) {
              profile.avatarStyle = s.first;
              state.updateUserProfile(profile);
            },
          ),
          const SizedBox(height: 14),

          if (profile.avatarStyle == '3d') ...[
            const Character3DViewer(
              glbSrc: 'assets/models/athlete_3d.glb',
              title: 'Blender 3D Dijital İkiz',
              subtitle: '360° döndür • Yakınlaştır • Gerçek WebGL .glb model',
              height: 320,
            ),
            const SizedBox(height: 14),
          ],

        // İlk Gün vs Bugün Karşılaştırma Kartı (Görsel Ekran 5)
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isRealistic
                        ? 'İLK GÜN VS BUGÜN • YAĞ %${currFat.toStringAsFixed(1)}'
                        : 'ANATOMİK KARŞILAŞTIRMA • 30 GÜN',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.voltSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _fmtDelta(weightDiff, 'kg'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.volt,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'İLK GÜN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: isRealistic
                              ? RealisticBodyAvatar(
                                  bodyFatPct: prevFat > 0
                                      ? prevFat
                                      : currFat,
                                  waistCm: (prev ?? curr).waistCm,
                                  isMale: profile.isMale,
                                  height: 240,
                                )
                              : Opacity(
                                  opacity: 0.85,
                                  child: InteractiveBodySilhouette(
                                    isFront: true,
                                    selected: MuscleRegionId.chest,
                                    gender: profile.isMale
                                        ? mm.AnatomyGender.male
                                        : mm.AnatomyGender.female,
                                    fatigue: const {},
                                    heatmap: false,
                                    whiteStudio: true,
                                    onSelect: (_) => state.setTab(1),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(prev ?? curr).weightKg} kg • Bel ${(prev ?? curr).waistCm} cm',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: prev == null
                        ? InkWell(
                            onTap: () =>
                                _showMonthlyCalibrationSheetStatic(context, state),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              height: 248,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.bg,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.borderStrong,
                                ),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo_rounded,
                                    size: 34,
                                    color: AppColors.volt,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'GÜNCEL İKİZ BOŞ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.volt,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'İlk aylık güncellemeni girdiğinde değişimin burada görünecek.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              const Text(
                                'GÜNCEL İKİZ',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.volt,
                                ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: isRealistic
                                    ? RealisticBodyAvatar(
                                        bodyFatPct: currFat,
                                        waistCm: curr.waistCm,
                                        isMale: profile.isMale,
                                        height: 240,
                                      )
                                    : InteractiveBodySilhouette(
                                        isFront: true,
                                        selected: state.selectedMuscle,
                                        gender: profile.isMale
                                            ? mm.AnatomyGender.male
                                            : mm.AnatomyGender.female,
                                        fatigue: const {},
                                        heatmap: false,
                                        whiteStudio: true,
                                        onSelect: (m) {
                                          state.selectMuscle(m);
                                          state.setTab(1);
                                        },
                                      ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${curr.weightKg} kg • Bel ${curr.waistCm} cm',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
              if (isRealistic) ...[
                const SizedBox(height: 10),
                Text(
                  currFat >= 18
                      ? 'Sarı doku vurgusu tahmini yağ oranına (%${currFat.toStringAsFixed(1)}) göre ölçeklenir; yağ yakımı ilerledikçe bel incelir ve kas hatları belirginleşir.'
                      : 'Düşük yağ oranı (%${currFat.toStringAsFixed(1)}): Kas hatları belirgin ve atletik formda.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ],

        if (_subTab == 1) ...[
          const SectionLabel('Kayıtlı En İyi 1RM Rekorların'),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              const keyLifts = [
                ('barbell-bench-press', 'Halter Bench Press'),
                ('barbell-back-squat', 'Halter Back Squat'),
                ('romanian-deadlift', 'Romen Deadlift (RDL)'),
                ('barbell-row', 'Halter Eğilerek Çekiş'),
                ('overhead-press', 'Overhead Press (OHP)'),
              ];
              final cards = keyLifts
                  .map((lift) {
                    final pr = bestHistorical1RM(state.sessions, lift.$1);
                    final last = lastBestSetForExercise(state.sessions, lift.$1);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BentoCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.voltSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.emoji_events_rounded,
                                color: AppColors.volt,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lift.$2,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    last != null
                                        ? 'Son en iyi: ${last.weightKg} kg × ${last.reps}'
                                        : 'Henüz kayıtlı set yok',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              pr > 0 ? '${pr.toStringAsFixed(1)} kg' : '—',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.volt,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  })
                  .toList();
              return Column(children: cards);
            },
          ),
        ],

        if (_subTab == 2) ...[
        // Vücut Ölçüleri Tablosu (Görsel Ekran 5 alt bölümü)
        const SectionLabel('Vücut Ölçüleri (Manuel / Tahmini)'),
        const SizedBox(height: 10),
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              _MeasureRow('Kilo', '${curr.weightKg} kg', _fmtDelta(weightDiff, 'kg'), weightDiff <= 0 && curr.goal == 'fat_loss' || weightDiff >= 0 && curr.goal != 'fat_loss'),
              const Divider(height: 14),
              _MeasureRow('Göğüs', '${curr.chestCm} cm', _fmtDelta(chestDiff, 'cm'), chestDiff >= 0),
              const Divider(height: 14),
              _MeasureRow('Bel', '${curr.waistCm} cm', _fmtDelta(waistDiff, 'cm'), waistDiff <= 0),
              const Divider(height: 14),
              _MeasureRow('Omuz', '${curr.shoulderCm} cm', _fmtDelta(shoulderDiff, 'cm'), shoulderDiff >= 0),
              const Divider(height: 14),
              _MeasureRow('Kol', '${curr.armCm} cm', _fmtDelta(armDiff, 'cm'), armDiff >= 0),
              const Divider(height: 14),
              _MeasureRow('Kalça', '${curr.hipCm} cm', _fmtDelta(hipDiff, 'cm'), true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _DeltaCard(
                label: 'OMUZ / BEL',
                value: curr.shoulderWaistRatio.toStringAsFixed(2),
                delta: 'Estetik oran',
                positive: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DeltaCard(
                label: 'KALİBRE MAKRO',
                value: '${macros['calories']} kcal',
                delta: 'P ${macros['protein']}g • K ${macros['carbs']}g',
                positive: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Pratik Haftalık Ölçü Arşivi & Hızlı Kayıt
        SectionLabel(
          'Haftalık Ölçü Arşivi',
          trailing: TextButton.icon(
            onPressed: () => _showQuickWeeklyLogDialog(context, state),
            icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.volt),
            label: const Text(
              'Bu Haftayı Kaydet',
              style: TextStyle(fontSize: 12, color: AppColors.volt),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (state.checkIns.isEmpty)
          const BentoCard(
            child: Text(
              'Henüz haftalık ölçü kaydı yok. "Bu Haftayı Kaydet" ile hızlıca arşiv oluşturabilirsin.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          )
        else
          ...state.checkIns.reversed.take(12).toList().asMap().entries.map((entry) {
            final idx = entry.key;
            final ci = entry.value;
            final list = state.checkIns.reversed.toList();
            final older = idx + 1 < list.length ? list[idx + 1] : null;
            final wDelta = older != null ? ci.weightKg - older.weightKg : 0.0;
            final waDelta = older != null ? ci.waistCm - older.waistCm : 0.0;
            final dateStr =
                '${ci.date.day.toString().padLeft(2, '0')}.${ci.date.month.toString().padLeft(2, '0')}.${ci.date.year}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BentoCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                radius: 14,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.voltSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        dateStr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.volt,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ci.weightKg} kg • Bel ${ci.waistCm} cm',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Uyku ${ci.sleepHours} sa • Enerji ${ci.energy}/10',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (older != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _fmtDelta(wDelta, 'kg'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: wDelta <= 0
                                  ? AppColors.emerald
                                  : AppColors.cyan,
                            ),
                          ),
                          Text(
                            'Bel ${_fmtDelta(waDelta, 'cm')}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: waDelta <= 0
                                  ? AppColors.emerald
                                  : AppColors.coral,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  void _showQuickWeeklyLogDialog(BuildContext context, AppState state) {
    final p = state.userProfile;
    final wCtrl = TextEditingController(text: '${p.weightKg}');
    final waCtrl = TextEditingController(text: '${p.waistCm}');
    final slCtrl = TextEditingController(text: '7.5');
    var energy = 8;

    showDialog(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (dCtx, setDState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Haftalık Ölçü Kaydı'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TwoFields('Kilo (kg)', wCtrl, 'Bel (cm)', waCtrl),
              const SizedBox(height: 8),
              TextField(
                controller: slCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Ortalama Uyku (saat)'),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Enerji'),
                  Text(
                    '$energy / 10',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.volt,
                    ),
                  ),
                ],
              ),
              Slider(
                value: energy.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: AppColors.volt,
                onChanged: (v) => setDState(() => energy = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('İptal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.volt,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                double? pNum(String s) =>
                    double.tryParse(s.trim().replaceAll(',', '.'));
                final w = pNum(wCtrl.text) ?? p.weightKg;
                final wa = pNum(waCtrl.text) ?? p.waistCm;
                final sl = pNum(slCtrl.text) ?? 7.5;
                state.addCheckIn(
                  CheckInEntry(
                    id: 'ci-${DateTime.now().millisecondsSinceEpoch}',
                    date: DateTime.now(),
                    weightKg: w,
                    waistCm: wa,
                    sleepHours: sl,
                    energy: energy,
                    stress: 3,
                    notes: 'Haftalık Hızlı Ölçü',
                  ),
                );
                p.weightKg = w;
                p.waistCm = wa;
                final estFat = calculateNavyBodyFat(
                  isMale: p.isMale,
                  heightCm: p.heightCm,
                  neckCm: p.neckCm,
                  waistCm: wa,
                  hipCm: p.hipCm,
                );
                if (estFat > 0) p.bodyFatPct = estFat;
                state.updateUserProfile(p);
                Navigator.pop(dCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Haftalık ölçü arşive eklendi!'),
                  ),
                );
              },
              child: const Text('Arşive Ekle'),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDelta(double val, String unit) {
    final rounded = (val * 10).round() / 10;
    if (rounded == 0) return '0 $unit';
    final sign = rounded > 0 ? '+' : '';
    return '$sign$rounded $unit';
  }

  static void _showProfileModalStatic(BuildContext context, AppState state) {
    final p = state.userProfile;
    final nameCtrl = TextEditingController(text: p.fullName);
    final ageCtrl = TextEditingController(text: '${p.age}');
    final heightCtrl = TextEditingController(text: '${p.heightCm}');
    final weightCtrl = TextEditingController(text: '${p.weightKg}');
    final waistCtrl = TextEditingController(text: '${p.waistCm}');
    final neckCtrl = TextEditingController(text: '${p.neckCm}');
    final shoulderCtrl = TextEditingController(text: '${p.shoulderCm}');
    final chestCtrl = TextEditingController(text: '${p.chestCm}');
    final hipCtrl = TextEditingController(text: '${p.hipCm}');
    final armCtrl = TextEditingController(text: '${p.armCm}');
    final thighCtrl = TextEditingController(text: '${p.thighCm}');
    var isMale = p.isMale;
    var bodyFat = p.bodyFatPct;
    var goal = p.goal;
    var avatarStyle = p.avatarStyle;
    final selectedConditions = List<HealthCondition>.from(p.healthConditions);
    var photosPrivate = p.photosPrivateByDefault;
    var shareWithCoach = p.shareMeasurementsWithCoach;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profil & Vücut Bilgilerim',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Ad Soyad'),
                ),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Erkek')),
                    ButtonSegment(value: false, label: Text('Kadın')),
                  ],
                  selected: {isMale},
                  onSelectionChanged: (s) =>
                      setModalState(() => isMale = s.first),
                ),
                const SizedBox(height: 10),
                _TwoFields('Yaş', ageCtrl, 'Boy (cm)', heightCtrl),
                const SizedBox(height: 8),
                _TwoFields('Kilo (kg)', weightCtrl, 'Boyun (cm)', neckCtrl),
                const SizedBox(height: 8),
                _TwoFields('Omuz (cm)', shoulderCtrl, 'Göğüs (cm)', chestCtrl),
                const SizedBox(height: 8),
                _TwoFields('Bel (cm)', waistCtrl, 'Kalça (cm)', hipCtrl),
                const SizedBox(height: 8),
                _TwoFields('Kol (cm)', armCtrl, 'Bacak (cm)', thighCtrl),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      double? parseNum(String s) =>
                          double.tryParse(s.trim().replaceAll(',', '.'));
                      final est = calculateNavyBodyFat(
                        isMale: isMale,
                        heightCm: parseNum(heightCtrl.text) ?? p.heightCm,
                        neckCm: parseNum(neckCtrl.text) ?? p.neckCm,
                        waistCm: parseNum(waistCtrl.text) ?? p.waistCm,
                        hipCm: parseNum(hipCtrl.text) ?? p.hipCm,
                      );
                      if (est > 0) setModalState(() => bodyFat = est);
                    },
                    icon: const Icon(Icons.auto_fix_high_rounded,
                        size: 16, color: AppColors.cyan),
                    label: const Text(
                      'Ölçülerden Yağ Oranını Hesapla',
                      style: TextStyle(fontSize: 12, color: AppColors.cyan),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Vücut Yağ Oranı',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '%${bodyFat.toStringAsFixed(1)}',
                      style: const TextStyle(
                        color: AppColors.volt,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: bodyFat.clamp(6, 40),
                  min: 6,
                  max: 40,
                  activeColor: AppColors.volt,
                  onChanged: (v) => setModalState(() => bodyFat = v),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fat_loss', label: Text('Yağ Yakım')),
                    ButtonSegment(
                      value: 'hypertrophy',
                      label: Text('Hipertrofi'),
                    ),
                    ButtonSegment(value: 'strength', label: Text('Güç')),
                  ],
                  selected: {goal},
                  onSelectionChanged: (s) =>
                      setModalState(() => goal = s.first),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'atlas',
                      label: Text('Anatomik Atlas'),
                    ),
                    ButtonSegment(
                      value: 'realistic',
                      label: Text('Gerçekçi Vücut'),
                    ),
                  ],
                  selected: {avatarStyle},
                  onSelectionChanged: (s) =>
                      setModalState(() => avatarStyle = s.first),
                ),
                const SizedBox(height: 16),
                const SectionLabel('Sağlık Durumları & Kısıtlar'),
                const SizedBox(height: 4),
                const Text(
                  'Seçtiğin kısıtlara göre riskli hareketler işaretlenir ve güvenli alternatifler önerilir. Tıbbi tavsiye yerine geçmez.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: HealthCondition.values.map((cond) {
                    final active = selectedConditions.contains(cond);
                    return FilterChip(
                      label: Text(
                        healthConditionLabels[cond] ?? cond.name,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: active,
                      selectedColor: AppColors.coralSoft,
                      checkmarkColor: AppColors.coral,
                      side: BorderSide(
                        color: active ? AppColors.coral : AppColors.border,
                      ),
                      onSelected: (val) => setModalState(() {
                        if (val) {
                          if (!selectedConditions.contains(cond)) {
                            selectedConditions.add(cond);
                          }
                        } else {
                          selectedConditions.remove(cond);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const SectionLabel('Gizlilik & Veri Kontrolü'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'Fotoğraflar varsayılan olarak özel',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Vücut fotoğrafları cihazında kalır; iznin olmadan paylaşılmaz.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  value: photosPrivate,
                  activeThumbColor: AppColors.volt,
                  onChanged: (v) => setModalState(() => photosPrivate = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'Ölçü ve geçmişi koçla paylaş',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Sadece onay verdiğinde koçluk ekranında görünür.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                  value: shareWithCoach,
                  activeThumbColor: AppColors.volt,
                  onChanged: (v) => setModalState(() => shareWithCoach = v),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      final age = int.tryParse(ageCtrl.text);
                      double? parseNumber(String value) =>
                          double.tryParse(value.trim().replaceAll(',', '.'));
                      final height = parseNumber(heightCtrl.text);
                      final weight = parseNumber(weightCtrl.text);
                      final waist = parseNumber(waistCtrl.text);
                      final neck = parseNumber(neckCtrl.text);
                      if (age == null ||
                          age < 13 ||
                          age > 100 ||
                          height == null ||
                          height < 100 ||
                          height > 230 ||
                          weight == null ||
                          weight < 30 ||
                          weight > 350 ||
                          waist == null ||
                          waist < 40 ||
                          waist > 200 ||
                          neck == null ||
                          neck < 20 ||
                          neck > 80) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Yaş ve ölçüleri kontrol et. Ondalık değerlerde virgül veya nokta kullanabilirsin.',
                            ),
                          ),
                        );
                        return;
                      }
                      final shoulder = parseNumber(shoulderCtrl.text) ?? p.shoulderCm;
                      final chest = parseNumber(chestCtrl.text) ?? p.chestCm;
                      final hip = parseNumber(hipCtrl.text) ?? p.hipCm;
                      final arm = parseNumber(armCtrl.text) ?? p.armCm;
                      final thigh = parseNumber(thighCtrl.text) ?? p.thighCm;
                      state.updateUserProfile(
                        UserProfile(
                          fullName: nameCtrl.text.trim().isEmpty
                              ? 'Sporcu'
                              : nameCtrl.text.trim(),
                          isMale: isMale,
                          age: age,
                          heightCm: height,
                          weightKg: weight,
                          waistCm: waist,
                          neckCm: neck,
                          shoulderCm: shoulder,
                          chestCm: chest,
                          hipCm: hip,
                          armCm: arm,
                          thighCm: thigh,
                          bodyFatPct: bodyFat,
                          goal: goal,
                          avatarStyle: avatarStyle,
                          healthConditions: selectedConditions,
                          photosPrivateByDefault: photosPrivate,
                          shareMeasurementsWithCoach: shareWithCoach,
                        ),
                      );
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profil ve sağlık bilgilerin güncellendi!'),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.volt,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: ctx,
                        builder: (dCtx) => AlertDialog(
                          backgroundColor: AppColors.surface,
                          title: const Text('Tüm Verilerimi Sil'),
                          content: const Text(
                            'Bu cihazda kayıtlı profil, ölçüm, antrenman geçmişi ve mesaj verilerinin tamamı silinecek. Devam etmek istiyor musun?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dCtx, false),
                              child: const Text('Vazgeç'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.coral,
                              ),
                              onPressed: () => Navigator.pop(dCtx, true),
                              child: const Text('Evet, Tümünü Sil'),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) {
                        await state.clearAllLocalData();
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Tüm yerel verilerin temizlendi.'),
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.coral,
                      side: const BorderSide(color: Color(0x55FF4D4F)),
                    ),
                    icon: const Icon(Icons.delete_forever_rounded, size: 18),
                    label: const Text('Tüm Yerel Verilerimi Sil (KVKK)'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _showMonthlyCalibrationSheetStatic(
    BuildContext context,
    AppState state,
  ) {
    final c = state.latestScan;
    final wCtrl = TextEditingController(text: '${c.weightKg}');
    final hCtrl = TextEditingController(text: '${c.heightCm}');
    final shCtrl = TextEditingController(text: '${c.shoulderCm}');
    final chCtrl = TextEditingController(text: '${c.chestCm}');
    final waCtrl = TextEditingController(text: '${c.waistCm}');
    final hiCtrl = TextEditingController(text: '${c.hipCm}');
    final arCtrl = TextEditingController(text: '${c.armCm}');
    final thCtrl = TextEditingController(text: '${c.thighCm}');
    var goal = c.goal;
    String? frontPhoto;
    String? sidePhoto;
    String? backPhoto;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          maxChildSize: 0.95,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aylık 3D Tarama & Ölçü Kalibrasyonu',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _PhotoPickBtn(
                      label: frontPhoto != null ? 'Ön ✓' : 'Ön Foto',
                      picked: frontPhoto != null,
                      onTap: () async {
                        final res = await FilePicker.pickFiles(
                          type: FileType.image,
                        );
                        if (res != null && res.files.isNotEmpty) {
                          setModalState(
                            () => frontPhoto =
                                res.files.single.path ?? res.files.single.name,
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    _PhotoPickBtn(
                      label: sidePhoto != null ? 'Yan ✓' : 'Yan Foto',
                      picked: sidePhoto != null,
                      onTap: () async {
                        final res = await FilePicker.pickFiles(
                          type: FileType.image,
                        );
                        if (res != null && res.files.isNotEmpty) {
                          setModalState(
                            () => sidePhoto =
                                res.files.single.path ?? res.files.single.name,
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    _PhotoPickBtn(
                      label: backPhoto != null ? 'Arka ✓' : 'Arka Foto',
                      picked: backPhoto != null,
                      onTap: () async {
                        final res = await FilePicker.pickFiles(
                          type: FileType.image,
                        );
                        if (res != null && res.files.isNotEmpty) {
                          setModalState(
                            () => backPhoto =
                                res.files.single.path ?? res.files.single.name,
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fat_loss', label: Text('Yağ Yakım')),
                    ButtonSegment(
                      value: 'hypertrophy',
                      label: Text('Hipertrofi'),
                    ),
                    ButtonSegment(value: 'strength', label: Text('Güç')),
                  ],
                  selected: {goal},
                  onSelectionChanged: (s) =>
                      setModalState(() => goal = s.first),
                ),
                const SizedBox(height: 12),
                _TwoFields('Kilo (kg)', wCtrl, 'Boy (cm)', hCtrl),
                const SizedBox(height: 8),
                _TwoFields('Omuz (cm)', shCtrl, 'Göğüs (cm)', chCtrl),
                const SizedBox(height: 8),
                _TwoFields('Bel (cm)', waCtrl, 'Kalça (cm)', hiCtrl),
                const SizedBox(height: 8),
                _TwoFields('Kol (cm)', arCtrl, 'Bacak (cm)', thCtrl),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () {
                      final newW = double.tryParse(wCtrl.text) ?? c.weightKg;
                      final newWaist =
                          double.tryParse(waCtrl.text) ?? c.waistCm;
                      final newH = double.tryParse(hCtrl.text) ?? c.heightCm;
                      state.addBodyScan(
                        BodyScanSnapshot(
                          id: 'scan-${DateTime.now().millisecondsSinceEpoch}',
                          date: DateTime.now(),
                          weightKg: newW,
                          heightCm: newH,
                          shoulderCm:
                              double.tryParse(shCtrl.text) ?? c.shoulderCm,
                          chestCm: double.tryParse(chCtrl.text) ?? c.chestCm,
                          waistCm: newWaist,
                          hipCm: double.tryParse(hiCtrl.text) ?? c.hipCm,
                          armCm: double.tryParse(arCtrl.text) ?? c.armCm,
                          thighCm: double.tryParse(thCtrl.text) ?? c.thighCm,
                          goal: goal,
                          frontPhotoPath: frontPhoto,
                          sidePhotoPath: sidePhoto,
                          backPhotoPath: backPhoto,
                        ),
                      );
                      final p = state.userProfile;
                      p.weightKg = newW;
                      p.waistCm = newWaist;
                      p.heightCm = newH;
                      p.goal = goal;
                      final estFat = calculateNavyBodyFat(
                        isMale: p.isMale,
                        heightCm: newH,
                        neckCm: p.neckCm,
                        waistCm: newWaist,
                      );
                      if (estFat > 0) p.bodyFatPct = estFat;
                      state.updateUserProfile(p);
                      Navigator.pop(ctx);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.volt,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Kalibre Et & Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TwoFields extends StatelessWidget {
  final String l1;
  final TextEditingController c1;
  final String l2;
  final TextEditingController c2;
  const _TwoFields(this.l1, this.c1, this.l2, this.c2);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: c1,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: c2,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l2),
          ),
        ),
      ],
    );
  }
}

class _PhotoPickBtn extends StatelessWidget {
  final String label;
  final bool picked;
  final VoidCallback onTap;
  const _PhotoPickBtn({
    required this.label,
    required this.picked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: picked ? AppColors.volt : AppColors.textSecondary,
          side: BorderSide(
            color: picked ? AppColors.volt : AppColors.borderStrong,
          ),
        ),
        icon: Icon(
          picked ? Icons.check_circle_rounded : Icons.add_a_photo_rounded,
          size: 15,
        ),
        label: Text(label, style: const TextStyle(fontSize: 11.5)),
      ),
    );
  }
}

class _MeasureRow extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final bool positive;
  const _MeasureRow(this.label, this.value, this.delta, this.positive);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 72,
          child: Text(
            delta,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: positive ? AppColors.emerald : AppColors.coral,
            ),
          ),
        ),
      ],
    );
  }
}

class _DeltaCard extends StatelessWidget {
  final String label;
  final String value;
  final String delta;
  final bool positive;
  const _DeltaCard({
    required this.label,
    required this.value,
    required this.delta,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(10),
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
          ),
          Text(
            delta,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: positive ? AppColors.emerald : AppColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}
