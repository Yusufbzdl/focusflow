import {
  DifficultyLevel,
  EquipmentType,
  Exercise,
  ExerciseCategory,
  ForceType,
  MovementMechanic,
  MuscleRegionId,
} from '../types/fitness';

const FREE_EXERCISE_DB_URL =
  'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json';
const IMAGE_BASE_URL =
  'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/';

interface RawFreeExercise {
  id: string;
  name: string;
  force: string | null;
  level: string;
  mechanic: string | null;
  equipment: string | null;
  primaryMuscles: string[];
  secondaryMuscles: string[];
  instructions: string[];
  category: string;
  images?: string[];
}

function mapMuscle(raw: string): MuscleRegionId {
  const m = raw.toLowerCase();
  if (m.includes('neck')) return 'head_neck';
  if (m.includes('chest')) return 'chest';
  if (m.includes('shoulder')) return 'shoulders';
  if (m.includes('trap')) return 'upper_back';
  if (m.includes('middle back')) return 'upper_back';
  if (m.includes('lat')) return 'back';
  if (m.includes('lower back')) return 'lower_back';
  if (m.includes('bicep')) return 'biceps';
  if (m.includes('tricep')) return 'triceps';
  if (m.includes('forearm')) return 'forearms';
  if (m.includes('abdom')) return 'core';
  if (m.includes('glute')) return 'glutes';
  if (m.includes('quad')) return 'quadriceps';
  if (m.includes('hamstring')) return 'hamstrings';
  if (m.includes('adductor')) return 'adductors';
  if (m.includes('abductor')) return 'glutes';
  if (m.includes('calv')) return 'calves';
  return 'core';
}

function mapEquipment(raw: string | null): EquipmentType {
  if (!raw) return 'bodyweight';
  const e = raw.toLowerCase();
  if (e === 'barbell') return 'barbell';
  if (e === 'dumbbell') return 'dumbbell';
  if (e === 'cable') return 'cable';
  if (e === 'machine') return 'machine';
  if (e === 'body only') return 'bodyweight';
  if (e === 'kettlebells') return 'kettlebell';
  if (e === 'bands') return 'bands';
  if (e === 'e-z curl bar') return 'ez_curl_bar';
  if (e === 'medicine ball') return 'medicine_ball';
  if (e === 'exercise ball') return 'exercise_ball';
  if (e === 'foam roll') return 'foam_roll';
  return 'other';
}

function mapCategory(raw: string): ExerciseCategory {
  const c = raw.toLowerCase();
  if (c === 'powerlifting') return 'powerlifting';
  if (c === 'olympic weightlifting') return 'olympic_weightlifting';
  if (c === 'plyometrics') return 'plyometrics';
  if (c === 'stretching') return 'stretching';
  if (c === 'cardio') return 'cardio';
  if (c === 'strongman') return 'strongman';
  return 'strength';
}

function mapForce(raw: string | null): ForceType {
  if (raw === 'push') return 'push';
  if (raw === 'pull') return 'pull';
  if (raw === 'static') return 'static';
  return 'other';
}

function mapLevel(raw: string): DifficultyLevel {
  if (raw === 'intermediate') return 'intermediate';
  if (raw === 'expert') return 'expert';
  return 'beginner';
}

function mapMechanic(raw: string | null): MovementMechanic {
  return raw === 'compound' ? 'compound' : 'isolation';
}

export async function fetchWorldwideExerciseCatalog(): Promise<Exercise[]> {
  const response = await fetch(FREE_EXERCISE_DB_URL);
  if (!response.ok) {
    throw new Error(`Hareket veritabanı indirilemedi (HTTP ${response.status}).`);
  }
  const rawList = (await response.json()) as RawFreeExercise[];

  return rawList.map((raw) => {
    const primary = Array.from(new Set(raw.primaryMuscles.map(mapMuscle)));
    const secondary = Array.from(
      new Set(raw.secondaryMuscles.map(mapMuscle).filter((m) => !primary.includes(m))),
    );
    const equipment = mapEquipment(raw.equipment);

    return {
      id: `fedb-${raw.id}`,
      name: raw.name,
      nameTr: raw.name,
      aliases: [raw.id.replace(/_/g, ' ')],
      primaryMuscles: primary.length > 0 ? primary : ['core'],
      secondaryMuscles: secondary,
      equipment,
      level: mapLevel(raw.level),
      mechanic: mapMechanic(raw.mechanic),
      force: mapForce(raw.force),
      category: mapCategory(raw.category),
      environment:
        equipment === 'bodyweight' || equipment === 'bands' || equipment === 'foam_roll'
          ? 'home'
          : equipment === 'dumbbell' || equipment === 'kettlebell'
            ? 'both'
            : 'gym',
      instructionsTr: raw.instructions?.length ? raw.instructions : ['Hareketi kontrollü form ve tam eklem açıklığıyla uygulayın.'],
      imageUrl: raw.images?.[0] ? `${IMAGE_BASE_URL}${raw.images[0]}` : undefined,
      source: 'free-exercise-db',
    };
  });
}
