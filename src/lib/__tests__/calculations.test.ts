import { describe, expect, it } from 'vitest';
import {
  calculateNavyBodyFat,
  calculatePlates,
  calculateTDEE,
  computeMuscleFatigue,
  estimate1RMBrzycki,
  estimate1RMEpley,
  suggestNextTarget,
} from '../calculations';

describe('Bilimsel hesaplama motoru', () => {
  it('1RM Epley ve Brzycki formüllerini doğru hesaplar', () => {
    expect(estimate1RMEpley(100, 1)).toBe(100);
    expect(estimate1RMEpley(100, 6)).toBe(120);
    expect(estimate1RMBrzycki(100, 1)).toBe(100);
    expect(estimate1RMBrzycki(100, 6)).toBeCloseTo(116.1, 1);
  });

  it('Çift progresyon hedef önerisi üretir', () => {
    const bump = suggestNextTarget(80, 12, '8-12', 2.5);
    expect(bump.weightKg).toBe(82.5);
    expect(bump.reps).toBe(8);

    const addRep = suggestNextTarget(80, 9, '8-12', 2.5);
    expect(addRep.weightKg).toBe(80);
    expect(addRep.reps).toBe(10);
  });

  it('Mifflin-St Jeor TDEE hesaplar', () => {
    const { bmr, tdee } = calculateTDEE({
      sex: 'male',
      weightKg: 80,
      heightCm: 180,
      age: 25,
      activityFactor: 1.55,
    });
    expect(bmr).toBe(1805);
    expect(tdee).toBe(Math.round(1805 * 1.55));
  });

  it('ABD Donanma yağ oranı hesaplar', () => {
    const bf = calculateNavyBodyFat({
      sex: 'male',
      heightCm: 178,
      neckCm: 39,
      waistCm: 83,
    });
    expect(bf).toBeGreaterThan(10);
    expect(bf).toBeLessThan(20);
  });

  it('Plaka dağılımını doğru hesaplar', () => {
    const res = calculatePlates(100, 20);
    expect(res.perSide).toEqual([
      { plate: 25, count: 1 },
      { plate: 15, count: 1 },
    ]);
    expect(res.remainderKg).toBe(0);
  });

  it('Son 7 gün kas yorgunluğunu doğru hesaplar', () => {
    const now = Date.now();
    const map = computeMuscleFatigue(
      [
        {
          id: 't1',
          date: new Date(now - 2 * 3600 * 1000).toISOString(),
          dayName: 'Push',
          durationMinutes: 60,
          exercises: [
            {
              exerciseId: 'barbell-bench-press',
              exerciseName: 'Bench',
              sets: [
                { id: '1', weightKg: 80, reps: 8, completed: true },
                { id: '2', weightKg: 80, reps: 8, completed: true },
                { id: '3', weightKg: 80, reps: 8, completed: true },
              ],
            },
          ],
        },
      ],
      { 'barbell-bench-press': ['chest'] },
      { 'barbell-bench-press': ['triceps', 'shoulders'] },
      now,
    );
    expect(map.chest.sets7d).toBe(3);
    expect(map.chest.fatiguePct).toBeGreaterThan(0);
    expect(map.triceps.sets7d).toBe(1.5);
  });
});
