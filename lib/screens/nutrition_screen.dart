import 'package:flutter/material.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

/// Tab 4 — Akıllı Makro & Kalori Motoru, Öğün Şablonları, Su/Takviye Takibi & Hızlı Hesaplayıcı
class NutritionScreen extends StatefulWidget {
  final AppState state;
  const NutritionScreen({super.key, required this.state});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  double _oneRmWeight = 80;
  int _oneRmReps = 6;
  double _plateTarget = 100;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final macros = state.calibratedMacros;
    final scan = state.latestScan;
    final waterTargetMl = (scan.weightKg * 42).round();
    final waterRatio = (state.waterMlToday / waterTargetMl).clamp(0.0, 1.0);
    final epley = estimate1RMEpley(_oneRmWeight, _oneRmReps);
    final plates = calculatePlates(_plateTarget);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      children: [
        const Text(
          'BESLENME & TOPARLANMA',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Akıllı Makro & Takviye',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Son manuel/tahmini ölçülerin (${scan.weightKg} kg • Bel ${scan.waistCm} cm) üzerinden başlangıç tahmini olarak hesaplandı.',
          style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
        ),
        if (state.userProfile.restrictCalorieDeficit) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0x1FFF9F1C),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x66FF9F1C)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: AppColors.orange,
                  size: 18,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Güvenlik Koruması Aktif: 18 yaş altı, hamilelik/emzirme veya yeme bozukluğu öyküsü durumunda kalori açığı önerisi otomatik olarak devre dışı bırakılır. Beslenme planın için lütfen bir diyetisyen veya hekimle görüş.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        // Görsel Ekran 7: Büyük Dairesel Kalori Halkası + Sağda Makro Barları
        BentoCard(
          gradient: AppColors.heroCardGradient,
          borderColor: AppColors.borderStrong,
          child: Row(
            children: [
              SingleMetricRing(
                progress: 0.72,
                size: 112,
                strokeWidth: 10,
                color: AppColors.volt,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${macros['calories']}',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'kcal hedef',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MacroBarLine('Protein', '${macros['protein']} g', 0.78, AppColors.cyan),
                    const SizedBox(height: 10),
                    _MacroBarLine('Karbonhidrat', '${macros['carbs']} g', 0.62, AppColors.volt),
                    const SizedBox(height: 10),
                    _MacroBarLine('Yağ', '${macros['fat']} g', 0.54, AppColors.orange),
                    const SizedBox(height: 8),
                    Text(
                      'BMR ${macros['bmr']} • TDEE ${macros['tdee']}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Water Tracker
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.water_drop_rounded,
                          color: AppColors.cyan, size: 18),
                      SizedBox(width: 6),
                      Text('Su Tüketimi',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Text(
                    '${(state.waterMlToday / 1000).toStringAsFixed(2)} / ${(waterTargetMl / 1000).toStringAsFixed(1)} L',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.cyan,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: waterRatio,
                  minHeight: 8,
                  backgroundColor: AppColors.bg,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => state.addWaterMl(250),
                    child: const Text('+250 ml'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => state.addWaterMl(500),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.cyan,
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('+500 ml',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => state.addWaterMl(-250),
                    child: const Text('-250',
                        style: TextStyle(color: AppColors.textMuted)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Supplement Checklist
        const SectionLabel('Bilimsel Takviye Hatırlatıcıları'),
        const SizedBox(height: 8),
        BentoCard(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
          child: Column(
            children: state.supplements
                .map((sup) => CheckboxListTile(
                      dense: true,
                      value: sup.takenToday,
                      activeColor: AppColors.volt,
                      checkColor: Colors.black,
                      title: Text('${sup.name} (${sup.dosage})',
                          style: const TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w700)),
                      subtitle: Text(sup.timing,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                      onChanged: (_) => state.toggleSupplement(sup.id),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Practical Meal Templates
        const SectionLabel('Örnek Pratik Öğün Şablonu'),
        const SizedBox(height: 8),
        const BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MealRow('Kahvaltı', '3 yumurta + 80g yulaf + muz • ~40g P'),
              Divider(height: 16),
              _MealRow('Öğle (Antrenman Öncesi)',
                  '180g tavuk göğsü + 250g pirinç + salata • ~52g P'),
              Divider(height: 16),
              _MealRow('Antrenman Sonrası',
                  '1 ölçek whey veya 200g süzme yoğurt + meyve • ~28g P'),
              Divider(height: 16),
              _MealRow('Akşam',
                  '180g somon/kırmızı et + patates + brokoli • ~45g P'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Compact 1RM & Plate Quick Tool
        const SectionLabel('Hızlı 1RM & Plaka Hesaplayıcı'),
        const SizedBox(height: 8),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_oneRmWeight',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'kg'),
                      onChanged: (v) =>
                          setState(() => _oneRmWeight = double.tryParse(v) ?? 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      initialValue: '$_oneRmReps',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tekrar'),
                      onChanged: (v) =>
                          setState(() => _oneRmReps = int.tryParse(v) ?? 1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('TAH. 1RM',
                          style: TextStyle(
                              fontSize: 9, color: AppColors.textMuted)),
                      Text(
                        '$epley kg',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.volt,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: TextFormField(
                      initialValue: '$_plateTarget',
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Toplam kg'),
                      onChanged: (v) => setState(
                          () => _plateTarget = double.tryParse(v) ?? 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: plates.isEmpty
                          ? [const Text('Boş bar (20 kg)')]
                          : plates
                              .map((p) => Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text('${p.value}×${p.key}kg',
                                        style: const TextStyle(fontSize: 11)),
                                  ))
                              .toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MacroBarLine extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;
  const _MacroBarLine(this.label, this.value, this.progress, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.bg,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MealRow extends StatelessWidget {
  final String title;
  final String detail;
  const _MealRow(this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(detail,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
