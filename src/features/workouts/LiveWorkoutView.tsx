import React, { useEffect, useState } from 'react';
import {
  Check,
  Clock,
  Dumbbell,
  Play,
  Plus,
  RotateCcw,
  Save,
  Trash2,
  Trophy,
} from 'lucide-react';
import { calculatePlates, estimate1RMEpley, weightFromKg, weightToKg } from '../../lib/calculations';
import { useAppStore } from '../../store/useAppStore';

export const LiveWorkoutView: React.FC = () => {
  const {
    activeWorkout,
    updateActiveWorkout,
    finishWorkout,
    cancelWorkout,
    setActiveTab,
    unit,
  } = useAppStore();

  const [restSeconds, setRestSeconds] = useState(0);
  const [restRunning, setRestRunning] = useState(false);
  const [notes, setNotes] = useState('');
  const [plateWeight, setPlateWeight] = useState(100);

  useEffect(() => {
    if (!restRunning || restSeconds <= 0) return;
    const t = window.setInterval(() => {
      setRestSeconds((prev) => {
        if (prev <= 1) {
          setRestRunning(false);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
    return () => window.clearInterval(t);
  }, [restRunning, restSeconds]);

  if (!activeWorkout) {
    return (
      <div className="flex min-h-[55vh] flex-col items-center justify-center rounded-2xl border border-dashed border-zinc-800 bg-zinc-900/40 p-10 text-center">
        <Dumbbell className="h-12 w-12 text-amber-500/60" />
        <h2 className="mt-4 text-xl font-bold text-white">Aktif Antrenman Yok</h2>
        <p className="mt-2 max-w-md text-sm text-zinc-400">
          Hazır bilimsel programlardan birini seçerek veya İnteraktif Kas Haritasından hedef bölgeye göre hızlı antrenman başlatarak setlerinizi canlı kaydedebilirsiniz.
        </p>
        <div className="mt-5 flex flex-wrap justify-center gap-3">
          <button
            onClick={() => setActiveTab('programs')}
            className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-4 py-2.5 text-sm font-semibold text-zinc-950 hover:bg-amber-400"
          >
            <Play className="h-4 w-4 fill-current" />
            Program Seç ve Başla
          </button>
          <button
            onClick={() => setActiveTab('anatomy')}
            className="rounded-lg border border-zinc-700 px-4 py-2.5 text-sm font-medium text-zinc-200 hover:bg-zinc-800"
          >
            Kas Haritasına Git
          </button>
        </div>
      </div>
    );
  }

  const totalVolume = activeWorkout.exercises.reduce(
    (sum, ex) =>
      sum +
      ex.sets
        .filter((s) => s.completed && !s.isWarmup)
        .reduce((sSum, s) => sSum + s.weightKg * s.reps, 0),
    0,
  );
  const completedCount = activeWorkout.exercises.reduce(
    (sum, ex) => sum + ex.sets.filter((s) => s.completed && !s.isWarmup).length,
    0,
  );
  const totalSets = activeWorkout.exercises.reduce((sum, ex) => sum + ex.sets.length, 0);

  const plates = calculatePlates(weightToKg(plateWeight, unit));

  const updateSet = (
    exIdx: number,
    setIdx: number,
    patch: { weightKg?: number; reps?: number; rir?: number; completed?: boolean },
  ) => {
    const next = activeWorkout.exercises.map((ex, i) => {
      if (i !== exIdx) return ex;
      return {
        ...ex,
        sets: ex.sets.map((s, j) => (j === setIdx ? { ...s, ...patch } : s)),
      };
    });
    updateActiveWorkout(next);
    if (patch.completed === true) {
      setRestSeconds(90);
      setRestRunning(true);
    }
  };

  const addSetRow = (exIdx: number) => {
    const next = activeWorkout.exercises.map((ex, i) => {
      if (i !== exIdx) return ex;
      const last = ex.sets[ex.sets.length - 1];
      return {
        ...ex,
        sets: [
          ...ex.sets,
          {
            id: `${ex.exerciseId}-${Date.now()}`,
            weightKg: last?.weightKg ?? 0,
            reps: last?.reps ?? 8,
            completed: false,
          },
        ],
      };
    });
    updateActiveWorkout(next);
  };

  return (
    <div className="space-y-6">
      {/* Üst Özet Çubuğu */}
      <div className="flex flex-col gap-4 rounded-2xl border border-amber-500/30 bg-zinc-900/90 p-5 md:flex-row md:items-center md:justify-between">
        <div>
          <span className="text-xs font-semibold uppercase tracking-wider text-amber-400">
            Canlı Antrenman Modu
          </span>
          <h1 className="mt-1 text-2xl font-bold text-white">
            {activeWorkout.programName} — {activeWorkout.dayName}
          </h1>
          <div className="mt-1.5 flex flex-wrap items-center gap-4 text-xs text-zinc-400">
            <span>
              Set: <strong className="text-white">{completedCount}/{totalSets}</strong>
            </span>
            <span>
              Toplam Tonaj: <strong className="text-white">{Math.round(weightFromKg(totalVolume, unit)).toLocaleString('tr-TR')} {unit}</strong>
            </span>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          {/* Dinlenme Sayacı */}
          <div className="flex items-center gap-2 rounded-xl border border-zinc-800 bg-zinc-950 px-3 py-2">
            <Clock className={`h-4 w-4 ${restRunning ? 'text-amber-400 animate-pulse' : 'text-zinc-500'}`} />
            <span className="min-w-[44px] font-mono text-sm font-bold text-white">
              {Math.floor(restSeconds / 60)}:{String(restSeconds % 60).padStart(2, '0')}
            </span>
            <button
              onClick={() => {
                setRestSeconds(90);
                setRestRunning(true);
              }}
              className="rounded bg-zinc-800 px-1.5 py-0.5 text-[10px] text-zinc-300 hover:bg-zinc-700"
            >
              90s
            </button>
            <button
              onClick={() => {
                setRestSeconds(0);
                setRestRunning(false);
              }}
              className="rounded p-0.5 text-zinc-400 hover:text-white"
              title="Sıfırla"
            >
              <RotateCcw className="h-3.5 w-3.5" />
            </button>
          </div>

          <button
            onClick={() => {
              if (window.confirm('Aktif antrenmanı iptal etmek istediğinize emin misiniz?')) {
                cancelWorkout();
              }
            }}
            className="inline-flex items-center gap-1 rounded-lg border border-red-500/30 px-3 py-2 text-xs font-medium text-red-300 hover:bg-red-500/10"
          >
            <Trash2 className="h-3.5 w-3.5" />
            İptal
          </button>

          <button
            onClick={() => finishWorkout(notes)}
            disabled={completedCount === 0}
            title={completedCount === 0 ? 'Kaydetmek için en az bir seti tamamlayın' : undefined}
            className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-500 px-4 py-2 text-xs font-semibold text-zinc-950 hover:bg-emerald-400 disabled:cursor-not-allowed disabled:opacity-50"
          >
            <Save className="h-3.5 w-3.5" />
            Antrenmanı Bitir & Kaydet
          </button>
        </div>
      </div>

      {/* Egzersiz Kartları */}
      <div className="space-y-4">
        {activeWorkout.exercises.map((ex, exIdx) => (
          <div key={`${ex.exerciseId}-${exIdx}`} className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
            <div className="flex flex-wrap items-start justify-between gap-2">
              <div>
                <h2 className="text-lg font-bold text-white">{ex.exerciseName}</h2>
                {ex.notes && <p className="mt-0.5 text-xs text-amber-300/90">{ex.notes}</p>}
              </div>
              <button
                onClick={() => addSetRow(exIdx)}
                className="inline-flex items-center gap-1 rounded-lg border border-zinc-700 px-2.5 py-1 text-xs text-zinc-200 hover:bg-zinc-800"
              >
                <Plus className="h-3.5 w-3.5" /> Set Ekle
              </button>
            </div>

            <div className="mt-4 overflow-x-auto">
              <table className="w-full min-w-[460px] text-left text-xs">
                <thead>
                  <tr className="border-b border-zinc-800 text-zinc-400">
                    <th className="py-2 pr-3 font-medium">Set</th>
                    <th className="py-2 pr-3 font-medium">Ağırlık ({unit})</th>
                    <th className="py-2 pr-3 font-medium">Tekrar</th>
                    <th className="py-2 pr-3 font-medium">RIR</th>
                    <th className="py-2 pr-3 font-medium">Tah. 1RM</th>
                    <th className="py-2 text-right font-medium">Tamam</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-zinc-800/60">
                  {ex.sets.map((s, setIdx) => {
                    const est1rm = estimate1RMEpley(s.weightKg, s.reps);
                    return (
                      <tr
                        key={s.id}
                        className={s.completed ? 'bg-emerald-500/5' : ''}
                      >
                        <td className="py-2.5 pr-3 font-semibold text-zinc-300">
                          {setIdx + 1}
                        </td>
                        <td className="py-2.5 pr-3">
                          <input
                            type="number"
                            step={unit === 'kg' ? '0.5' : '1'}
                            min="0"
                            value={weightFromKg(s.weightKg, unit)}
                            onChange={(e) =>
                              updateSet(exIdx, setIdx, {
                                weightKg: Math.max(0, weightToKg(parseFloat(e.target.value) || 0, unit)),
                              })
                            }
                            className="w-20 rounded-md border border-zinc-700 bg-zinc-950 px-2 py-1 text-xs text-white focus:border-amber-500 focus:outline-none"
                          />
                        </td>
                        <td className="py-2.5 pr-3">
                          <input
                            type="number"
                            min="0"
                            value={s.reps}
                            onChange={(e) =>
                              updateSet(exIdx, setIdx, {
                                reps: Math.max(0, parseInt(e.target.value, 10) || 0),
                              })
                            }
                            className="w-16 rounded-md border border-zinc-700 bg-zinc-950 px-2 py-1 text-xs text-white focus:border-amber-500 focus:outline-none"
                          />
                        </td>
                        <td className="py-2.5 pr-3">
                          <input
                            type="number"
                            min="0"
                            max="5"
                            value={s.rir ?? ''}
                            placeholder="1-2"
                            onChange={(e) =>
                              updateSet(exIdx, setIdx, {
                                rir: e.target.value === '' ? undefined : parseInt(e.target.value, 10),
                              })
                            }
                            className="w-14 rounded-md border border-zinc-700 bg-zinc-950 px-2 py-1 text-xs text-white focus:border-amber-500 focus:outline-none"
                          />
                        </td>
                        <td className="py-2.5 pr-3 text-zinc-400">
                          {est1rm > 0 ? (
                            <span className="inline-flex items-center gap-1 text-amber-300">
                              <Trophy className="h-3 w-3" /> {weightFromKg(est1rm, unit).toFixed(1)}
                            </span>
                          ) : (
                            '—'
                          )}
                        </td>
                        <td className="py-2.5 text-right">
                          <button
                            onClick={() =>
                              updateSet(exIdx, setIdx, { completed: !s.completed })
                            }
                            className={`inline-flex h-7 w-7 items-center justify-center rounded-lg border transition ${
                              s.completed
                                ? 'border-emerald-500 bg-emerald-500 text-zinc-950'
                                : 'border-zinc-700 bg-zinc-950 text-zinc-400 hover:border-amber-500'
                            }`}
                          >
                            <Check className="h-4 w-4" />
                          </button>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
        ))}
      </div>

      {/* Hızlı Plaka Hesaplayıcı + Antrenman Notu */}
      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
        <h3 className="text-sm font-semibold text-white">Hızlı Plaka Hesaplayıcı ({weightFromKg(20, unit).toFixed(unit === 'kg' ? 0 : 1)} {unit} Bar)</h3>
          <div className="mt-3 flex items-center gap-3">
              <input
              type="number"
              step={unit === 'kg' ? '2.5' : '5'}
              value={plateWeight}
              onChange={(e) => setPlateWeight(parseFloat(e.target.value) || 0)}
              className="w-28 rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-1.5 text-sm text-white"
            />
            <span className="text-xs text-zinc-400">
              Tek tarafa takılacak:{' '}
              <strong className="text-amber-300">
                {plates.perSide.length
                  ? plates.perSide.map((p) => `${p.count}×${weightFromKg(p.plate, unit).toLocaleString('tr-TR')} ${unit}`).join(' + ')
                  : 'Sadece boş bar'}
              </strong>
            </span>
          </div>
        </div>

        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4">
          <h3 className="text-sm font-semibold text-white">Seans Notu</h3>
          <textarea
            rows={2}
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Enerji, eklem hissi veya teknik notlar..."
            className="mt-2 w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white focus:border-amber-500 focus:outline-none"
          />
        </div>
      </div>
    </div>
  );
};
