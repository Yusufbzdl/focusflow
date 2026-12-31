import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'screens/anatomy_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/digital_twin_screen.dart';
import 'screens/exercises_screen.dart';
import 'screens/home_screen.dart';
import 'screens/live_workout_screen.dart';
import 'screens/nutrition_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/programs_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/ai_coach_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const FocusFlowFitApp());
}

class FocusFlowFitApp extends StatefulWidget {
  const FocusFlowFitApp({super.key});

  @override
  State<FocusFlowFitApp> createState() => _FocusFlowFitAppState();
}

class _FocusFlowFitAppState extends State<FocusFlowFitApp> {
  final AppState _state = AppState();

  @override
  void initState() {
    super.initState();
    _state.loadLocal();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'FocusFlow 3D — Akıllı Fitness & Koçluk',
          debugShowCheckedModeBanner: false,
          theme: buildFocusFlowLightTheme(),
          darkTheme: buildFocusFlowTheme(),
          themeMode: _state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
          builder: (ctx, child) {
            final mq = MediaQuery.of(ctx);
            return MediaQuery(
              data: mq.copyWith(disableAnimations: _state.reduceMotion),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _state.hasCompletedOnboarding
              ? _AppShell(state: _state)
              : OnboardingScreen(state: _state),
        );
      },
    );
  }
}

/// 5-tab navigation matching the dark cosmic-violet design:
/// 0: Ana Sayfa | 1: Vücut | 2: Antrenman | 3: İlerleme | 4: Profil
class _AppShell extends StatefulWidget {
  final AppState state;
  const _AppShell({required this.state});

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _muscleSubTab = 0; // 0: Kas Haritası, 1: Hareket Kütüphanesi
  int _workoutSubTab = 0; // 0: Programlar, 1: Geçmiş & Analitik

  static const _items = [
    (Icons.home_rounded, 'Ana Sayfa'),
    (Icons.accessibility_new_rounded, 'Vücut'),
    (Icons.fitness_center_rounded, 'Antrenman'),
    (Icons.bar_chart_rounded, 'İlerleme'),
    (Icons.person_rounded, 'Profil'),
  ];

  int _normalizeTab(int raw) {
    if (raw >= 0 && raw < 5) return raw;
    if (raw == 6) return 2;
    if (raw == 7) return 4;
    if (raw == 5) return 3;
    return 0;
  }

  Widget _buildBody(int tab) {
    final state = widget.state;
    switch (tab) {
      case 1:
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Kas Haritası')),
                  ButtonSegment(value: 1, label: Text('Hareket Kütüphanesi')),
                ],
                selected: {_muscleSubTab},
                onSelectionChanged: (s) =>
                    setState(() => _muscleSubTab = s.first),
              ),
            ),
            Expanded(
              child: _muscleSubTab == 0
                  ? AnatomyScreen(state: state)
                  : ExercisesScreen(state: state),
            ),
          ],
        );
      case 2:
        if (state.activeWorkout != null) {
          return LiveWorkoutScreen(state: state);
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Programlar')),
                  ButtonSegment(value: 1, label: Text('Geçmiş & Analitik')),
                ],
                selected: {_workoutSubTab},
                onSelectionChanged: (s) =>
                    setState(() => _workoutSubTab = s.first),
              ),
            ),
            Expanded(
              child: _workoutSubTab == 0
                  ? ProgramsScreen(state: state)
                  : AnalyticsScreen(state: state),
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Gelişimim')),
                  ButtonSegment(value: 1, label: Text('Diyet & Beslenme')),
                ],
                selected: {state.progressSubTab},
                onSelectionChanged: (s) => state.setProgressSubTab(s.first),
              ),
            ),
            Expanded(
              child: state.progressSubTab == 0
                  ? DigitalTwinScreen(state: state)
                  : NutritionScreen(state: state),
            ),
          ],
        );
      case 4:
        return ProfileScreen(state: state);
      default:
        return HomeScreen(state: state);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final tab = _normalizeTab(state.currentTab);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              if (isWide)
                Container(
                  width: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(right: BorderSide(color: AppColors.border)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 22),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.accessibility_new_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final active = tab == i;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: InkWell(
                                onTap: () => state.setTab(i),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.voltSoft
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        _items[i].$1,
                                        size: 21,
                                        color: active
                                            ? AppColors.volt
                                            : AppColors.textMuted,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _items[i].$2,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: active
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: active
                                              ? AppColors.volt
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isWide ? 0 : 72),
                        child: _buildBody(tab),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Globally accessible AI Coach floating button (respects system nav bar)
          Positioned(
            right: 18,
            bottom: isWide ? 24 : 84 + bottomInset,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => showAiCoachSheet(context, state),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0x88C4B5FD),
                      width: 1.2,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x666D28D9),
                        blurRadius: 18,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'AI Koç',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!isWide)
            Positioned(
              left: 12,
              right: 12,
              bottom: 10 + bottomInset,
              child: Material(
                color: const Color(0xF5131022),
                elevation: 8,
                shadowColor: const Color(0x66000000),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                  side: const BorderSide(color: AppColors.borderStrong),
                ),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: 62,
                  child: Row(
                    children: _items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final active = tab == i;
                      return Expanded(
                        flex: active ? 2 : 1,
                        child: InkWell(
                          onTap: () => state.setTab(i),
                          borderRadius: BorderRadius.circular(999),
                          child: Center(
                            child: AnimatedContainer(
                              duration: state.reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: active ? 10 : 6,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: active
                                    ? AppColors.primaryGradient
                                    : null,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    entry.value.$1,
                                    size: 20,
                                    color: active
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                  if (active) ...[
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        entry.value.$2,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
