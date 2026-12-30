import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

class SimulatorScreen extends StatefulWidget {
  final AppState state;
  const SimulatorScreen({super.key, required this.state});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  double _currentWeight = 82;
  double _targetWeight = 75;
  double _height = 178;
  int _age = 26;
  bool _isMale = true;
  double _activityFactor = 1.375;
  int _weeks = 12;
  String _goal = 'cut'; // cut | recomp | bulk

  @override
  Widget build(BuildContext context) {
    final bmr = calculateBmr(
      isMale: _isMale,
      weightKg: _currentWeight,
      heightCm: _height,
      age: _age,
    );
    final tdee = (bmr * _activityFactor).round();
    final weightDelta = _targetWeight - _currentWeight;
    // Static energy math is only a rough starting estimate; actual weight
    // change adapts over time and should be reviewed against weekly trends.
    final totalKcalDelta = weightDelta * 7700;
    final rawDailyDelta = (totalKcalDelta / (_weeks * 7)).round();
    final dailyDelta = rawDailyDelta.clamp(
      -(tdee * 0.2).round(),
      (tdee * 0.1).round(),
    );
    final goalRateLimited = dailyDelta != rawDailyDelta;
    final estimatedWeeklyRatePct = _currentWeight > 0
        ? dailyDelta.abs() * 7 / 7700 / _currentWeight * 100
        : 0.0;
    final targetCalories = tdee + dailyDelta;
    final proteinLow = (_currentWeight * 1.4).round();
    final proteinHigh = (_currentWeight * 2.0).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        const Text(
          'VÜCUT DÖNÜŞÜM SİMÜLATÖRÜ',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: AppColors.volt,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Hedef Vücut & Plan',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Yetişkinler için yaklaşık enerji ve protein aralığı çıkarır. Sonuçları birkaç haftalık kilo ortalaması ve performansına göre ayarla.',
        ),
        const SizedBox(height: 16),

        // Visual Transformation Preview Card (Before -> Target)
        BentoCard(
          borderColor: const Color(0x44C6FF00),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _AvatarPreview(
                    label: 'ŞİMDİ',
                    weightLabel: '${_currentWeight.round()} kg',
                    tint: AppColors.textSecondary,
                    dimmed: true,
                    selected: MuscleRegionId.core,
                  ),
                  Column(
                    children: [
                      const Icon(
                        Icons.double_arrow_rounded,
                        color: AppColors.volt,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_weeks HAFTA',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppColors.volt,
                        ),
                      ),
                    ],
                  ),
                  _AvatarPreview(
                    label: 'HEDEF',
                    weightLabel: '${_targetWeight.round()} kg',
                    tint: AppColors.volt,
                    dimmed: false,
                    selected: MuscleRegionId.chest,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 18,
                      color: AppColors.cyan,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Bu ekran fotoğraf veya vücut kompozisyonu analizi yapmaz. Hedef ağırlık görseli yalnızca sayısal bir plan taslağıdır.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Parameters
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Vücut & Hedef Parametreleri'),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'cut', label: Text('Yağ Yakım')),
                  ButtonSegment(value: 'recomp', label: Text('Rekompozisyon')),
                  ButtonSegment(value: 'bulk', label: Text('Hacim')),
                ],
                selected: {_goal},
                onSelectionChanged: (s) {
                  setState(() {
                    _goal = s.first;
                    if (_goal == 'cut') _targetWeight = _currentWeight - 6;
                    if (_goal == 'recomp') _targetWeight = _currentWeight;
                    if (_goal == 'bulk') _targetWeight = _currentWeight + 5;
                  });
                },
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Erkek')),
                  ButtonSegment(value: false, label: Text('Kadın')),
                ],
                selected: {_isMale},
                onSelectionChanged: (s) => setState(() => _isMale = s.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _NumberInput(
                      label: 'Boy (cm)',
                      value: _height,
                      onChanged: (v) =>
                          setState(() => _height = v.clamp(120, 230)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _NumberInput(
                      label: 'Yaş',
                      value: _age.toDouble(),
                      integer: true,
                      onChanged: (v) =>
                          setState(() => _age = v.round().clamp(18, 100)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<double>(
                initialValue: _activityFactor,
                decoration: const InputDecoration(
                  labelText: 'Günlük aktivite düzeyi',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 1.2,
                    child: Text('Düşük — çoğunlukla oturarak'),
                  ),
                  DropdownMenuItem(
                    value: 1.375,
                    child: Text('Hafif — haftada 1–3 gün hareket'),
                  ),
                  DropdownMenuItem(
                    value: 1.55,
                    child: Text('Orta — haftada 3–5 gün hareket'),
                  ),
                  DropdownMenuItem(
                    value: 1.725,
                    child: Text('Yüksek — haftada 6–7 gün hareket'),
                  ),
                  DropdownMenuItem(
                    value: 1.9,
                    child: Text('Çok yüksek — yoğun fiziksel iş/antrenman'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _activityFactor = v);
                },
              ),
              const SizedBox(height: 14),
              _SliderRow(
                label: 'Mevcut Kilo',
                valueLabel: '${_currentWeight.round()} kg',
                value: _currentWeight,
                min: 45,
                max: 130,
                onChanged: (v) => setState(() => _currentWeight = v),
              ),
              _SliderRow(
                label: 'Hedef Kilo',
                valueLabel: '${_targetWeight.round()} kg',
                value: _targetWeight,
                min: 45,
                max: 130,
                onChanged: (v) => setState(() => _targetWeight = v),
              ),
              _SliderRow(
                label: 'Hedef Süre',
                valueLabel: '$_weeks hafta',
                value: _weeks.toDouble(),
                min: 4,
                max: 24,
                onChanged: (v) => setState(() => _weeks = v.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Projected Plan Output
        const SectionLabel('Simüle Edilen Günlük Plan'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PlanStat(
                label: 'HEDEF KALORİ',
                value: '$targetCalories',
                sub: dailyDelta <= 0
                    ? '${dailyDelta.abs()} kcal açık'
                    : '+$dailyDelta kcal fazla',
                color: AppColors.volt,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlanStat(
                label: 'PROTEİN',
                value: '$proteinLow–$proteinHigh g',
                sub: 'günlük tahmini aralık',
                color: AppColors.emerald,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _PlanStat(
                label: 'AEROBİK HEDEF',
                value: '150–300 dk',
                sub: 'orta yoğunluk / hafta',
                color: AppColors.cyan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PlanStat(
                label: 'TAHMİN SINIRI',
                value: '±%20',
                sub: 'TDEE çevresinde',
                color: AppColors.coral,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Tahmini hız: haftada vücut ağırlığının %${estimatedWeeklyRatePct.toStringAsFixed(2)}’si.${goalRateLimited ? ' Seçtiğin süre bu başlangıç sınırını aşıyor; hedefe ulaşmak için süreyi uzat.' : ''}',
          style: TextStyle(
            fontSize: 11,
            height: 1.35,
            color: goalRateLimited ? AppColors.orange : AppColors.textMuted,
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'Aerobik hedef kaynağı: WHO yetişkin fiziksel aktivite rehberi. Protein aralığı: ISSN protein ve egzersiz görüşü.',
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: 16),

        const Text(
          'Kalori hesabı başlangıç tahminidir; 7700 kcal/kg varsayımı vücut ağırlığının zaman içindeki uyumunu tam modellemez. Hızlı kilo değişimi hedeflerinde süreyi uzat. Bu araç çocuklar, gebelik/emzirme veya hastalık durumları için kişisel plan oluşturmaz.',
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton.icon(
            onPressed: () => widget.state.setTab(1),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.volt,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.accessibility_new_rounded),
            label: const Text(
              'Öncelikli Kas Bölgelerini Gör',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarPreview extends StatelessWidget {
  final String label;
  final String weightLabel;
  final Color tint;
  final bool dimmed;
  final MuscleRegionId selected;

  const _AvatarPreview({
    required this.label,
    required this.weightLabel,
    required this.tint,
    required this.dimmed,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: tint,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 120,
          height: 205,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dimmed ? AppColors.border : const Color(0x66C6FF00),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.contain,
            child: Opacity(
              opacity: dimmed ? 0.65 : 1.0,
              child: InteractiveBodySilhouette(
                isFront: true,
                selected: selected,
                fatigue: const {},
                heatmap: !dimmed,
                onSelect: (_) {},
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          weightLabel,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              valueLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.volt,
              ),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: AppColors.volt,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _NumberInput extends StatelessWidget {
  final String label;
  final double value;
  final bool integer;
  final ValueChanged<double> onChanged;

  const _NumberInput({
    required this.label,
    required this.value,
    required this.onChanged,
    this.integer = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value.round().toString(),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      onChanged: (text) {
        final parsed = double.tryParse(text.replaceAll(',', '.'));
        if (parsed != null) onChanged(parsed);
      },
    );
  }
}

class _PlanStat extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color color;

  const _PlanStat({
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
