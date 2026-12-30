import React, { useMemo } from 'react';
import {
  Area,
  AreaChart,
  Bar,
  BarChart,
  CartesianGrid,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from 'recharts';
import { Activity, Calendar, Flame, TrendingUp } from 'lucide-react';
import { MUSCLE_GROUPS } from '../../data/muscles';
import {
  calculateSessionVolume,
  computeMuscleFatigue,
  weightFromKg,
} from '../../lib/calculations';
import { getAllExercises, useAppStore } from '../../store/useAppStore';
import { MuscleRegionId } from '../../types/fitness';

export const AnalyticsView: React.FC = () => {
  const { sessions, checkIns, customExercises, externalExercises, unit } = useAppStore();

  const allExercises = useMemo(
    () => getAllExercises({ customExercises, externalExercises }),
    [customExercises, externalExercises],
  );

  const volumeChartData = useMemo(() => {
    return [...sessions]
      .sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime())
      .map((s) => ({
        date: new Date(s.date).toLocaleDateString('tr-TR', { day: '2-digit', month: 'short' }),
        tonaj: Math.round(weightFromKg(calculateSessionVolume(s), unit)),
        sure: s.durationMinutes,
        ad: s.dayName,
      }));
  }, [sessions, unit]);

  const weightChartData = useMemo(() => {
    return [...checkIns]
      .sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime())
      .map((c) => ({
        date: new Date(c.date).toLocaleDateString('tr-TR', { day: '2-digit', month: 'short' }),
        kilo: Math.round(weightFromKg(c.weightKg, unit) * 10) / 10,
        bel: c.waistCm ?? null,
      }));
  }, [checkIns, unit]);

  const weeklyMuscleData = useMemo(() => {
    const primaryMap: Record<string, MuscleRegionId[]> = {};
    const secondaryMap: Record<string, MuscleRegionId[]> = {};
    allExercises.forEach((ex) => {
      primaryMap[ex.id] = ex.primaryMuscles;
      secondaryMap[ex.id] = ex.secondaryMuscles;
    });
    const fatigue = computeMuscleFatigue(sessions, primaryMap, secondaryMap);
    return MUSCLE_GROUPS.map((m) => ({
      kas: m.nameTr.split(' ')[0],
      set: fatigue[m.id]?.sets7d ?? 0,
      hedef: m.recommendedWeeklySets.mev,
    })).filter((item) => item.set > 0 || ['Göğüs', 'Sırt', 'Ön', 'Omuz'].includes(item.kas));
  }, [sessions, allExercises]);

  const totalVolumeAll = sessions.reduce((sum, s) => sum + calculateSessionVolume(s), 0);
  const avgDuration = sessions.length
    ? Math.round(sessions.reduce((sum, s) => sum + s.durationMinutes, 0) / sessions.length)
    : 0;

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-white">
          İlerleme Analitiği & Geçmiş
        </h1>
        <p className="mt-1 text-sm text-zinc-400">
          Antrenman tonajı, haftalık kas başına set dağılımı ve vücut ağırlığı trendleri.
        </p>
      </div>

      {/* KPI Kartları */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
          <div className="flex items-center justify-between text-xs text-zinc-400">
            Toplam Seans <Calendar className="h-4 w-4 text-amber-400" />
          </div>
          <div className="mt-2 text-2xl font-extrabold text-white">{sessions.length}</div>
        </div>
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
          <div className="flex items-center justify-between text-xs text-zinc-400">
            Toplam Tonaj <Flame className="h-4 w-4 text-orange-400" />
          </div>
          <div className="mt-2 text-2xl font-extrabold text-white">
            {Math.round(weightFromKg(totalVolumeAll, unit)).toLocaleString('tr-TR')} {unit}
          </div>
        </div>
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
          <div className="flex items-center justify-between text-xs text-zinc-400">
            Ort. Süre <Activity className="h-4 w-4 text-emerald-400" />
          </div>
          <div className="mt-2 text-2xl font-extrabold text-white">{avgDuration} dk</div>
        </div>
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
          <div className="flex items-center justify-between text-xs text-zinc-400">
            Son Ağırlık <TrendingUp className="h-4 w-4 text-sky-400" />
          </div>
          <div className="mt-2 text-2xl font-extrabold text-white">
            {checkIns.length ? weightFromKg(checkIns[checkIns.length - 1].weightKg, unit).toFixed(1) : '—'} {unit}
          </div>
        </div>
      </div>

      {/* Grafikler */}
      <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <h2 className="text-sm font-semibold text-white">Seans Bazlı Toplam Tonaj ({unit})</h2>
          <div className="mt-4 h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={volumeChartData}>
                <defs>
                  <linearGradient id="tonajGrad" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#f59e0b" stopOpacity={0.35} />
                    <stop offset="95%" stopColor="#f59e0b" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#27272a" />
                <XAxis dataKey="date" stroke="#71717a" fontSize={11} />
                <YAxis stroke="#71717a" fontSize={11} />
                <Tooltip
                  contentStyle={{
                    backgroundColor: '#18181b',
                    border: '1px solid #3f3f46',
                    borderRadius: 10,
                    fontSize: 12,
                  }}
                />
                <Area
                  type="monotone"
                  dataKey="tonaj"
                  name="Tonaj"
                  stroke="#f59e0b"
                  strokeWidth={2}
                  fill="url(#tonajGrad)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <h2 className="text-sm font-semibold text-white">Vücut Ağırlığı Trendi ({unit})</h2>
          <div className="mt-4 h-64 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <AreaChart data={weightChartData}>
                <defs>
                  <linearGradient id="kiloGrad" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#10b981" stopOpacity={0.35} />
                    <stop offset="95%" stopColor="#10b981" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#27272a" />
                <XAxis dataKey="date" stroke="#71717a" fontSize={11} />
                <YAxis stroke="#71717a" domain={['dataMin - 1', 'dataMax + 1']} fontSize={11} />
                <Tooltip
                  contentStyle={{
                    backgroundColor: '#18181b',
                    border: '1px solid #3f3f46',
                    borderRadius: 10,
                    fontSize: 12,
                  }}
                />
                <Area
                  type="monotone"
                  dataKey="kilo"
                  name="Kilo"
                  stroke="#10b981"
                  strokeWidth={2}
                  fill="url(#kiloGrad)"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>

      {/* Kas Grubu Haftalık Set Hacmi */}
      <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
        <h2 className="text-sm font-semibold text-white">Son 7 Gün Kas Bazlı Set Sayısı</h2>
        <div className="mt-4 h-64 w-full">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={weeklyMuscleData}>
              <CartesianGrid strokeDasharray="3 3" stroke="#27272a" />
              <XAxis dataKey="kas" stroke="#71717a" fontSize={11} />
              <YAxis stroke="#71717a" fontSize={11} />
              <Tooltip
                contentStyle={{
                  backgroundColor: '#18181b',
                  border: '1px solid #3f3f46',
                  borderRadius: 10,
                  fontSize: 12,
                }}
              />
              <Bar dataKey="set" name="Yapılan Set" fill="#f59e0b" radius={[6, 6, 0, 0]} />
              <Bar dataKey="hedef" name="Min. Etkin (MEV)" fill="#3f3f46" radius={[6, 6, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </div>
      </div>

      {/* Geçmiş Seanslar */}
      <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
        <h2 className="text-sm font-semibold text-white">Son Antrenmanlar</h2>
        <div className="mt-3 space-y-2.5">
          {sessions.slice(0, 10).map((s) => (
            <div
              key={s.id}
              className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-zinc-800 bg-zinc-950/60 p-3.5 text-xs"
            >
              <div>
                <div className="font-semibold text-white">
                  {s.programName ? `${s.programName} — ` : ''}
                  {s.dayName}
                </div>
                <div className="mt-0.5 text-zinc-400">
                  {new Date(s.date).toLocaleDateString('tr-TR')} • {s.durationMinutes} dk •{' '}
                  {s.exercises.length} hareket
                </div>
              </div>
              <div className="text-right">
                <div className="font-bold text-amber-300">
                  {Math.round(weightFromKg(calculateSessionVolume(s), unit)).toLocaleString('tr-TR')} {unit}
                </div>
                <div className="text-[10px] text-zinc-500">Toplam Tonaj</div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
