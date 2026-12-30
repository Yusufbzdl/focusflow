import { describe, expect, it } from 'vitest';
import { CORE_EXERCISES } from '../exercises';
import { MUSCLE_GROUPS } from '../muscles';
import { PROGRAM_TEMPLATES } from '../programs';

describe('Kas taksonomisi ve egzersiz veri bütünlüğü', () => {
  it('16 ana iskelet kas bölgesinin tamamı benzersiz ID ile tanımlıdır', () => {
    expect(MUSCLE_GROUPS.length).toBe(16);
    const ids = new Set(MUSCLE_GROUPS.map((m) => m.id));
    expect(ids.size).toBe(MUSCLE_GROUPS.length);
  });

  it('Her kas bölgesi için çekirdek veritabanında en az 2 birincil hareket bulunur', () => {
    for (const muscle of MUSCLE_GROUPS) {
      const count = CORE_EXERCISES.filter((ex) => ex.primaryMuscles.includes(muscle.id)).length;
      expect(count, `${muscle.id} için yetersiz hareket`).toBeGreaterThanOrEqual(2);
    }
  });

  it('Tüm program şablonlarındaki hareket IDleri veritabanında mevcuttur', () => {
    const validIds = new Set(CORE_EXERCISES.map((e) => e.id));
    for (const prog of PROGRAM_TEMPLATES) {
      for (const day of prog.days) {
        for (const slot of day.exercises) {
          expect(validIds.has(slot.exerciseId), `Bilinmeyen hareket: ${slot.exerciseId}`).toBe(true);
        }
      }
    }
  });
});
