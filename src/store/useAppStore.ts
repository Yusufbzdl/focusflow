import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { CORE_EXERCISES } from '../data/exercises';
import { PROGRAM_TEMPLATES } from '../data/programs';
import {
  AppTab,
  CheckInEntry,
  CoachAthlete,
  CoachMessage,
  Exercise,
  FormVideoReview,
  LoggedExercise,
  MuscleRegionId,
  WorkoutProgram,
  WorkoutSession,
} from '../types/fitness';

export interface ActiveWorkoutDraft {
  programId?: string;
  programName: string;
  dayName: string;
  startedAt: string;
  exercises: LoggedExercise[];
}

interface AppState {
  activeTab: AppTab;
  theme: 'dark' | 'light';
  unit: 'kg' | 'lb';
  userRole: 'athlete' | 'coach';
  selectedMuscle: MuscleRegionId | null;

  customExercises: Exercise[];
  externalExercises: Exercise[];
  programs: WorkoutProgram[];
  sessions: WorkoutSession[];
  activeWorkout: ActiveWorkoutDraft | null;
  checkIns: CheckInEntry[];
  athletes: CoachAthlete[];
  videoReviews: FormVideoReview[];
  messages: CoachMessage[];

  // Actions
  setActiveTab: (tab: AppTab) => void;
  toggleTheme: () => void;
  setUnit: (unit: 'kg' | 'lb') => void;
  setUserRole: (role: 'athlete' | 'coach') => void;
  setSelectedMuscle: (muscle: MuscleRegionId | null) => void;

  addCustomExercise: (exercise: Exercise) => void;
  setExternalExercises: (exercises: Exercise[]) => void;

  addProgram: (program: WorkoutProgram) => void;
  deleteProgram: (id: string) => void;

  startWorkout: (draft: ActiveWorkoutDraft) => void;
  updateActiveWorkout: (exercises: LoggedExercise[]) => void;
  finishWorkout: (notes?: string) => void;
  cancelWorkout: () => void;

  addCheckIn: (entry: CheckInEntry) => void;
  addMessage: (msg: Omit<CoachMessage, 'id' | 'createdAt' | 'read'>) => void;
  markAllMessagesRead: () => void;

  addVideoReview: (review: Omit<FormVideoReview, 'id' | 'uploadedAt' | 'status'>) => void;
  submitVideoFeedback: (
    reviewId: string,
    feedback: string,
    cueTimestamps: { sec: number; note: string }[],
  ) => void;

  assignProgramToAthlete: (athleteId: string, programId: string) => void;
  updateAthleteNutrition: (
    athleteId: string,
    updates: Partial<Pick<CoachAthlete, 'dailyCalories' | 'proteinGrams' | 'carbsGrams' | 'fatGrams' | 'waterLiters' | 'stepsTarget'>>,
  ) => void;
}

const daysAgoIso = (days: number) => new Date(Date.now() - days * 86400000).toISOString();

