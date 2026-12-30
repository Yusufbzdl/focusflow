import {
  DifficultyLevel,
  EquipmentType,
  ExerciseCategory,
  ForceType,
  MovementMechanic,
} from '../types/fitness';

export const EQUIPMENT_LABELS: Record<EquipmentType, string> = {
  barbell: 'Halter (Barbell)',
  dumbbell: 'Dambıl (Dumbbell)',
  cable: 'Kablo (Cable)',
  machine: 'Makine',
  bodyweight: 'Vücut Ağırlığı',
  kettlebell: 'Kettlebell',
  bands: 'Direnç Bandı',
  ez_curl_bar: 'EZ Bar',
  medicine_ball: 'Sağlık Topu',
  exercise_ball: 'Pilates Topu',
  foam_roll: 'Foam Roller',
  other: 'Diğer',
};

export const LEVEL_LABELS: Record<DifficultyLevel, string> = {
  beginner: 'Başlangıç',
  intermediate: 'Orta',
  expert: 'İleri',
};

export const MECHANIC_LABELS: Record<MovementMechanic, string> = {
  compound: 'Bileşik (Compound)',
  isolation: 'İzolasyon',
};

export const FORCE_LABELS: Record<ForceType, string> = {
  push: 'İtiş',
  pull: 'Çekiş',
  hinge: 'Kalça Menteşesi',
  static: 'İzometrik / Statik',
  other: 'Karma',
};

export const CATEGORY_LABELS: Record<ExerciseCategory, string> = {
  strength: 'Kuvvet',
  hypertrophy: 'Hipertrofi',
  powerlifting: 'Powerlifting',
  olympic_weightlifting: 'Olimpik Kaldırış',
  plyometrics: 'Pliometrik',
  stretching: 'Esneme / Mobilite',
  cardio: 'Kardiyo / Kondisyon',
  strongman: 'Strongman',
  calisthenics: 'Kalistenik',
  rehab: 'Rehabilitasyon',
};
