import 'package:flutter/material.dart';
import '../models/fitness_models.dart';
import '../services/calculations.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/athletic_widgets.dart';

/// İlk Giriş, Hesap Bilgisi & Hızlı Vücut Kurulum Ekranı (PDF Bölüm 12)
class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '25');
  final _heightCtrl = TextEditingController(text: '176');
  final _weightCtrl = TextEditingController(text: '75');
  bool _isMale = true;
  String _goal = 'hypertrophy';
  final List<HealthCondition> _conditions = [];

  @override
  void initState() {
    super.initState();
    final p = widget.state.userProfile;
    if (p.fullName != 'Sporcu') _nameCtrl.text = p.fullName;
    _ageCtrl.text = '${p.age}';
    _heightCtrl.text = '${p.heightCm.round()}';
    _weightCtrl.text = '${p.weightKg}';
    _isMale = p.isMale;
    _goal = p.goal;
    _conditions.addAll(p.healthConditions);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    final name = _nameCtrl.text.trim().isEmpty ? 'Sporcu' : _nameCtrl.text.trim();
    final age = (int.tryParse(_ageCtrl.text.trim()) ?? 25).clamp(13, 99);
    final height =
        (double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.')) ?? 176)
            .clamp(120.0, 230.0);
    final weight =
        (double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 75)
            .clamp(35.0, 300.0);
    final p = widget.state.userProfile;
    final estFat = calculateNavyBodyFat(
      isMale: _isMale,
      heightCm: height,
      neckCm: p.neckCm,
      waistCm: p.waistCm,
      hipCm: p.hipCm,
    );
    await widget.state.completeOnboarding(
      UserProfile(
        fullName: name,
        isMale: _isMale,
        age: age,
        heightCm: height,
        weightKg: weight,
        neckCm: p.neckCm,
        shoulderCm: p.shoulderCm,
        chestCm: p.chestCm,
        waistCm: p.waistCm,
        hipCm: p.hipCm,
        armCm: p.armCm,
        thighCm: p.thighCm,
        bodyFatPct: estFat > 0 ? estFat : p.bodyFatPct,
        goal: _goal,
        avatarStyle: p.avatarStyle,
        healthConditions: _conditions,
        photosPrivateByDefault: p.photosPrivateByDefault,
        shareMeasurementsWithCoach: p.shareMeasurementsWithCoach,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 82,
                      height: 82,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.accessibility_new_rounded,
                          size: 42,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'FocusFlow 3D’ye Hoş Geldin',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Vücudunu tanı, hedefini seç ve sana uygun bilimsel antrenmanı başlat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),

                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Kişisel Bilgilerin'),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Adın veya Kullanıcı Adın',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Erkek')),
                          ButtonSegment(value: false, label: Text('Kadın')),
                        ],
                        selected: {_isMale},
                        onSelectionChanged: (s) =>
                            setState(() => _isMale = s.first),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _ageCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Yaş'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _heightCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Boy (cm)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _weightCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Kilo (kg)',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                BentoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionLabel('Ana Hedefin'),
                      const SizedBox(height: 10),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'hypertrophy',
                            label: Text('Kas Kazanımı'),
                          ),
                          ButtonSegment(
                            value: 'fat_loss',
                            label: Text('Yağ Kaybı'),
                          ),
                          ButtonSegment(
                            value: 'strength',
                            label: Text('Güç'),
                          ),
                        ],
                        selected: {_goal},
                        onSelectionChanged: (s) =>
                            setState(() => _goal = s.first),
                      ),
                      const SizedBox(height: 14),
                      const SectionLabel('Varsa Sağlık Kısıtların (İsteğe Bağlı)'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          HealthCondition.lowerBackPain,
                          HealthCondition.kneePain,
                          HealthCondition.shoulderImpingement,
                          HealthCondition.hypertensionHeart,
                        ].map((c) {
                          final active = _conditions.contains(c);
                          return FilterChip(
                            label: Text(
                              healthConditionLabels[c] ?? c.name,
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: active,
                            selectedColor: AppColors.coralSoft,
                            onSelected: (v) => setState(() {
                              if (v) {
                                _conditions.add(c);
                              } else {
                                _conditions.remove(c);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FilledButton.icon(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text(
                      'Giriş Yap & Başla',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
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