const SEED_SESSIONS: WorkoutSession[] = [
  {
    id: 'seed-s1',
    date: daysAgoIso(1),
    programId: 'upper-lower-4d',
    programName: 'Üst / Alt Vücut (Upper / Lower)',
    dayName: 'Üst A (Kuvvet)',
    durationMinutes: 64,
    exercises: [
      {
        exerciseId: 'barbell-bench-press',
        exerciseName: 'Halter Bench Press',
        sets: [
          { id: 's1-1', weightKg: 82.5, reps: 6, rir: 2, completed: true },
          { id: 's1-2', weightKg: 82.5, reps: 6, rir: 1, completed: true },
          { id: 's1-3', weightKg: 82.5, reps: 5, rir: 1, completed: true },
          { id: 's1-4', weightKg: 80, reps: 6, rir: 2, completed: true },
        ],
      },
      {
        exerciseId: 'chest-supported-row',
        exerciseName: 'Göğüs Destekli Row',
        sets: [
          { id: 's1-5', weightKg: 70, reps: 10, rir: 1, completed: true },
          { id: 's1-6', weightKg: 70, reps: 9, rir: 1, completed: true },
          { id: 's1-7', weightKg: 70, reps: 8, rir: 1, completed: true },
        ],
      },
      {
        exerciseId: 'overhead-press',
        exerciseName: 'Ayakta Halter Omuz Pres (OHP)',
        sets: [
          { id: 's1-8', weightKg: 50, reps: 6, rir: 2, completed: true },
          { id: 's1-9', weightKg: 50, reps: 6, rir: 1, completed: true },
        ],
      },
    ],
  },
  {
    id: 'seed-s2',
    date: daysAgoIso(3),
    programId: 'upper-lower-4d',
    programName: 'Üst / Alt Vücut (Upper / Lower)',
    dayName: 'Alt A (Quad Odaklı)',
    durationMinutes: 71,
    exercises: [
      {
        exerciseId: 'barbell-back-squat',
        exerciseName: 'Halter Back Squat',
        sets: [
          { id: 's2-1', weightKg: 110, reps: 6, rir: 2, completed: true },
          { id: 's2-2', weightKg: 110, reps: 6, rir: 1, completed: true },
          { id: 's2-3', weightKg: 110, reps: 5, rir: 1, completed: true },
        ],
      },
      {
        exerciseId: 'romanian-deadlift',
        exerciseName: 'Romen Deadlift (RDL)',
        sets: [
          { id: 's2-4', weightKg: 95, reps: 8, rir: 2, completed: true },
          { id: 's2-5', weightKg: 95, reps: 8, rir: 2, completed: true },
          { id: 's2-6', weightKg: 95, reps: 8, rir: 1, completed: true },
        ],
      },
    ],
  },
  {
    id: 'seed-s3',
    date: daysAgoIso(8),
    programId: 'upper-lower-4d',
    programName: 'Üst / Alt Vücut (Upper / Lower)',
    dayName: 'Üst A (Kuvvet)',
    durationMinutes: 60,
    exercises: [
      {
        exerciseId: 'barbell-bench-press',
        exerciseName: 'Halter Bench Press',
        sets: [
          { id: 's3-1', weightKg: 80, reps: 6, rir: 2, completed: true },
          { id: 's3-2', weightKg: 80, reps: 6, rir: 2, completed: true },
          { id: 's3-3', weightKg: 80, reps: 6, rir: 1, completed: true },
        ],
      },
      {
        exerciseId: 'barbell-back-squat',
        exerciseName: 'Halter Back Squat',
        sets: [
          { id: 's3-4', weightKg: 105, reps: 6, rir: 2, completed: true },
          { id: 's3-5', weightKg: 105, reps: 6, rir: 2, completed: true },
        ],
      },
    ],
  },
];

const SEED_CHECKINS: CheckInEntry[] = [
  {
    id: 'ci-1',
    date: daysAgoIso(14),
    weightKg: 79.4,
    waistCm: 84.5,
    sleepHours: 7.2,
    energyScore: 7,
    stressScore: 4,
    sorenessScore: 5,
    notes: 'Hafta güzel başladı.',
  },
  {
    id: 'ci-2',
    date: daysAgoIso(7),
    weightKg: 78.8,
    waistCm: 83.8,
    sleepHours: 7.6,
    energyScore: 8,
    stressScore: 3,
    sorenessScore: 4,
    notes: 'Bench press formu daha stabil.',
  },
  {
    id: 'ci-3',
    date: daysAgoIso(1),
    weightKg: 78.3,
    waistCm: 83.2,
    sleepHours: 8.0,
    energyScore: 9,
    stressScore: 3,
    sorenessScore: 5,
    notes: 'Squat ve RDL sonrası hafif bacak yorgunluğu.',
  },
];

