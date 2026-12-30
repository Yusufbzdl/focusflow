import { LoggedSet, MuscleRegionId, WorkoutSession } from '../types/fitness';
import { MUSCLE_MAP } from '../data/muscles';

const KG_PER_LB = 1 / 2.2046226218;

/** Convert canonical kilogram values for display or user input. */
export function weightFromKg(weightKg: number, unit: 'kg' | 'lb'): number {
  return unit === 'lb' ? weightKg / KG_PER_LB : weightKg;
}

export function weightToKg(weight: number, unit: 'kg' | 'lb'): number {
  return unit === 'lb' ? weight * KG_PER_LB : weight;
}

/**
 * Epley formülü ile tahmini 1RM (Tek Tekrar Maksimum)
 */
export function estimate1RMEpley(weightKg: number, reps: number): number {
  if (weightKg <= 0 || reps <= 0) return 0;
  if (reps === 1) return Math.round(weightKg * 10) / 10;
  return Math.round(weightKg * (1 + reps / 30) * 10) / 10;
}

/**
 * Brzycki formülü ile tahmini 1RM
 */
export function estimate1RMBrzycki(weightKg: number, reps: number): number {
  if (weightKg <= 0 || reps <= 0) return 0;
  if (reps === 1) return Math.round(weightKg * 10) / 10;
  if (reps >= 37) return 0;
  return Math.round(((weightKg * 36) / (37 - reps)) * 10) / 10;
}

/**
 * Antrenman hacmi (tonaj = ağırlık × tekrar)
 */
export function calculateSetVolume(set: Pick<LoggedSet, 'weightKg' | 'reps' | 'isWarmup'>): number {
  if (set.isWarmup) return 0;
  return Math.max(0, set.weightKg) * Math.max(0, set.reps);
}

export function calculateSessionVolume(session: WorkoutSession): number {
  return session.exercises.reduce(
    (sum, ex) =>
      sum + ex.sets.filter((s) => s.completed && !s.isWarmup).reduce((sSum, s) => sSum + calculateSetVolume(s), 0),
    0,
  );
}

/**
 * Çift progresyon (Double Progression) hedef önerisi
 */
export function suggestNextTarget(
  lastBestWeightKg: number,
  lastBestReps: number,
  repRange: string,
  incrementKg = 2.5,
): { weightKg: number; reps: number; reasonTr: string } {
  const parts = repRange.match(/\d+/g)?.map(Number) ?? [];
  const minReps = parts[0] ?? 5;
  const maxReps = Math.max(minReps, parts[1] ?? minReps);

  if (lastBestWeightKg <= 0) {
    return {
      weightKg: 0,
      reps: minReps,
      reasonTr: 'İlk oturum: Formu sabitleyip rahat bir başlangıç ağırlığı seçin.',
    };
  }

  if (lastBestReps >= maxReps) {
    const nextWeight = Math.round((lastBestWeightKg + incrementKg) * 10) / 10;
    return {
      weightKg: nextWeight,
      reps: minReps,
      reasonTr: `Hedef üst sınırına (${maxReps} tekrar) ulaştınız; ağırlığı +${incrementKg} kg artırın.`,
    };
  }

  return {
    weightKg: lastBestWeightKg,
    reps: Math.min(lastBestReps + 1, maxReps),
    reasonTr: `Aynı ağırlıkta +1 tekrar hedefleyin (${lastBestReps} → ${lastBestReps + 1}).`,
  };
}

/**
 * Mifflin-St Jeor formülü ile BMR ve TDEE hesabı
 */
export function calculateTDEE(params: {
  sex: 'male' | 'female';
  weightKg: number;
  heightCm: number;
  age: number;
  activityFactor: number;
}): { bmr: number; tdee: number } {
  const { sex, weightKg, heightCm, age, activityFactor } = params;
  if (![weightKg, heightCm, age, activityFactor].every(Number.isFinite) ||
      weightKg <= 0 || heightCm <= 0 || age <= 0 || activityFactor <= 0) {
    return { bmr: 0, tdee: 0 };
  }
  const base = 10 * weightKg + 6.25 * heightCm - 5 * age;
  const bmr = Math.round(sex === 'male' ? base + 5 : base - 161);
  return { bmr, tdee: Math.round(bmr * activityFactor) };
}

/**
 * ABD Donanma (Navy) yöntemi ile tahmini vücut yağ oranı
 */
