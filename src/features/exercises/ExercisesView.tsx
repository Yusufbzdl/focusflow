import React, { useMemo, useState } from 'react';
import {
  AlertTriangle,
  CheckCircle2,
  Download,
  Dumbbell,
  Plus,
  Search,
  Sparkles,
  X,
} from 'lucide-react';
import { MUSCLE_GROUPS, MUSCLE_MAP } from '../../data/muscles';
import { fetchWorldwideExerciseCatalog } from '../../lib/externalExerciseDb';
import {
  CATEGORY_LABELS,
  EQUIPMENT_LABELS,
  FORCE_LABELS,
  LEVEL_LABELS,
  MECHANIC_LABELS,
} from '../../lib/exerciseLabels';
import { getAllExercises, useAppStore } from '../../store/useAppStore';
import {
  DifficultyLevel,
  EquipmentType,
  Exercise,
  ExerciseCategory,
  MuscleRegionId,
} from '../../types/fitness';

export const ExercisesView: React.FC = () => {
  const {
    customExercises,
    externalExercises,
    addCustomExercise,
    setExternalExercises,
    startWorkout,
  } = useAppStore();

  const [query, setQuery] = useState('');
  const [muscleFilter, setMuscleFilter] = useState<MuscleRegionId | 'all'>('all');
  const [equipmentFilter, setEquipmentFilter] = useState<EquipmentType | 'all'>('all');
  const [levelFilter, setLevelFilter] = useState<DifficultyLevel | 'all'>('all');
  const [envFilter, setEnvFilter] = useState<'all' | 'gym' | 'home'>('all');
  const [categoryFilter, setCategoryFilter] = useState<ExerciseCategory | 'all'>('all');

  const [selectedEx, setSelectedEx] = useState<Exercise | null>(null);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [loadingExternal, setLoadingExternal] = useState(false);
  const [externalError, setExternalError] = useState<string | null>(null);

  // Yeni hareket formu
  const [newName, setNewName] = useState('');
  const [newPrimary, setNewPrimary] = useState<MuscleRegionId>('chest');
  const [newEquipment, setNewEquipment] = useState<EquipmentType>('dumbbell');
  const [newLevel, setNewLevel] = useState<DifficultyLevel>('beginner');
  const [newInstructions, setNewInstructions] = useState('');

  const allExercises = useMemo(
    () => getAllExercises({ customExercises, externalExercises }),
    [customExercises, externalExercises],
  );

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return allExercises.filter((ex) => {
      if (muscleFilter !== 'all') {
        if (!ex.primaryMuscles.includes(muscleFilter) && !ex.secondaryMuscles.includes(muscleFilter)) {
          return false;
        }
      }
      if (equipmentFilter !== 'all' && ex.equipment !== equipmentFilter) return false;
      if (levelFilter !== 'all' && ex.level !== levelFilter) return false;
      if (categoryFilter !== 'all' && ex.category !== categoryFilter) return false;
      if (envFilter !== 'all' && ex.environment !== 'both' && ex.environment !== envFilter) {
        return false;
      }
      if (q) {
        const hay = [ex.name, ex.nameTr, ...ex.aliases].join(' ').toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });
  }, [allExercises, query, muscleFilter, equipmentFilter, levelFilter, envFilter, categoryFilter]);

  const handleLoadWorldwide = async () => {
    setLoadingExternal(true);
    setExternalError(null);
    try {
      const list = await fetchWorldwideExerciseCatalog();
      setExternalExercises(list);
    } catch (err) {
      setExternalError(err instanceof Error ? err.message : 'Veri seti yüklenirken hata oluştu.');
    } finally {
      setLoadingExternal(false);
    }
  };

  const handleCreateCustom = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newName.trim()) return;
    const ex: Exercise = {
      id: `custom-${Date.now()}`,
      name: newName.trim(),
      nameTr: newName.trim(),
      aliases: [],
      primaryMuscles: [newPrimary],
      secondaryMuscles: [],
      equipment: newEquipment,
      level: newLevel,
      mechanic: 'compound',
      force: 'push',
      category: 'hypertrophy',
      environment: newEquipment === 'bodyweight' || newEquipment === 'bands' ? 'home' : 'both',
      instructionsTr: newInstructions
        .split('\n')
        .map((l) => l.trim())
        .filter(Boolean),
      isCustom: true,
      source: 'user',
    };
    addCustomExercise(ex);
    setShowCreateModal(false);
    setNewName('');
    setNewInstructions('');
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-white">
            Evrensel Egzersiz Ansiklopedisi
          </h1>
          <p className="mt-1 text-sm text-zinc-400">
            Şu anda <strong className="text-amber-300">{allExercises.length}</strong> hareket listeleniyor ({filtered.length} eşleşme).
          </p>
        </div>

        <div className="flex flex-wrap gap-2">
          <button
            onClick={handleLoadWorldwide}
            disabled={loadingExternal}
            className="inline-flex items-center gap-1.5 rounded-lg border border-amber-500/40 bg-amber-500/10 px-3.5 py-2 text-xs font-semibold text-amber-300 transition hover:bg-amber-500/20 disabled:opacity-50"
          >
            <Download className="h-3.5 w-3.5" />
            {loadingExternal
              ? '800+ Hareket İndiriliyor...'
              : externalExercises.length > 0
                ? 'Dünya Kütüphanesi Güncel'
                : '800+ Açık Kaynak Hareketi İndir'}
          </button>

          <button
            onClick={() => setShowCreateModal(true)}
            className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-3.5 py-2 text-xs font-semibold text-zinc-950 transition hover:bg-amber-400"
          >
            <Plus className="h-3.5 w-3.5" />
            Özel Hareket Ekle
          </button>
        </div>
      </div>

      {externalError && (
        <div className="flex items-center gap-2 rounded-xl border border-red-500/30 bg-red-500/10 p-3 text-xs text-red-200">
          <AlertTriangle className="h-4 w-4 shrink-0" />
          <span>{externalError} Çekirdek Türkçe veritabanı çevrimdışı olarak kullanılabilir.</span>
        </div>
      )}

      {/* Filtre Çubuğu */}
      <div className="grid grid-cols-1 gap-3 rounded-2xl border border-zinc-800 bg-zinc-900/70 p-4 sm:grid-cols-2 lg:grid-cols-6">
        <div className="relative lg:col-span-2">
          <Search className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-zinc-500" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Hareket ara (Bench, Squat, RDL, Şınav...)"
            className="w-full rounded-lg border border-zinc-800 bg-zinc-950 py-2 pl-9 pr-3 text-sm text-white placeholder-zinc-500 focus:border-amber-500 focus:outline-none"
          />
        </div>

        <select
          value={muscleFilter}
          onChange={(e) => setMuscleFilter(e.target.value as MuscleRegionId | 'all')}
          className="rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-zinc-200 focus:border-amber-500 focus:outline-none"
        >
          <option value="all">Tüm Kas Grupları</option>
          {MUSCLE_GROUPS.map((m) => (
            <option key={m.id} value={m.id}>
              {m.nameTr}
            </option>
          ))}
        </select>

        <select
          value={equipmentFilter}
          onChange={(e) => setEquipmentFilter(e.target.value as EquipmentType | 'all')}
          className="rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-zinc-200 focus:border-amber-500 focus:outline-none"
        >
          <option value="all">Tüm Ekipmanlar</option>
          {Object.entries(EQUIPMENT_LABELS).map(([k, v]) => (
            <option key={k} value={k}>
              {v}
            </option>
          ))}
        </select>

        <select
          value={levelFilter}
          onChange={(e) => setLevelFilter(e.target.value as DifficultyLevel | 'all')}
          className="rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-zinc-200 focus:border-amber-500 focus:outline-none"
        >
          <option value="all">Tüm Seviyeler</option>
          {Object.entries(LEVEL_LABELS).map(([k, v]) => (
            <option key={k} value={k}>
              {v}
            </option>
          ))}
        </select>

        <div className="flex gap-2">
          <select
            value={envFilter}
            onChange={(e) => setEnvFilter(e.target.value as 'all' | 'gym' | 'home')}
            className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-2.5 py-2 text-xs text-zinc-200 focus:border-amber-500 focus:outline-none"
          >
            <option value="all">Salon/Ev</option>
            <option value="gym">Salon</option>
            <option value="home">Ev</option>
          </select>
          <select
            value={categoryFilter}
            onChange={(e) => setCategoryFilter(e.target.value as ExerciseCategory | 'all')}
            className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-2.5 py-2 text-xs text-zinc-200 focus:border-amber-500 focus:outline-none"
          >
            <option value="all">Kategori</option>
            {Object.entries(CATEGORY_LABELS).map(([k, v]) => (
              <option key={k} value={k}>
                {v}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Sonuç Listesi */}
      {filtered.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-zinc-800 bg-zinc-900/40 p-12 text-center">
          <Dumbbell className="mx-auto h-10 w-10 text-zinc-600" />
          <p className="mt-3 text-sm font-medium text-zinc-300">
            Arama kriterlerinize uygun hareket bulunamadı.
          </p>
          <button
            onClick={() => {
              setQuery('');
              setMuscleFilter('all');
              setEquipmentFilter('all');
              setLevelFilter('all');
              setEnvFilter('all');
              setCategoryFilter('all');
            }}
            className="mt-3 rounded-lg bg-zinc-800 px-3 py-1.5 text-xs text-white hover:bg-zinc-700"
          >
            Filtreleri Temizle
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {filtered.slice(0, 60).map((ex) => (
            <div
              key={ex.id}
              onClick={() => setSelectedEx(ex)}
              className="group cursor-pointer rounded-2xl border border-zinc-800 bg-zinc-900/70 p-4 transition hover:border-amber-500/50 hover:bg-zinc-900"
            >
              <div className="flex items-start justify-between gap-2">
                <div>
                  <h3 className="text-sm font-bold text-white group-hover:text-amber-300">
                    {ex.nameTr}
                  </h3>
                  {ex.nameTr !== ex.name && (
                    <p className="text-[11px] text-zinc-500">{ex.name}</p>
                  )}
                </div>
                {ex.isCustom && (
                  <span className="rounded bg-amber-500/20 px-1.5 py-0.5 text-[10px] font-medium text-amber-300">
                    Özel
                  </span>
                )}
              </div>

              <div className="mt-3 flex flex-wrap gap-1.5">
                {ex.primaryMuscles.map((m) => (
                  <span
                    key={m}
                    className="rounded-md bg-amber-500/10 px-2 py-0.5 text-[11px] font-medium text-amber-300"
                  >
                    {MUSCLE_MAP[m]?.nameTr ?? m}
                  </span>
                ))}
                {ex.secondaryMuscles.slice(0, 2).map((m) => (
                  <span
                    key={m}
                    className="rounded-md bg-zinc-800 px-2 py-0.5 text-[11px] text-zinc-400"
                  >
                    {MUSCLE_MAP[m]?.nameTr ?? m}
                  </span>
                ))}
              </div>

              <div className="mt-3 flex items-center justify-between border-t border-zinc-800/80 pt-3 text-[11px] text-zinc-400">
                <span>{EQUIPMENT_LABELS[ex.equipment]}</span>
                <span>
                  {LEVEL_LABELS[ex.level]} • {MECHANIC_LABELS[ex.mechanic]}
                </span>
              </div>
            </div>
          ))}
        </div>
      )}

      {filtered.length > 60 && (
        <p className="text-center text-xs text-zinc-500">
          Performans için ilk 60 sonuç gösteriliyor; aramayı veya filtreleri daraltarak tüm {filtered.length} harekete ulaşabilirsiniz.
        </p>
      )}

      {/* Hareket Detay Modal */}
      {selectedEx && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
          onClick={() => setSelectedEx(null)}
        >
          <div
            className="max-h-[90vh] w-full max-w-2xl overflow-y-auto rounded-2xl border border-zinc-700 bg-zinc-900 p-6 shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="flex items-start justify-between gap-4">
              <div>
                <div className="flex flex-wrap gap-1.5">
                  <span className="rounded bg-amber-500/15 px-2 py-0.5 text-[11px] font-medium text-amber-300">
                    {CATEGORY_LABELS[selectedEx.category]}
                  </span>
                  <span className="rounded bg-zinc-800 px-2 py-0.5 text-[11px] text-zinc-300">
                    {FORCE_LABELS[selectedEx.force]}
                  </span>
                  <span className="rounded bg-zinc-800 px-2 py-0.5 text-[11px] text-zinc-300">
                    {EQUIPMENT_LABELS[selectedEx.equipment]}
                  </span>
                </div>
                <h2 className="mt-2 text-2xl font-bold text-white">{selectedEx.nameTr}</h2>
                {selectedEx.nameTr !== selectedEx.name && (
                  <p className="text-xs text-zinc-400">{selectedEx.name}</p>
                )}
              </div>
              <button
                onClick={() => setSelectedEx(null)}
                className="rounded-lg p-1.5 text-zinc-400 hover:bg-zinc-800 hover:text-white"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            {selectedEx.imageUrl && (
              <img
                src={selectedEx.imageUrl}
                alt={selectedEx.nameTr}
                loading="lazy"
                className="mt-4 max-h-64 w-full rounded-xl border border-zinc-800 bg-zinc-950 object-contain"
              />
            )}

            <div className="mt-4 grid grid-cols-2 gap-3 text-xs">
              <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
                <div className="text-zinc-400">Birincil Kaslar</div>
                <div className="mt-1 font-semibold text-amber-300">
                  {selectedEx.primaryMuscles.map((m) => MUSCLE_MAP[m]?.nameTr).join(', ')}
                </div>
              </div>
              <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
                <div className="text-zinc-400">İkincil Kaslar</div>
                <div className="mt-1 font-semibold text-zinc-200">
                  {selectedEx.secondaryMuscles.length
                    ? selectedEx.secondaryMuscles.map((m) => MUSCLE_MAP[m]?.nameTr).join(', ')
                    : '—'}
                </div>
              </div>
            </div>

            <div className="mt-5">
              <h3 className="flex items-center gap-1.5 text-sm font-semibold text-white">
                <CheckCircle2 className="h-4 w-4 text-emerald-400" />
                Adım Adım Doğru Form
              </h3>
              <ol className="mt-2 list-decimal space-y-2 pl-5 text-sm text-zinc-300">
                {selectedEx.instructionsTr.map((step, i) => (
                  <li key={i}>{step}</li>
                ))}
              </ol>
            </div>

            {selectedEx.commonMistakesTr && selectedEx.commonMistakesTr.length > 0 && (
              <div className="mt-5 rounded-xl border border-red-500/20 bg-red-500/5 p-3.5">
                <h4 className="flex items-center gap-1.5 text-xs font-semibold text-red-300">
                  <AlertTriangle className="h-3.5 w-3.5" />
                  Yaygın Hatalar & Sakatlık Uyarıları
                </h4>
                <ul className="mt-1.5 list-disc space-y-1 pl-4 text-xs text-red-200/90">
                  {selectedEx.commonMistakesTr.map((m, i) => (
                    <li key={i}>{m}</li>
                  ))}
                </ul>
              </div>
            )}

            <div className="mt-6 flex justify-end gap-2">
              <button
                onClick={() => setSelectedEx(null)}
                className="rounded-lg border border-zinc-700 px-4 py-2 text-xs font-medium text-zinc-300 hover:bg-zinc-800"
              >
                Kapat
              </button>
              <button
                onClick={() => {
                  startWorkout({
                    programName: 'Tek Hareket Seansı',
                    dayName: selectedEx.nameTr,
                    startedAt: new Date().toISOString(),
                    exercises: [
                      {
                        exerciseId: selectedEx.id,
                        exerciseName: selectedEx.nameTr,
                        sets: [
                          { id: `${selectedEx.id}-1`, weightKg: 0, reps: 8, completed: false },
                          { id: `${selectedEx.id}-2`, weightKg: 0, reps: 8, completed: false },
                          { id: `${selectedEx.id}-3`, weightKg: 0, reps: 8, completed: false },
                        ],
                      },
                    ],
                  });
                  setSelectedEx(null);
                }}
                className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-4 py-2 text-xs font-semibold text-zinc-950 hover:bg-amber-400"
              >
                <Sparkles className="h-3.5 w-3.5" />
                Antrenmana Ekle & Başla
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Özel Hareket Ekle Modal */}
      {showCreateModal && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
          onClick={() => setShowCreateModal(false)}
        >
          <form
            onSubmit={handleCreateCustom}
            onClick={(e) => e.stopPropagation()}
            className="w-full max-w-md space-y-4 rounded-2xl border border-zinc-700 bg-zinc-900 p-6"
          >
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-white">Özel Hareket Oluştur</h2>
              <button type="button" onClick={() => setShowCreateModal(false)} className="text-zinc-400 hover:text-white">
                <X className="h-5 w-5" />
              </button>
            </div>

            <div>
              <label className="mb-1 block text-xs text-zinc-400">Hareket Adı</label>
              <input
                required
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                placeholder="Örn: Tek Kol Landmine Press"
                className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-sm text-white focus:border-amber-500 focus:outline-none"
              />
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Ana Kas Grubu</label>
                <select
                  value={newPrimary}
                  onChange={(e) => setNewPrimary(e.target.value as MuscleRegionId)}
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white"
                >
                  {MUSCLE_GROUPS.map((m) => (
                    <option key={m.id} value={m.id}>
                      {m.nameTr}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Ekipman</label>
                <select
                  value={newEquipment}
                  onChange={(e) => setNewEquipment(e.target.value as EquipmentType)}
                  className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white"
                >
                  {Object.entries(EQUIPMENT_LABELS).map(([k, v]) => (
                    <option key={k} value={k}>
                      {v}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            <div>
              <label className="mb-1 block text-xs text-zinc-400">Seviye</label>
              <select
                value={newLevel}
                onChange={(e) => setNewLevel(e.target.value as DifficultyLevel)}
                className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white"
              >
                {Object.entries(LEVEL_LABELS).map(([k, v]) => (
                  <option key={k} value={k}>
                    {v}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="mb-1 block text-xs text-zinc-400">Form Talimatları (her satıra 1 adım)</label>
              <textarea
                rows={4}
                value={newInstructions}
                onChange={(e) => setNewInstructions(e.target.value)}
                placeholder="1. Ayakları omuz genişliğinde yerleştirin..."
                className="w-full rounded-lg border border-zinc-800 bg-zinc-950 px-3 py-2 text-xs text-white focus:border-amber-500 focus:outline-none"
              />
            </div>

            <button
              type="submit"
              className="w-full rounded-lg bg-amber-500 py-2.5 text-sm font-semibold text-zinc-950 hover:bg-amber-400"
            >
              Kaydet
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