const SEED_ATHLETES: CoachAthlete[] = [
  {
    id: 'ath-1',
    name: 'Mert Kaya',
    goalTr: 'Kas Kütlesi + Kuvvet (Lean Bulk)',
    level: 'intermediate',
    assignedProgramId: 'upper-lower-4d',
    dailyCalories: 2850,
    proteinGrams: 175,
    carbsGrams: 360,
    fatGrams: 75,
    waterLiters: 3.5,
    stepsTarget: 10000,
    supplements: ['Kreatin Monohidrat 5g', 'D3 Vitamini', 'Omega-3', 'Whey Protein (gerektiğinde)'],
    lastCheckInDate: daysAgoIso(1),
    compliancePct: 94,
    status: 'active',
  },
  {
    id: 'ath-2',
    name: 'Zeynep Aydın',
    goalTr: 'Vücut Rekompozisyonu & Kalça Odaklı',
    level: 'beginner',
    assignedProgramId: 'agirsaglam-5x5',
    dailyCalories: 1950,
    proteinGrams: 130,
    carbsGrams: 220,
    fatGrams: 60,
    waterLiters: 2.8,
    stepsTarget: 9000,
    supplements: ['Kreatin Monohidrat 3g', 'Magnezyum Bisglisinat'],
    lastCheckInDate: daysAgoIso(3),
    compliancePct: 86,
    status: 'needs_review',
  },
];

const SEED_VIDEO_REVIEWS: FormVideoReview[] = [
  {
    id: 'vr-1',
    athleteId: 'ath-1',
    athleteName: 'Mert Kaya',
    exerciseName: 'Halter Back Squat',
    uploadedAt: daysAgoIso(2),
    durationSec: 28,
    weightKg: 110,
    reps: 6,
    status: 'reviewed',
    feedback: 'Derinlik ve omurga nötr pozisyonu gayet iyi. 4. tekrardan sonra dizlerin çok hafif içe yaklaşıyor; topuk ve dış ayak kenarına basmaya odaklan.',
    cueTimestamps: [
      { sec: 8, note: 'İyi bracing ve kontrollü iniş' },
      { sec: 19, note: 'Dizleri ayak ucu yönünde dışa sür' },
    ],
  },
  {
    id: 'vr-2',
    athleteId: 'ath-2',
    athleteName: 'Zeynep Aydın',
    exerciseName: 'Romen Deadlift (RDL)',
    uploadedAt: daysAgoIso(1),
    durationSec: 22,
    weightKg: 50,
    reps: 10,
    status: 'pending',
  },
];

const SEED_MESSAGES: CoachMessage[] = [
  {
    id: 'msg-1',
    senderRole: 'coach',
    senderName: 'Koç Emre Demir',
    text: 'Mert selam! Bu hafta Bench Press’te 82.5 kg ile 3x6 yakalarsan gelecek hafta 85 kg’a çıkıyoruz.',
    createdAt: daysAgoIso(2),
    read: true,
  },
  {
    id: 'msg-2',
    senderRole: 'athlete',
    senderName: 'Mert Kaya',
    text: 'Harika hocam, Squat videosunu da yükledim. Derinliği kontrol edebilir misiniz?',
    createdAt: daysAgoIso(2),
    read: true,
    attachmentType: 'video',
    attachmentTitle: 'Squat_110kg_x6.mp4',
  },
];