export function calculateNavyBodyFat(params: {
  sex: 'male' | 'female';
  heightCm: number;
  neckCm: number;
  waistCm: number;
  hipCm?: number;
}): number {
  const { sex, heightCm, neckCm, waistCm, hipCm = 0 } = params;
  if (![heightCm, neckCm, waistCm, hipCm].every(Number.isFinite) ||
      heightCm <= 0 || neckCm <= 0 || waistCm <= neckCm) return 0;

  if (sex === 'male') {
    const bf =
      495 / (1.0324 - 0.19077 * Math.log10(waistCm - neckCm) + 0.15456 * Math.log10(heightCm)) -
      450;
    return Math.max(3, Math.min(55, Math.round(bf * 10) / 10));
  }

  if (waistCm + hipCm <= neckCm) return 0;
  const bf =
    495 /
      (1.29579 - 0.35004 * Math.log10(waistCm + hipCm - neckCm) + 0.221 * Math.log10(heightCm)) -
    450;
  return Math.max(8, Math.min(60, Math.round(bf * 10) / 10));
}

/**
 * Plaka hesaplayıcı (bar ağırlığı çıkarılıp tek tarafa takılacak plakalar)
 */
export function calculatePlates(
  targetWeightKg: number,
  barWeightKg = 20,
  availablePlates: number[] = [25, 20, 15, 10, 5, 2.5, 1.25],
): { perSide: { plate: number; count: number }[]; remainderKg: number; achievableTotalKg: number } {
  if (!Number.isFinite(targetWeightKg) || !Number.isFinite(barWeightKg) || barWeightKg < 0) {
    return { perSide: [], remainderKg: 0, achievableTotalKg: 0 };
  }
  const plates = availablePlates.filter((plate) => Number.isFinite(plate) && plate > 0).sort((a, b) => b - a);
  if (targetWeightKg <= barWeightKg) {
    return { perSide: [], remainderKg: 0, achievableTotalKg: targetWeightKg < barWeightKg ? 0 : barWeightKg };
  }

  let remainingPerSide = (targetWeightKg - barWeightKg) / 2;
  const perSide: { plate: number; count: number }[] = [];

  for (const plate of plates) {
    const count = Math.floor((remainingPerSide + 0.0001) / plate);
    if (count > 0) {
      perSide.push({ plate, count });
      remainingPerSide -= count * plate;
    }
  }

  const remainderKg = Math.round(remainingPerSide * 2 * 100) / 100;
  const achievableTotalKg = Math.round((targetWeightKg - remainderKg) * 100) / 100;
  return { perSide, remainderKg, achievableTotalKg };
}

/**
 * Son 7 gün içerisindeki kas bazlı yorgunluk / toparlanma skoru (0 = dinlenmiş, 100 = çok yüklü)
 */
export function computeMuscleFatigue(
  sessions: WorkoutSession[],
  exercisePrimaryMap: Record<string, MuscleRegionId[]>,
  exerciseSecondaryMap: Record<string, MuscleRegionId[]>,
  nowMs: number = Date.now(),
): Record<MuscleRegionId, { sets7d: number; fatiguePct: number; statusTr: string }> {
  const result = {} as Record<MuscleRegionId, { sets7d: number; fatiguePct: number; statusTr: string }>;

  (Object.keys(MUSCLE_MAP) as MuscleRegionId[]).forEach((m) => {
    result[m] = { sets7d: 0, fatiguePct: 0, statusTr: 'Tam Dinlenmiş' };
  });

  const sevenDaysMs = 7 * 24 * 60 * 60 * 1000;

  for (const session of sessions) {
    const sessionMs = new Date(session.date).getTime();
    const ageMs = nowMs - sessionMs;
    if (Number.isNaN(ageMs) || ageMs < 0 || ageMs > sevenDaysMs) continue;

    for (const ex of session.exercises) {
      const completedSets = ex.sets.filter((s) => s.completed && !s.isWarmup).length;
      if (completedSets === 0) continue;

      const primaries = exercisePrimaryMap[ex.exerciseId] ?? [];
      const secondaries = exerciseSecondaryMap[ex.exerciseId] ?? [];

      for (const m of primaries) {
        const recHours = MUSCLE_MAP[m]?.recoveryHours ?? 48;
        const decay = Math.max(0.15, 1 - ageMs / (recHours * 2.2 * 3600 * 1000));
        result[m].sets7d += completedSets;
        result[m].fatiguePct = Math.min(100, Math.round(result[m].fatiguePct + completedSets * 11 * decay));
      }

      for (const m of secondaries) {
        const recHours = MUSCLE_MAP[m]?.recoveryHours ?? 48;
        const decay = Math.max(0.1, 1 - ageMs / (recHours * 2.2 * 3600 * 1000));
        result[m].sets7d += Math.round(completedSets * 0.5 * 10) / 10;
        result[m].fatiguePct = Math.min(100, Math.round(result[m].fatiguePct + completedSets * 5 * decay));
      }
    }
  }

  (Object.keys(result) as MuscleRegionId[]).forEach((m) => {
    const pct = result[m].fatiguePct;
    if (pct >= 70) result[m].statusTr = 'Yüksek Yorgunluk';
    else if (pct >= 35) result[m].statusTr = 'Toparlanıyor';
    else if (pct > 0) result[m].statusTr = 'Hafif Yüklü';
    else result[m].statusTr = 'Tam Dinlenmiş';
  });

  return result;
}
