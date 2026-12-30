export type ViewSide = 'front' | 'back' | 'both';

export type MuscleRegionId =
  | 'head_neck'
  | 'shoulders'
  | 'rotator_cuff'
  | 'upper_back'
  | 'back'
  | 'chest'
  | 'biceps'
  | 'triceps'
  | 'forearms'
  | 'core'
  | 'lower_back'
  | 'glutes'
  | 'quadriceps'
  | 'hamstrings'
  | 'adductors'
  | 'calves';

export interface MuscleSubGroup {
  id: string;
  nameTr: string;
  latinName: string;
  functionTr: string;
}

export interface MuscleGroup {
  id: MuscleRegionId;
  nameTr: string;
  latinName: string;
  categoryTr: string;
  viewSide: ViewSide;
  jointActionsTr: string[];
  descriptionTr: string;
  recommendedWeeklySets: {
    mev: number; // Minimum Effective Volume
    mav: string; // Maximum Adaptive Volume range
    mrv: number; // Maximum Recoverable Volume
  };
  recoveryHours: number;
  subGroups: MuscleSubGroup[];
  keyTipTr: string;
}

export type EquipmentType =
  | 'barbell'
  | 'dumbbell'
  | 'cable'
  | 'machine'
  | 'bodyweight'
  | 'kettlebell'
  | 'bands'
  | 'ez_curl_bar'
  | 'medicine_ball'
  | 'exercise_ball'
  | 'foam_roll'
  | 'other';

export type DifficultyLevel = 'beginner' | 'intermediate' | 'expert';

export type MovementMechanic = 'compound' | 'isolation';

export type ForceType = 'push' | 'pull' | 'static' | 'hinge' | 'other';

export type ExerciseCategory =
  | 'strength'
  | 'hypertrophy'
  | 'powerlifting'
  | 'olympic_weightlifting'
  | 'plyometrics'
  | 'stretching'
  | 'cardio'
  | 'strongman'
  | 'calisthenics'
  | 'rehab';

export interface Exercise {
  id: string;
  name: string;
  nameTr: string;
  aliases: string[];
  primaryMuscles: MuscleRegionId[];
  secondaryMuscles: MuscleRegionId[];
  equipment: EquipmentType;
  level: DifficultyLevel;
  mechanic: MovementMechanic;
  force: ForceType;
  category: ExerciseCategory;
  environment: 'gym' | 'home' | 'both';
  instructionsTr: string[];
  tipsTr?: string[];
  commonMistakesTr?: string[];
  imageUrl?: string;
  isCustom?: boolean;
  source?: string;
}

export interface ProgramExerciseSlot {
  exerciseId: string;
  sets: number;
  repRange: string; // e.g. "5", "8-12"
  rir?: number;
  restSeconds: number;
  tempo?: string;
  notes?: string;
}

export interface ProgramDay {
  id: string;
  name: string;
  focusTr: string;
  exercises: ProgramExerciseSlot[];
}

export interface WorkoutProgram {
  id: string;
  name: string;
  subtitle: string;
  descriptionTr: string;
  level: DifficultyLevel;
  daysPerWeek: number;
  goalTr: string;
  author: string;
  isTemplate: boolean;
  days: ProgramDay[];
}

export interface LoggedSet {
  id: string;
  weightKg: number;
  reps: number;
  rir?: number;
  completed: boolean;
  completedAt?: string;
  isWarmup?: boolean;
}

export interface LoggedExercise {
  exerciseId: string;
  exerciseName: string;
  sets: LoggedSet[];
  notes?: string;
}

export interface WorkoutSession {
  id: string;
  date: string; // ISO string
  programId?: string;
  programName?: string;
  dayName: string;
  durationMinutes: number;
  exercises: LoggedExercise[];
  notes?: string;
  synced?: boolean;
}

export interface CheckInEntry {
  id: string;
  date: string;
  weightKg: number;
  waistCm?: number;
  chestCm?: number;
  armCm?: number;
  thighCm?: number;
  sleepHours: number;
  energyScore: number; // 1-10
  stressScore: number; // 1-10
  sorenessScore: number; // 1-10
  notes?: string;
}

export interface CoachMessage {
  id: string;
  senderRole: 'coach' | 'athlete';
  senderName: string;
  text: string;
  createdAt: string;
  read: boolean;
  attachmentType?: 'video' | 'image' | 'program';
  attachmentTitle?: string;
}

export interface CoachAthlete {
  id: string;
  name: string;
  goalTr: string;
  level: DifficultyLevel;
  assignedProgramId: string;
  dailyCalories: number;
  proteinGrams: number;
  carbsGrams: number;
  fatGrams: number;
  waterLiters: number;
  stepsTarget: number;
  supplements: string[];
  lastCheckInDate: string;
  compliancePct: number;
  status: 'active' | 'needs_review' | 'deload';
}

export interface FormVideoReview {
  id: string;
  athleteId: string;
  athleteName: string;
  exerciseName: string;
  uploadedAt: string;
  durationSec: number;
  weightKg: number;
  reps: number;
  status: 'pending' | 'reviewed';
  feedback?: string;
  cueTimestamps?: { sec: number; note: string }[];
}

export type AppTab =
  | 'dashboard'
  | 'anatomy'
  | 'exercises'
  | 'programs'
  | 'workout'
  | 'calculators'
  | 'coaching'
  | 'analytics'
  | 'settings';
