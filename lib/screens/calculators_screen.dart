import 'package:flutter/material.dart';
import '../services/calculations.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> {
  double _weight = 80;
  int _reps = 6;
  bool _isMale = true;
  double _bodyWeight = 78;
  double _height = 178;
  int _age = 26;
  double _activityFactor = 1.2;
  double _neck = 39;
  double _waist = 83;
  double _hip = 98;
  double _plateTarget = 120;

  double? _parseNumber(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  @override
  Widget build(BuildContext context) {
    final epley = estimate1RMEpley(_weight, _reps);
    final brzycki = estimate1RMBrzycki(_weight, _reps);
    final bmr = calculateBmr(
      isMale: _isMale,
      weightKg: _bodyWeight,
      heightCm: _height,
      age: _age,
    );
    final tdee = (bmr * _activityFactor).round();
    final bf = calculateNavyBodyFat(
      isMale: _isMale,
      heightCm: _height,
      neckCm: _neck,
      waistCm: _waist,
      hipCm: _hip,
    );
    final plates = calculatePlates(_plateTarget);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        const Text(
          'HESAPLAMA MOTORU',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Bilimsel Araçlar',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 16),

        // 1RM Card
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('1RM Tahmini'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_weight',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Ağırlık (kg)',
                      ),
                      onChanged: (v) =>
                          setState(() => _weight = _parseNumber(v) ?? 0),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_reps',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tekrar'),
                      onChanged: (v) =>
                          setState(() => _reps = int.tryParse(v) ?? 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _BigValue('EPLEY 1RM', '$epley kg', AppColors.volt),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BigValue(
                      'BRZYCKI 1RM',
                      brzycki > 0 ? '$brzycki kg' : '—',
                      AppColors.cyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'İki formül de tahmin verir; özellikle yüksek tekrar sayılarında gerçek 1RM’den uzaklaşabilir.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // TDEE Card
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Kalori (TDEE) & Protein'),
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
                    child: TextFormField(
                      initialValue: '$_bodyWeight',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Kilo'),
                      onChanged: (v) =>
                          setState(() => _bodyWeight = _parseNumber(v) ?? 70),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_height',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Boy'),
                      onChanged: (v) =>
                          setState(() => _height = _parseNumber(v) ?? 175),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_age',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yaş'),
                      onChanged: (v) =>
                          setState(() => _age = int.tryParse(v) ?? 25),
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
                onChanged: (value) {
                  if (value != null) setState(() => _activityFactor = value);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _BigValue('BMR', '${bmr.round()}', Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _BigValue('TDEE', '$tdee', AppColors.volt)),
                  const SizedBox(width: 8),
                ],
              ),
              const SizedBox(height: 8),
              _BigValue(
                'AKTİF KİŞİLER İÇİN PROTEİN ARALIĞI',
                '${(_bodyWeight * 1.4).round()}–${(_bodyWeight * 2).round()} g/gün',
                AppColors.emerald,
              ),
              const SizedBox(height: 8),
              const Text(
                'Kalori ve protein sonuçları yaklaşık başlangıç tahminleridir. BMR formülü, aktivite ve kişisel sağlık durumunu tam olarak ölçmez.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              const SizedBox(height: 4),
              const Text(
                'Protein aralığı kaynağı: ISSN, Protein and Exercise position stand.',
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Kas gelişimi için beslenme'),
              const SizedBox(height: 10),
              Text(
                'Günlük protein hedefini ${(_bodyWeight * 1.4).round()}–${(_bodyWeight * 2).round()} g aralığında düşünebilirsin. Bunu gün içine birkaç öğüne yay; öğün başına yaklaşık 20–40 g pratik bir referanstır. Toplam günlük enerji ve sürdürülebilir beslenme düzeni, antrenman çevresindeki dakik hassasiyetten daha önemlidir.',
                style: const TextStyle(fontSize: 12, height: 1.45),
              ),
              const SizedBox(height: 8),
              const Text(
                'Önceliği çeşitli protein kaynakları, sebze-meyve, tam tahıllar ve kişisel ihtiyaca uygun enerji alımına ver. Takviyeler zorunlu değildir. Böbrek hastalığı veya başka bir sağlık durumunda kişisel hedef için sağlık uzmanına danış.',
                style: TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kaynak: ISSN, Protein and Exercise position stand.',
                style: TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Body Fat
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Navy Yağ Oranı'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_neck',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Boyun (cm)',
                      ),
                      onChanged: (v) =>
                          setState(() => _neck = _parseNumber(v) ?? 38),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_waist',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Bel (cm)'),
                      onChanged: (v) =>
                          setState(() => _waist = _parseNumber(v) ?? 82),
                    ),
                  ),
                  if (!_isMale) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue: '$_hip',
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Kalça (cm)',
                        ),
                        onChanged: (v) {
                          final parsed = _parseNumber(v);
                          if (parsed != null) setState(() => _hip = parsed);
                        },
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              _BigValue(
                'TAHMİNİ YAĞ ORANI',
                '%${bf.toStringAsFixed(1)}',
                AppColors.emerald,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Plates
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Halter Plaka Hesabı (20 kg Bar)'),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: '$_plateTarget',
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hedef Ağırlık (kg)',
                ),
                onChanged: (v) =>
                    setState(() => _plateTarget = _parseNumber(v) ?? 20),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: plates.isEmpty
                    ? [const Text('Sadece boş bar (20 kg)')]
                    : plates
                          .map(
                            (p) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.voltSoft,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0x44C6FF00),
                                ),
                              ),
                              child: Text(
                                '${p.value} × ${p.key} kg',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.volt,
                                ),
                              ),
                            ),
                          )
                          .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BigValue extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _BigValue(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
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
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}
