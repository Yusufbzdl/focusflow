import React, { useMemo, useState } from 'react';
import { Activity, ArrowRight, Flame, ShieldCheck } from 'lucide-react';
import { MUSCLE_GROUPS, MUSCLE_MAP } from '../../data/muscles';
import { computeMuscleFatigue } from '../../lib/calculations';
import { EQUIPMENT_LABELS, LEVEL_LABELS } from '../../lib/exerciseLabels';
import { getAllExercises, useAppStore } from '../../store/useAppStore';
import { MuscleRegionId } from '../../types/fitness';

function getFatigueColor(fatiguePct: number, isSelected: boolean, heatmapMode: boolean): string {
  if (isSelected) return '#f59e0b';
  if (!heatmapMode) return '#3f3f46';
  if (fatiguePct >= 70) return '#ef4444';
  if (fatiguePct >= 35) return '#f97316';
  if (fatiguePct > 0) return '#eab308';
  return '#10b981';
}

export const AnatomyView: React.FC = () => {
  const {
    selectedMuscle,
    setSelectedMuscle,
    sessions,
    customExercises,
    externalExercises,
    setActiveTab,
    startWorkout,
  } = useAppStore();

  const [viewMode, setViewMode] = useState<'both' | 'front' | 'back'>('both');
  const [heatmapMode, setHeatmapMode] = useState<boolean>(true);
  const [envFilter, setEnvFilter] = useState<'all' | 'gym' | 'home'>('all');

  const allExercises = useMemo(
    () => getAllExercises({ customExercises, externalExercises }),
    [customExercises, externalExercises],
  );

  const fatigueMap = useMemo(() => {
    const primaryMap: Record<string, MuscleRegionId[]> = {};
    const secondaryMap: Record<string, MuscleRegionId[]> = {};
    allExercises.forEach((ex) => {
      primaryMap[ex.id] = ex.primaryMuscles;
      secondaryMap[ex.id] = ex.secondaryMuscles;
    });
    return computeMuscleFatigue(sessions, primaryMap, secondaryMap);
  }, [sessions, allExercises]);

  const activeMuscleId: MuscleRegionId = selectedMuscle ?? 'chest';
  const activeMuscle = MUSCLE_MAP[activeMuscleId];
  const activeFatigue = fatigueMap[activeMuscleId];

  const recommendedExercises = useMemo(() => {
    return allExercises
      .filter((ex) => {
        const matchesMuscle =
          ex.primaryMuscles.includes(activeMuscleId) || ex.secondaryMuscles.includes(activeMuscleId);
        const matchesEnv =
          envFilter === 'all' || ex.environment === 'both' || ex.environment === envFilter;
        return matchesMuscle && matchesEnv;
      })
      .sort((a, b) => {
        const aPrim = a.primaryMuscles.includes(activeMuscleId) ? 0 : 1;
        const bPrim = b.primaryMuscles.includes(activeMuscleId) ? 0 : 1;
        return aPrim - bPrim;
      });
  }, [allExercises, activeMuscleId, envFilter]);

  const fillFor = (id: MuscleRegionId) =>
    getFatigueColor(fatigueMap[id]?.fatiguePct ?? 0, activeMuscleId === id, heatmapMode);

  const interactiveProps = (id: MuscleRegionId) => ({
    onClick: () => setSelectedMuscle(id),
    className: 'cursor-pointer transition-all duration-200 hover:opacity-90 stroke-zinc-950/90',
    strokeWidth: activeMuscleId === id ? 2.5 : 1.2,
    fill: fillFor(id),
  });

  const startSingleMuscleWorkout = () => {
    const top = recommendedExercises.slice(0, 4);
    if (top.length === 0) return;
    startWorkout({
      programName: `${activeMuscle.nameTr} Odaklı Seans`,
      dayName: 'Hızlı Başlat',
      startedAt: new Date().toISOString(),
      exercises: top.map((ex) => ({
        exerciseId: ex.id,
        exerciseName: ex.nameTr,
        sets: [
          { id: `${ex.id}-1`, weightKg: 0, reps: 10, completed: false },
          { id: `${ex.id}-2`, weightKg: 0, reps: 10, completed: false },
          { id: `${ex.id}-3`, weightKg: 0, reps: 10, completed: false },
        ],
      })),
    });
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-white">
            İnteraktif Kas Haritası & Anatomi Atlası
          </h1>
          <p className="mt-1 text-sm text-zinc-400">
            Vücut üzerindeki herhangi bir kas grubuna tıklayarak alt kas anatomisini, toparlanma durumunu ve en etkili hareketleri görün.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <div className="flex rounded-lg border border-zinc-800 bg-zinc-900 p-1">
            {(
              [
                ['both', 'Ön + Arka'],
                ['front', 'Ön'],
                ['back', 'Arka'],
              ] as const
            ).map(([val, label]) => (
              <button
                key={val}
                onClick={() => setViewMode(val)}
                className={`rounded-md px-3 py-1.5 text-xs font-medium transition ${
                  viewMode === val
                    ? 'bg-amber-500 text-zinc-950'
                    : 'text-zinc-400 hover:text-zinc-200'
                }`}
              >
                {label}
              </button>
            ))}
          </div>

          <button
            onClick={() => setHeatmapMode((v) => !v)}
            className={`inline-flex items-center gap-1.5 rounded-lg border px-3 py-2 text-xs font-medium transition ${
              heatmapMode
                ? 'border-amber-500/40 bg-amber-500/10 text-amber-300'
                : 'border-zinc-800 bg-zinc-900 text-zinc-400 hover:text-zinc-200'
            }`}
          >
            <Flame className="h-3.5 w-3.5" />
            Toparlanma Isı Haritası
          </button>
        </div>
      </div>

      {/* Toparlanma ölçeği */}
      {heatmapMode && (
        <div className="flex flex-wrap items-center gap-4 rounded-xl border border-zinc-800 bg-zinc-900/60 px-4 py-2.5 text-xs text-zinc-300">
          <span className="font-medium text-zinc-400">Isı Haritası:</span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-emerald-500" /> Tam Dinlenmiş
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-yellow-500" /> Hafif Yüklü
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-orange-500" /> Toparlanıyor
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-red-500" /> Yüksek Yorgunluk
          </span>
          <span className="inline-flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-full bg-amber-500" /> Seçili Bölge
          </span>
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
        {/* SVG Harita Paneli */}
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/70 p-5 lg:col-span-6">
          <div className="flex flex-col items-center justify-around gap-6 sm:flex-row">
            {(viewMode === 'both' || viewMode === 'front') && (
              <div className="flex flex-col items-center">
                <span className="mb-2 text-xs font-semibold uppercase tracking-wider text-zinc-400">
                  Ön Görünüm (Anterior)
                </span>
                <svg viewBox="0 0 220 440" className="h-[380px] w-auto select-none">
                  {/* Baş */}
                  <ellipse cx="110" cy="34" rx="20" ry="25" {...interactiveProps('head_neck')} />
                  {/* Boyun */}
                  <rect x="100" y="56" width="20" height="22" rx="6" {...interactiveProps('head_neck')} />
                  {/* Trapez üst */}
                  <path d="M84,78 L100,72 L120,72 L136,78 L126,90 L94,90 Z" {...interactiveProps('upper_back')} />
                  {/* Omuzlar */}
                  <ellipse cx="68" cy="100" rx="18" ry="20" {...interactiveProps('shoulders')} />
                  <ellipse cx="152" cy="100" rx="18" ry="20" {...interactiveProps('shoulders')} />
                  {/* Göğüs */}
                  <path d="M78,92 L109,92 L109,136 L78,130 Q74,110 78,92 Z" {...interactiveProps('chest')} />
                  <path d="M142,92 L111,92 L111,136 L142,130 Q146,110 142,92 Z" {...interactiveProps('chest')} />
                  {/* Biceps */}
                  <ellipse cx="56" cy="144" rx="11" ry="26" {...interactiveProps('biceps')} />
                  <ellipse cx="164" cy="144" rx="11" ry="26" {...interactiveProps('biceps')} />
                  {/* Ön kol */}
                  <path d="M46,172 L62,172 L54,230 L40,228 Z" {...interactiveProps('forearms')} />
                  <path d="M158,172 L174,172 L180,228 L166,230 Z" {...interactiveProps('forearms')} />
                  {/* Karın / Core */}
                  <rect x="86" y="138" width="48" height="78" rx="12" {...interactiveProps('core')} />
                  {/* Oblik kenarlar */}
                  <path d="M76,136 L86,142 L86,210 L74,200 Z" {...interactiveProps('core')} />
                  <path d="M144,136 L134,142 L134,210 L146,200 Z" {...interactiveProps('core')} />
                  {/* Ön Uyluk (Quads) */}
                  <path d="M74,224 L106,224 L103,322 L76,320 Z" {...interactiveProps('quadriceps')} />
                  <path d="M114,224 L146,224 L144,320 L117,322 Z" {...interactiveProps('quadriceps')} />
                  {/* İç Uyluk (Adductors) */}
                  <path d="M106,224 L110,224 L108,292 L103,292 Z" {...interactiveProps('adductors')} />
                  <path d="M110,224 L114,224 L117,292 L112,292 Z" {...interactiveProps('adductors')} />
                  {/* Alt Bacak Ön (Tibialis/Calves) */}
                  <path d="M78,330 L102,330 L96,412 L82,412 Z" {...interactiveProps('calves')} />
                  <path d="M118,330 L142,330 L138,412 L124,412 Z" {...interactiveProps('calves')} />
                  {/* Ayaklar */}
                  <ellipse cx="89" cy="422" rx="11" ry="7" {...interactiveProps('calves')} />
                  <ellipse cx="131" cy="422" rx="11" ry="7" {...interactiveProps('calves')} />
                </svg>
              </div>
            )}

            {(viewMode === 'both' || viewMode === 'back') && (
              <div className="flex flex-col items-center">
                <span className="mb-2 text-xs font-semibold uppercase tracking-wider text-zinc-400">
                  Arka Görünüm (Posterior)
                </span>
                <svg viewBox="0 0 220 440" className="h-[380px] w-auto select-none">
                  {/* Baş & Boyun */}
                  <ellipse cx="110" cy="34" rx="20" ry="25" {...interactiveProps('head_neck')} />
                  <rect x="100" y="56" width="20" height="22" rx="6" {...interactiveProps('head_neck')} />
                  {/* Üst Sırt & Trapez */}
                  <path d="M78,80 L110,70 L142,80 L128,128 L92,128 Z" {...interactiveProps('upper_back')} />
                  {/* Omuz Arka */}
                  <ellipse cx="66" cy="100" rx="17" ry="18" {...interactiveProps('shoulders')} />
                  <ellipse cx="154" cy="100" rx="17" ry="18" {...interactiveProps('shoulders')} />
                  {/* Rotator Cuff */}
                  <ellipse cx="80" cy="112" rx="10" ry="10" {...interactiveProps('rotator_cuff')} />
                  <ellipse cx="140" cy="112" rx="10" ry="10" {...interactiveProps('rotator_cuff')} />
                  {/* Sırt / Kanat (Lats) */}
                  <path d="M74,116 L96,128 L104,180 L76,170 Z" {...interactiveProps('back')} />
                  <path d="M146,116 L124,128 L116,180 L144,170 Z" {...interactiveProps('back')} />
                  {/* Triceps */}
                  <ellipse cx="55" cy="144" rx="11" ry="27" {...interactiveProps('triceps')} />
                  <ellipse cx="165" cy="144" rx="11" ry="27" {...interactiveProps('triceps')} />
                  {/* Ön kol */}
                  <path d="M46,174 L62,174 L54,230 L40,228 Z" {...interactiveProps('forearms')} />
                  <path d="M158,174 L174,174 L180,228 L166,230 Z" {...interactiveProps('forearms')} />
                  {/* Bel / Erector Spinae */}
                  <rect x="94" y="136" width="32" height="58" rx="8" {...interactiveProps('lower_back')} />
                  {/* Kalça (Glutes) */}
                  <ellipse cx="92" cy="214" rx="20" ry="24" {...interactiveProps('glutes')} />
                  <ellipse cx="128" cy="214" rx="20" ry="24" {...interactiveProps('glutes')} />
                  {/* Arka Uyluk (Hamstrings) */}
                  <path d="M74,242 L106,242 L103,322 L76,320 Z" {...interactiveProps('hamstrings')} />
                  <path d="M114,242 L146,242 L144,320 L117,322 Z" {...interactiveProps('hamstrings')} />
                  {/* Baldır (Calves) */}
                  <ellipse cx="90" cy="364" rx="13" ry="30" {...interactiveProps('calves')} />
                  <ellipse cx="130" cy="364" rx="13" ry="30" {...interactiveProps('calves')} />
                  <rect x="85" y="390" width="10" height="28" rx="4" {...interactiveProps('calves')} />
                  <rect x="125" y="390" width="10" height="28" rx="4" {...interactiveProps('calves')} />
                </svg>
              </div>
            )}
          </div>

          {/* Hızlı kas seçimi çipleri */}
          <div className="mt-5 border-t border-zinc-800 pt-4">
            <div className="mb-2 text-xs font-medium text-zinc-400">Tüm İskelet Kas Bölgeleri ({MUSCLE_GROUPS.length})</div>
            <div className="flex flex-wrap gap-1.5">
              {MUSCLE_GROUPS.map((m) => (
                <button
                  key={m.id}
                  onClick={() => setSelectedMuscle(m.id)}
                  className={`rounded-full px-2.5 py-1 text-xs font-medium transition ${
                    activeMuscleId === m.id
                      ? 'bg-amber-500 text-zinc-950'
                      : 'bg-zinc-800 text-zinc-300 hover:bg-zinc-700'
                  }`}
                >
                  {m.nameTr}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Seçili Kas Detay & Önerilen Hareketler */}
        <div className="space-y-4 lg:col-span-6">
          <div className="rounded-2xl border border-zinc-800 bg-zinc-900/80 p-5">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex items-center gap-2">
                  <span className="rounded-md bg-amber-500/15 px-2 py-0.5 text-xs font-medium text-amber-300">
                    {activeMuscle.categoryTr}
                  </span>
                  <span className="text-xs italic text-zinc-400">{activeMuscle.latinName}</span>
                </div>
                <h2 className="mt-2 text-2xl font-bold text-white">{activeMuscle.nameTr}</h2>
              </div>
              <button
                onClick={startSingleMuscleWorkout}
                className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-3.5 py-2 text-xs font-semibold text-zinc-950 transition hover:bg-amber-400"
              >
                Bu Kasla Antrenman Başlat
                <ArrowRight className="h-3.5 w-3.5" />
              </button>
            </div>

            <p className="mt-3 text-sm leading-relaxed text-zinc-300">{activeMuscle.descriptionTr}</p>

            {/* İstatistik Kartları */}
            <div className="mt-4 grid grid-cols-3 gap-3">
              <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
                <div className="text-[11px] text-zinc-400">Haftalık İdeal Set</div>
                <div className="mt-1 text-base font-bold text-white">
                  {activeMuscle.recommendedWeeklySets.mav} set
                </div>
                <div className="text-[10px] text-zinc-500">
                  MEV {activeMuscle.recommendedWeeklySets.mev} • MRV {activeMuscle.recommendedWeeklySets.mrv}
                </div>
              </div>
              <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
                <div className="text-[11px] text-zinc-400">Son 7 Gün</div>
                <div className="mt-1 text-base font-bold text-white">
                  {activeFatigue.sets7d} set
                </div>
                <div className="text-[10px] text-zinc-500">Toparlanma: ~{activeMuscle.recoveryHours}s</div>
              </div>
              <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
                <div className="text-[11px] text-zinc-400">Durum</div>
                <div className="mt-1 text-sm font-bold text-amber-300">
                  {activeFatigue.statusTr}
                </div>
                <div className="text-[10px] text-zinc-500">Yük: %{activeFatigue.fatiguePct}</div>
              </div>
            </div>

            {/* Alt kas başları */}
            <div className="mt-4">
              <h3 className="text-xs font-semibold uppercase tracking-wider text-zinc-400">
                Alt Kas Grupları & Anatomik Görevler
              </h3>
              <div className="mt-2 grid grid-cols-1 gap-2 sm:grid-cols-2">
                {activeMuscle.subGroups.map((sub) => (
                  <div
                    key={sub.id}
                    className="rounded-lg border border-zinc-800/80 bg-zinc-950/50 px-3 py-2"
                  >
                    <div className="text-xs font-semibold text-zinc-100">{sub.nameTr}</div>
                    <div className="text-[11px] italic text-zinc-500">{sub.latinName}</div>
                    <div className="mt-0.5 text-[11px] text-zinc-400">{sub.functionTr}</div>
                  </div>
                ))}
              </div>
            </div>

            <div className="mt-4 flex items-start gap-2 rounded-xl border border-emerald-500/20 bg-emerald-500/5 p-3 text-xs text-emerald-200">
              <ShieldCheck className="mt-0.5 h-4 w-4 shrink-0 text-emerald-400" />
              <span>
                <strong>Koç İpucu:</strong> {activeMuscle.keyTipTr}
              </span>
            </div>
          </div>

          {/* Önerilen Hareketler */}
          <div className="rounded-2xl border border-zinc-800 bg-zinc-900/80 p-5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Activity className="h-4 w-4 text-amber-400" />
                <h3 className="text-sm font-semibold text-white">
                  Önerilen Hareketler ({recommendedExercises.length})
                </h3>
              </div>
              <div className="flex gap-1 rounded-lg border border-zinc-800 bg-zinc-950 p-0.5 text-xs">
                {(
                  [
                    ['all', 'Tümü'],
                    ['gym', 'Salon'],
                    ['home', 'Ev'],
                  ] as const
                ).map(([v, label]) => (
                  <button
                    key={v}
                    onClick={() => setEnvFilter(v)}
                    className={`rounded-md px-2.5 py-1 transition ${
                      envFilter === v ? 'bg-zinc-800 text-white' : 'text-zinc-400 hover:text-zinc-200'
                    }`}
                  >
                    {label}
                  </button>
                ))}
              </div>
            </div>

            <div className="mt-3 max-h-[340px] space-y-2 overflow-y-auto pr-1">
              {recommendedExercises.slice(0, 12).map((ex) => {
                const isPrimary = ex.primaryMuscles.includes(activeMuscleId);
                return (
                  <div
                    key={ex.id}
                    className="flex items-center justify-between gap-3 rounded-xl border border-zinc-800/80 bg-zinc-950/60 p-3 hover:border-amber-500/40"
                  >
                    <div>
                      <div className="flex items-center gap-2">
                        <span className="text-sm font-semibold text-white">{ex.nameTr}</span>
                        <span
                          className={`rounded px-1.5 py-0.5 text-[10px] font-medium ${
                            isPrimary
                              ? 'bg-amber-500/15 text-amber-300'
                              : 'bg-zinc-800 text-zinc-400'
                          }`}
                        >
                          {isPrimary ? 'Birincil' : 'İkincil'}
                        </span>
                      </div>
                      <div className="mt-1 text-xs text-zinc-400">
                        {EQUIPMENT_LABELS[ex.equipment]} • {LEVEL_LABELS[ex.level]}
                      </div>
                    </div>
                    <button
                      onClick={() => setActiveTab('exercises')}
                      className="rounded-lg border border-zinc-700 px-2.5 py-1.5 text-xs text-zinc-300 hover:border-amber-500/50 hover:text-amber-300"
                    >
                      İncele
                    </button>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