export const useAppStore = create<AppState>()(
  persist(
    (set, get) => ({
      activeTab: 'dashboard',
      theme: 'dark',
      unit: 'kg',
      userRole: 'athlete',
      selectedMuscle: 'chest',

      customExercises: [],
      externalExercises: [],
      programs: PROGRAM_TEMPLATES,
      sessions: SEED_SESSIONS,
      activeWorkout: null,
      checkIns: SEED_CHECKINS,
      athletes: SEED_ATHLETES,
      videoReviews: SEED_VIDEO_REVIEWS,
      messages: SEED_MESSAGES,

      setActiveTab: (activeTab) => set({ activeTab }),
      toggleTheme: () =>
        set((s) => {
          const next = s.theme === 'dark' ? 'light' : 'dark';
          document.documentElement.classList.toggle('dark', next === 'dark');
          document.documentElement.classList.toggle('light', next === 'light');
          return { theme: next };
        }),
      setUnit: (unit) => set({ unit }),
      setUserRole: (userRole) => set({ userRole }),
      setSelectedMuscle: (selectedMuscle) => set({ selectedMuscle }),

      addCustomExercise: (exercise) =>
        set((s) => ({ customExercises: [exercise, ...s.customExercises] })),
      setExternalExercises: (externalExercises) => set({ externalExercises }),

      addProgram: (program) => set((s) => ({ programs: [program, ...s.programs] })),
      deleteProgram: (id) =>
        set((s) => ({ programs: s.programs.filter((p) => p.id !== id || p.isTemplate) })),

      startWorkout: (draft) => set({ activeWorkout: draft, activeTab: 'workout' }),
      updateActiveWorkout: (exercises) =>
        set((s) =>
          s.activeWorkout ? { activeWorkout: { ...s.activeWorkout, exercises } } : s,
        ),
      finishWorkout: (notes) => {
        const draft = get().activeWorkout;
        if (!draft) return;
        const completedSets = draft.exercises.reduce(
          (sum, exercise) => sum + exercise.sets.filter((set) => set.completed && !set.isWarmup).length,
          0,
        );
        if (completedSets === 0) return;
        const startedAtMs = new Date(draft.startedAt).getTime();
        const elapsedMinutes = Number.isFinite(startedAtMs)
          ? Math.round((Date.now() - startedAtMs) / 60000)
          : 1;
        const durationMinutes = Math.min(300, Math.max(1, elapsedMinutes));
        const session: WorkoutSession = {
          id: `ws-${Date.now()}`,
          date: new Date().toISOString(),
          programId: draft.programId,
          programName: draft.programName,
          dayName: draft.dayName,
          durationMinutes,
          exercises: draft.exercises,
          notes,
          synced: false,
        };
        set((s) => ({
          sessions: [session, ...s.sessions],
          activeWorkout: null,
          activeTab: 'analytics',
        }));
      },
      cancelWorkout: () => set({ activeWorkout: null }),

      addCheckIn: (entry) => set((s) => ({ checkIns: [...s.checkIns, entry] })),
      addMessage: (msg) =>
        set((s) => ({
          messages: [
            ...s.messages,
            {
              ...msg,
              id: `msg-${Date.now()}`,
              createdAt: new Date().toISOString(),
              read: false,
            },
          ],
        })),
      markAllMessagesRead: () =>
        set((s) => ({ messages: s.messages.map((m) => ({ ...m, read: true })) })),

      addVideoReview: (review) =>
        set((s) => ({
          videoReviews: [
            {
              ...review,
              id: `vr-${Date.now()}`,
              uploadedAt: new Date().toISOString(),
              status: 'pending',
            },
            ...s.videoReviews,
          ],
        })),
      submitVideoFeedback: (reviewId, feedback, cueTimestamps) =>
        set((s) => ({
          videoReviews: s.videoReviews.map((v) =>
            v.id === reviewId ? { ...v, status: 'reviewed', feedback, cueTimestamps } : v,
          ),
        })),

      assignProgramToAthlete: (athleteId, programId) =>
        set((s) => ({
          athletes: s.athletes.map((a) =>
            a.id === athleteId ? { ...a, assignedProgramId: programId } : a,
          ),
        })),
      updateAthleteNutrition: (athleteId, updates) =>
        set((s) => ({
          athletes: s.athletes.map((a) => (a.id === athleteId ? { ...a, ...updates } : a)),
        })),
    }),
    {
      name: 'focusflow-fit-storage-v1',
      partialize: (state) => ({
        theme: state.theme,
        unit: state.unit,
        userRole: state.userRole,
        customExercises: state.customExercises,
        programs: state.programs,
        sessions: state.sessions,
        activeWorkout: state.activeWorkout,
        checkIns: state.checkIns,
        athletes: state.athletes,
        videoReviews: state.videoReviews,
        messages: state.messages,
      }),
    },
  ),
);

export function getAllExercises(state: Pick<AppState, 'customExercises' | 'externalExercises'>): Exercise[] {
  const seen = new Set<string>();
  const combined: Exercise[] = [];
  for (const ex of [...state.customExercises, ...CORE_EXERCISES, ...state.externalExercises]) {
    const key = ex.name.trim().toLowerCase();
    if (!seen.has(key)) {
      seen.add(key);
      combined.push(ex);
    }
  }
  return combined;
}
