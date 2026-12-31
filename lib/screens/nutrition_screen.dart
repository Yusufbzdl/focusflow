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
    final waterTargetMl = state.recommendedWaterMl;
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
          'Son manuel/tahmini ölçülerin (${scan.weightKg} kg • Bel ${scan.waistCm} cm) üzerinden hesaplandı.'
          '${state.usesCreatine ? ' Kreatin için +500 ml su eklendi.' : ''}'
          '${state.usesWhey ? ' Whey (+24g protein / +120 kcal) eklendi.' : ''}',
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
        Builder(
          builder: (context) {
            final calTarget = (macros['calories'] ?? 2400).clamp(1, 9999);
            final pTarget = (macros['protein'] ?? 150).clamp(1, 999);
            final cTarget = (macros['carbs'] ?? 250).clamp(1, 999);
            final fTarget = (macros['fat'] ?? 70).clamp(1, 999);
            final calConsumed = state.consumedCalories;
            final pConsumed = state.consumedProtein;
            final cConsumed = state.consumedCarbs;
            final fConsumed = state.consumedFat;
            return BentoCard(
              gradient: AppColors.heroCardGradient,
              borderColor: AppColors.borderStrong,
              child: Row(
                children: [
                  SingleMetricRing(
                    progress: (calConsumed / calTarget).clamp(0.0, 1.0),
                    size: 112,
                    strokeWidth: 10,
                    color: AppColors.volt,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$calConsumed',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '/ $calTarget kcal',
                          style: const TextStyle(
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
                        _MacroBarLine(
                          'Protein',
                          '$pConsumed / $pTarget g',
                          (pConsumed / pTarget).clamp(0.0, 1.0),
                          AppColors.cyan,
                        ),
                        const SizedBox(height: 10),
                        _MacroBarLine(
                          'Karbonhidrat',
                          '$cConsumed / $cTarget g',
                          (cConsumed / cTarget).clamp(0.0, 1.0),
                          AppColors.volt,
                        ),
                        const SizedBox(height: 10),
                        _MacroBarLine(
                          'Yağ',
                          '$fConsumed / $fTarget g',
                          (fConsumed / fTarget).clamp(0.0, 1.0),
                          AppColors.orange,
                        ),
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
            );
          },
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
                      checkColor: Colors.white,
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

        // Hedefe Göre Hazır Diyet Planları
        const SectionLabel('Hazır Diyet Planları (Tek Tıkla Uygula)'),
        const SizedBox(height: 8),
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _DietPlanCard(
                title: 'Yağ Yakım Diyeti',
                subtitle: '~1850 kcal • Yüksek Protein',
                color: AppColors.coral,
                locked: state.userProfile.restrictCalorieDeficit,
                onTap: () {
                  if (state.userProfile.restrictCalorieDeficit) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Güvenlik koruması nedeniyle kalori açığı diyeti kapalıdır.',
                        ),
                      ),
                    );
                    return;
                  }
                  state.applyDietTemplate([
                    DailyMealItem(
                      id: 'd-fl-1',
                      name: '3 Yumurta + Lor & Yeşillik',
                      portion: 'Kahvaltı',
                      calories: 380,
                      proteinG: 32,
                      carbsG: 12,
                      fatG: 22,
                    ),
                    DailyMealItem(
                      id: 'd-fl-2',
                      name: '200g Izgara Tavuk + Bulgur + Salata',
                      portion: 'Öğle',
                      calories: 560,
                      proteinG: 50,
                      carbsG: 55,
                      fatG: 12,
                    ),
                    DailyMealItem(
                      id: 'd-fl-3',
                      name: 'Süzme Yoğurt + Yaban Mersini',
                      portion: 'Ara Öğün',
                      calories: 210,
                      proteinG: 20,
                      carbsG: 22,
                      fatG: 4,
                    ),
                    DailyMealItem(
                      id: 'd-fl-4',
                      name: '180g Balık / Hindi + Fırın Sebze',
                      portion: 'Akşam',
                      calories: 480,
                      proteinG: 44,
                      carbsG: 28,
                      fatG: 18,
                    ),
                  ]);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Yağ Yakım Diyeti bugünkü öğünlere uygulandı!'),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _DietPlanCard(
                title: 'Kas Kazanım Diyeti',
                subtitle: '~2800 kcal • Temiz Hacim',
                color: AppColors.volt,
                onTap: () {
                  state.applyDietTemplate([
                    DailyMealItem(
                      id: 'd-hyp-1',
                      name: '80g Yulaf + 3 Yumurta + Muz',
                      portion: 'Kahvaltı',
                      calories: 640,
                      proteinG: 36,
                      carbsG: 84,
                      fatG: 18,
                    ),
                    DailyMealItem(
                      id: 'd-hyp-2',
                      name: '220g Tavuk + 300g Pirinç Pilavı',
                      portion: 'Öğle',
                      calories: 820,
                      proteinG: 58,
                      carbsG: 112,
                      fatG: 12,
                    ),
                    DailyMealItem(
                      id: 'd-hyp-3',
                      name: 'Whey + Pirinç Unu / Fıstık Ezmesi',
                      portion: 'Antrenman Sonrası',
                      calories: 460,
                      proteinG: 34,
                      carbsG: 54,
                      fatG: 11,
                    ),
                    DailyMealItem(
                      id: 'd-hyp-4',
                      name: '200g Kırmızı Et + 300g Patates',
                      portion: 'Akşam',
                      calories: 760,
                      proteinG: 48,
                      carbsG: 66,
                      fatG: 26,
                    ),
                  ]);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kas Kazanım Diyeti bugünkü öğünlere uygulandı!'),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _DietPlanCard(
                title: 'Dengeli Koruma',
                subtitle: '~2300 kcal • Günlük Fit',
                color: AppColors.cyan,
                onTap: () {
                  state.applyDietTemplate([
                    DailyMealItem(
                      id: 'd-bal-1',
                      name: 'Omlet + Tam Buğday Ekmek',
                      portion: 'Kahvaltı',
                      calories: 480,
                      proteinG: 28,
                      carbsG: 42,
                      fatG: 20,
                    ),
                    DailyMealItem(
                      id: 'd-bal-2',
                      name: '180g Tavuk + Makarna + Salata',
                      portion: 'Öğle',
                      calories: 680,
                      proteinG: 48,
                      carbsG: 78,
                      fatG: 16,
                    ),
                    DailyMealItem(
                      id: 'd-bal-3',
                      name: 'Kefir + Çiğ Badem + Elma',
                      portion: 'Ara Öğün',
                      calories: 320,
                      proteinG: 14,
                      carbsG: 28,
                      fatG: 16,
                    ),
                    DailyMealItem(
                      id: 'd-bal-4',
                      name: '180g Somon + Haşlanmış Patates',
                      portion: 'Akşam',
                      calories: 620,
                      proteinG: 42,
                      carbsG: 48,
                      fatG: 24,
                    ),
                  ]);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Dengeli Koruma Diyeti uygulandı!'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Canlı Öğünlerim Listesi (Görsel Ekran 7)
        SectionLabel(
          'Öğünlerim',
          trailing: TextButton.icon(
            onPressed: () => _showAddMealDialog(context, state),
            icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.volt),
            label: const Text(
              'Öğün Ekle',
              style: TextStyle(fontSize: 12, color: AppColors.volt),
            ),
          ),
        ),
        const SizedBox(height: 8),
        BentoCard(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
          child: Column(
            children: state.dailyMeals.map((meal) {
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: meal.eatenToday
                        ? const Color(0x2222C55E)
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.restaurant_rounded,
                    size: 18,
                    color: meal.eatenToday
                        ? AppColors.emerald
                        : AppColors.textSecondary,
                  ),
                ),
                title: Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${meal.calories} kcal • ${meal.portion} • P:${meal.proteinG}g',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: IconButton(
                  onPressed: () => state.toggleMealEaten(meal.id),
                  icon: Icon(
                    meal.eatenToday
                        ? Icons.check_circle_rounded
                        : Icons.add_circle_outline_rounded,
                    color: meal.eatenToday
                        ? AppColors.emerald
                        : AppColors.textMuted,
                  ),
                ),
              );
            }).toList(),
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

  void _showAddMealDialog(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController();
    final portionCtrl = TextEditingController(text: '1 porsiyon');
    final calCtrl = TextEditingController(text: '350');
    final pCtrl = TextEditingController(text: '25');
    final cCtrl = TextEditingController(text: '35');
    final fCtrl = TextEditingController(text: '10');
    showDialog(
      context: context,
      builder: (dCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Yeni Öğün Ekle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Öğün Adı'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: portionCtrl,
                decoration: const InputDecoration(labelText: 'Porsiyon / Gramaj'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: calCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Kalori'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: pCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Protein (g)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Karb (g)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: fCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Yağ (g)'),
                    ),
                  ),
                ],
              ),
            ],
          ),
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
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              state.addCustomMeal(
                DailyMealItem(
                  id: 'meal-${DateTime.now().millisecondsSinceEpoch}',
                  name: name,
                  portion: portionCtrl.text.trim().isEmpty
                      ? '1 porsiyon'
                      : portionCtrl.text.trim(),
                  calories: int.tryParse(calCtrl.text) ?? 300,
                  proteinG: int.tryParse(pCtrl.text) ?? 20,
                  carbsG: int.tryParse(cCtrl.text) ?? 30,
                  fatG: int.tryParse(fCtrl.text) ?? 10,
                  eatenToday: true,
                ),
              );
              Navigator.pop(dCtx);
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}

class _DietPlanCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final bool locked;
  final VoidCallback onTap;

  const _DietPlanCard({
    required this.title,
    required this.subtitle,
    required this.color,
    this.locked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: BentoCard(
        padding: const EdgeInsets.all(12),
        borderColor: color.withValues(alpha: 0.45),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  locked ? Icons.lock_rounded : Icons.restaurant_menu_rounded,
                  size: 16,
                  color: color,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              locked ? 'Güvenlik nedeniyle kapalı' : subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              locked ? 'Kısıtlı' : 'Uygula →',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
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
