import React, { Suspense, lazy } from 'react';
import {
  Activity,
  BarChart3,
  Calculator,
  ClipboardList,
  Dumbbell,
  Home,
  PlayCircle,
  Settings,
  Users,
} from 'lucide-react';
import { useAppStore } from './store/useAppStore';
import { AppTab } from './types/fitness';

const AnatomyView = lazy(() => import('./features/anatomy/AnatomyView').then((m) => ({ default: m.AnatomyView })));
const AnalyticsView = lazy(() => import('./features/analytics/AnalyticsView').then((m) => ({ default: m.AnalyticsView })));
const CalculatorsView = lazy(() => import('./features/calculators/CalculatorsView').then((m) => ({ default: m.CalculatorsView })));
const CoachingView = lazy(() => import('./features/coaching/CoachingView').then((m) => ({ default: m.CoachingView })));
const DashboardView = lazy(() => import('./features/dashboard/DashboardView').then((m) => ({ default: m.DashboardView })));
const ExercisesView = lazy(() => import('./features/exercises/ExercisesView').then((m) => ({ default: m.ExercisesView })));
const ProgramsView = lazy(() => import('./features/programs/ProgramsView').then((m) => ({ default: m.ProgramsView })));
const SettingsView = lazy(() => import('./features/settings/SettingsView').then((m) => ({ default: m.SettingsView })));
const LiveWorkoutView = lazy(() => import('./features/workouts/LiveWorkoutView').then((m) => ({ default: m.LiveWorkoutView })));

const NAV_ITEMS: { id: AppTab; label: string; icon: React.ComponentType<{ className?: string }> }[] = [
  { id: 'dashboard', label: 'Özet', icon: Home },
  { id: 'anatomy', label: 'Kas Haritası', icon: Activity },
  { id: 'exercises', label: 'Hareketler', icon: Dumbbell },
  { id: 'programs', label: 'Programlar', icon: ClipboardList },
  { id: 'workout', label: 'Canlı Seans', icon: PlayCircle },
  { id: 'calculators', label: 'Hesaplayıcılar', icon: Calculator },
  { id: 'coaching', label: 'Koçluk', icon: Users },
  { id: 'analytics', label: 'Analitik', icon: BarChart3 },
  { id: 'settings', label: 'Ayarlar', icon: Settings },
];

export const App: React.FC = () => {
  const { activeTab, setActiveTab, activeWorkout } = useAppStore();

  const renderContent = () => {
    switch (activeTab) {
      case 'anatomy':
        return <AnatomyView />;
      case 'exercises':
        return <ExercisesView />;
      case 'programs':
        return <ProgramsView />;
      case 'workout':
        return <LiveWorkoutView />;
      case 'calculators':
        return <CalculatorsView />;
      case 'coaching':
        return <CoachingView />;
      case 'analytics':
        return <AnalyticsView />;
      case 'settings':
        return <SettingsView />;
      default:
        return <DashboardView />;
    }
  };

  return (
    <div className="min-h-screen bg-zinc-950 text-zinc-100">
      {/* Masaüstü Sol Menü */}
      <aside className="fixed inset-y-0 left-0 z-30 hidden w-60 flex-col border-r border-zinc-800/80 bg-zinc-950/95 px-3 py-5 lg:flex">
        <div className="flex items-center gap-2.5 px-3">
          <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-amber-500 text-zinc-950 font-black">
            FF
          </div>
          <div>
            <div className="text-sm font-extrabold tracking-tight text-white">FocusFlow Fit</div>
            <div className="text-[10px] text-zinc-500">Bilimsel Antrenman & Koçluk</div>
          </div>
        </div>

        <nav className="mt-7 flex-1 space-y-1">
          {NAV_ITEMS.map(({ id, label, icon: Icon }) => {
            const active = activeTab === id;
            const showDot = id === 'workout' && Boolean(activeWorkout);
            return (
              <button
                key={id}
                onClick={() => setActiveTab(id)}
                className={`flex w-full items-center justify-between rounded-xl px-3 py-2.5 text-sm font-medium transition ${
                  active
                    ? 'bg-amber-500/15 text-amber-300'
                    : 'text-zinc-400 hover:bg-zinc-900 hover:text-zinc-100'
                }`}
              >
                <span className="flex items-center gap-2.5">
                  <Icon className="h-4 w-4" />
                  {label}
                </span>
                {showDot && <span className="h-2 w-2 rounded-full bg-emerald-400 animate-pulse" />}
              </button>
            );
          })}
        </nav>

        <div className="rounded-xl border border-zinc-800 bg-zinc-900/60 p-3 text-[11px] text-zinc-400">
          Offline-First + Supabase Ready
        </div>
      </aside>

      {/* Mobil Üst Başlık */}
      <header className="sticky top-0 z-20 flex items-center justify-between border-b border-zinc-800 bg-zinc-950/90 px-4 py-3 backdrop-blur-md lg:hidden">
        <div className="flex items-center gap-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-amber-500 text-xs font-black text-zinc-950">
            FF
          </div>
          <span className="text-sm font-bold text-white">FocusFlow Fit</span>
        </div>
        <button
          onClick={() => setActiveTab('settings')}
          className="rounded-lg border border-zinc-800 p-1.5 text-zinc-300"
          aria-label="Ayarlar"
        >
          <Settings className="h-4 w-4" />
        </button>
      </header>

      {/* Ana İçerik */}
      <main className="mx-auto max-w-7xl px-4 pb-24 pt-6 sm:px-6 lg:pl-[264px] lg:pb-12">
        <Suspense fallback={<div className="rounded-2xl border border-zinc-800 bg-zinc-900/60 p-6 text-sm text-zinc-400">Ekran yükleniyor…</div>}>
          {renderContent()}
        </Suspense>
      </main>

      {/* Mobil Alt Gezinme Çubuğu */}
      <nav className="fixed inset-x-0 bottom-0 z-30 flex items-center justify-around border-t border-zinc-800 bg-zinc-950/95 px-2 py-2 backdrop-blur-md lg:hidden">
        {NAV_ITEMS.slice(0, 5).map(({ id, label, icon: Icon }) => {
          const active = activeTab === id;
          return (
            <button
              key={id}
              onClick={() => setActiveTab(id)}
              className={`flex flex-col items-center gap-0.5 rounded-lg px-2 py-1 text-[10px] font-medium ${
                active ? 'text-amber-400' : 'text-zinc-500'
              }`}
            >
              <Icon className="h-4 w-4" />
              <span>{label}</span>
            </button>
          );
        })}
        <button
          onClick={() => setActiveTab('coaching')}
          className={`flex flex-col items-center gap-0.5 rounded-lg px-2 py-1 text-[10px] font-medium ${
            activeTab === 'coaching' ? 'text-amber-400' : 'text-zinc-500'
          }`}
        >
          <Users className="h-4 w-4" />
          <span>Koçluk</span>
        </button>
      </nav>
    </div>
  );
};

export default App;
