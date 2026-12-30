import React, { useMemo, useState } from 'react';
import { Calendar, Dumbbell, Play, Plus, Trash2, X } from 'lucide-react';
import { LEVEL_LABELS } from '../../lib/exerciseLabels';
import { suggestNextTarget } from '../../lib/calculations';
import { getAllExercises, useAppStore } from '../../store/useAppStore';
import { DifficultyLevel, ProgramDay, WorkoutProgram } from '../../types/fitness';

export const ProgramsView: React.FC = () => {
  const {
    programs,
    sessions,
    customExercises,
    externalExercises,
    addProgram,
    deleteProgram,
    startWorkout,
  } = useAppStore();

  const [showBuilder, setShowBuilder] = useState(false);
  const [progName, setProgName] = useState('');
  const [progGoal, setProgGoal] = useState('Hipertrofi & Kuvvet');
  const [progLevel, setProgLevel] = useState<DifficultyLevel>('intermediate');
  const [dayName, setDayName] = useState('Gün 1');
  const [pickedIds, setPickedIds] = useState<string[]>([
    'barbell-back-squat',
    'barbell-bench-press',
    'barbell-row',
  ]);

  const allExercises = useMemo(
    () => getAllExercises({ customExercises, externalExercises }),
    [customExercises, externalExercises],
  );
  const exMap = useMemo(
    () => Object.fromEntries(allExercises.map((e) => [e.id, e])),
    [allExercises],
  );

  const getLastBest = (exerciseId: string) => {
    for (const s of sessions) {
      const found = s.exercises.find((e) => e.exerciseId === exerciseId);
      if (found) {
        const done = found.sets.filter((st) => st.completed && !st.isWarmup);
        if (done.length > 0) {
          done.sort((a, b) => b.weightKg - a.weightKg || b.reps - a.reps);
          return done[0];
        }
      }
    }
    return null;
  };

  const launchDay = (program: WorkoutProgram, day: ProgramDay) => {
    startWorkout({
      programId: program.id,
      programName: program.name,
      dayName: day.name,
      startedAt: new Date().toISOString(),
      exercises: day.exercises.map((slot) => {
        const ex = exMap[slot.exerciseId];
        const last = getLastBest(slot.exerciseId);
        const suggested = suggestNextTarget(
          last?.weightKg ?? 0,
          last?.reps ?? 0,
          slot.repRange,
        );
        return {
          exerciseId: slot.exerciseId,
          exerciseName: ex?.nameTr ?? slot.exerciseId,
          notes: `Hedef: ${slot.sets}×${slot.repRange} • Öneri: ${suggested.reasonTr}`,
          sets: Array.from({ length: slot.sets }).map((_, idx) => ({
            id: `${slot.exerciseId}-${idx}-${Date.now()}`,
            weightKg: suggested.weightKg,
            reps: suggested.reps,
            rir: slot.rir,
            completed: false,
          })),
        };
      }),
    });
  };

  const handleSaveProgram = (e: React.FormEvent) => {
    e.preventDefault();
    if (!progName.trim() || pickedIds.length === 0) return;

    const newProgram: WorkoutProgram = {
      id: `prog-${Date.now()}`,
      name: progName.trim(),
      subtitle: 'Kişisel Özel Program',
      descriptionTr: 'Kullanıcı tarafından oluşturulan özel antrenman planı.',
      level: progLevel,
      daysPerWeek: 3,
      goalTr: progGoal,
      author: 'Sen',
      isTemplate: false,
      days: [
        {
          id: `day-${Date.now()}`,
          name: dayName.trim() || 'Gün 1',
          focusTr: `${pickedIds.length} Hareket`,
          exercises: pickedIds.map((id) => ({
            exerciseId: id,
            sets: 3,
            repRange: '8-12',
            restSeconds: 90,
            rir: 1,
          })),
        },
      ],
    };

    addProgram(newProgram);
    setShowBuilder(false);
    setProgName('');
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-white">
            Antrenman Programları & Şablonlar
          </h1>
          <p className="mt-1 text-sm text-zinc-400">
            5x5, 3x5, Upper/Lower, PPL, Evde Kalistenik ve Atlet (Concurrent) şablonlarını tek tıkla başlatın veya kendi programınızı oluşturun.
          </p>
        </div>

        <button
          onClick={() => setShowBuilder(true)}
          className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-4 py-2 text-xs font-semibold text-zinc-950 transition hover:bg-amber-400"
        >
          <Plus className="h-4 w-4" />
          Yeni Program Oluştur
        </button>
      </div>

      <div className="grid grid-cols-1 gap-5 xl:grid-cols-2">
        {programs.map((program) => (
          <div
            key={program.id}
            className="flex flex-col justify-between rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5"
          >
            <div>
              <div className="flex items-start justify-between gap-3">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="rounded-md bg-amber-500/15 px-2 py-0.5 text-[11px] font-medium text-amber-300">
                      {LEVEL_LABELS[program.level]}
                    </span>
                    <span className="inline-flex items-center gap-1 text-[11px] text-zinc-400">
                      <Calendar className="h-3 w-3" /> {program.daysPerWeek} gün / hafta
                    </span>
                    <span className="text-[11px] text-zinc-500">• {program.goalTr}</span>
                  </div>
                  <h2 className="mt-2 text-xl font-bold text-white">{program.name}</h2>
                  <p className="text-xs text-zinc-400">{program.subtitle}</p>
                </div>

                {!program.isTemplate && (
                  <button
                    onClick={() => deleteProgram(program.id)}
                    className="rounded-lg p-1.5 text-zinc-500 hover:bg-red-500/10 hover:text-red-400"
                    title="Programı Sil"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                )}
              </div>

              <p className="mt-3 text-sm text-zinc-300">{program.descriptionTr}</p>

              <div className="mt-4 space-y-2.5">
                {program.days.map((day) => (
                  <div
                    key={day.id}
                    className="rounded-xl border border-zinc-800/80 bg-zinc-950/60 p-3"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div>
                        <div className="text-sm font-semibold text-white">{day.name}</div>
                        <div className="text-[11px] text-zinc-400">{day.focusTr}</div>
                      </div>
                      <button
                        onClick={() => launchDay(program, day)}
                        className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500/90 px-3 py-1.5 text-xs font-semibold text-zinc-950 transition hover:bg-amber-400"
                      >
                        <Play className="h-3 w-3 fill-current" />
                        Başlat
                      </button>
                    </div>

                    <div className="mt-2 flex flex-wrap gap-1.5">
                      {day.exercises.map((slot, i) => (
                        <span
                          key={`${slot.exerciseId}-${i}`}
                          className="inline-flex items-center gap-1 rounded bg-zinc-900 px-2 py-0.5 text-[11px] text-zinc-300"
                        >
                          <Dumbbell className="h-2.5 w-2.5 text-zinc-500" />
                          {exMap[slot.exerciseId]?.nameTr ?? slot.exerciseId}{' '}
                          <span className="text-zinc-500">
                            {slot.sets}×{slot.repRange}
                          </span>
                        </span>
                      ))}
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Yeni Program Modal */}
      {showBuilder && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
          onClick={() => setShowBuilder(false)}
        >
          <form
            onSubmit={handleSaveProgram}
            onClick={(e) => e.stopPropagation()}
            className="max-h-[90vh] w-full max-w-lg space-y-4 overflow-y-auto rounded-2xl border border-zinc-700 bg-zinc-900 p-6"
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-white">Kendi Programını Oluştur</h2>
              <button type="button" onClick={() => setShowBuilder(false)} className="text-zinc-400 hover:text-white">
                <X className="h-5 w-5" />
              </button>
            </div>

            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Program Adı</label>
                <input
                  required
                  value={progName}
                  onChange={(e) => setProgName(e.target.value)}
                  placeholder="Örn: Yaz Hipertrofi Blok"
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-sm text-white focus:border-amber-500 focus:outline-none"
                />
              </div>
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Gün Adı</label>
                <input
                  value={dayName}
                  onChange={(e) => setDayName(e.target.value)}
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-sm text-white focus:border-amber-500 focus:outline-none"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Hedef</label>
                <input
                  value={progGoal}
                  onChange={(e) => setProgGoal(e.target.value)}
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white"
                />
              </div>
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Seviye</label>
                <select
                  value={progLevel}
                  onChange={(e) => setProgLevel(e.target.value as DifficultyLevel)}
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white"
                >
                  {Object.entries(LEVEL_LABELS).map(([k, v]) => (
                    <option key={k} value={k}>
                      {v}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            <div>
              <label className="mb-1.5 block text-xs text-zinc-400">
                Hareketleri Seç ({pickedIds.length} seçili)
              </label>
              <div className="max-h-56 space-y-1 overflow-y-auto rounded-lg border border-zinc-800 bg-zinc-950 p-2">
                {allExercises.slice(0, 60).map((ex) => {
                  const checked = pickedIds.includes(ex.id);
                  return (
                    <label
                      key={ex.id}
                      className="flex cursor-pointer items-center gap-2 rounded-md px-2 py-1.5 text-xs text-zinc-200 hover:bg-zinc-900"
                    >
                      <input
                        type="checkbox"
                        checked={checked}
                        onChange={() =>
                          setPickedIds((prev) =>
                            checked ? prev.filter((id) => id !== ex.id) : [...prev, ex.id],
                          )
                        }
                        className="accent-amber-500"
                      />
                      <span>{ex.nameTr}</span>
                    </label>
                  );
                })}
              </div>
            </div>

            <button
              type="submit"
              className="w-full rounded-lg bg-amber-500 py-2.5 text-sm font-semibold text-zinc-950 hover:bg-amber-400"
            >
              Programı Kaydet
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
