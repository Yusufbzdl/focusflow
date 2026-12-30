import '../models/fitness_models.dart';

const List<WorkoutProgram> programTemplatesData = [
  WorkoutProgram(
    id: 'agirsaglam-5x5',
    name: 'Temel 5x5 Full Body',
    subtitle: '3 Gün / Hafta • Kuvvet + Hipertrofi',
    descriptionTr:
        'Tüm vücudu bileşik hareketlerle çalıştıran, her seansta kontrollü ağırlık artışı hedefleyen klasik bilimsel program.',
    level: 'beginner',
    daysPerWeek: 3,
    goalTr: 'Kuvvet ve Kas Kütlesi',
    days: [
      ProgramDay(
        id: '5x5-a',
        name: 'Gün A',
        focusTr: 'Squat • Bench • Row',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-back-squat',
            sets: 5,
            repRange: '5',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'barbell-bench-press',
            sets: 5,
            repRange: '5',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'barbell-row',
            sets: 5,
            repRange: '5',
            restSeconds: 150,
          ),
          ProgramExerciseSlot(
            exerciseId: 'face-pull',
            sets: 3,
            repRange: '12-15',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: '5x5-b',
        name: 'Gün B',
        focusTr: 'Squat • OHP • Deadlift',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-back-squat',
            sets: 5,
            repRange: '5',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'overhead-press',
            sets: 5,
            repRange: '5',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'conventional-deadlift',
            sets: 1,
            repRange: '5',
            restSeconds: 240,
          ),
          ProgramExerciseSlot(
            exerciseId: 'pull-up',
            sets: 3,
            repRange: '6-10',
            restSeconds: 120,
          ),
        ],
      ),
    ],
  ),
  WorkoutProgram(
    id: 'upper-lower-4d',
    name: 'Üst / Alt Vücut (Upper / Lower)',
    subtitle: '4 Gün / Hafta • Hipertrofi Odaklı',
    descriptionTr:
        'Her kas grubunu haftada 2 kez ideal hacimde (MAV) çalıştıran altın standart 4 günlük program.',
    level: 'intermediate',
    daysPerWeek: 4,
    goalTr: 'Maksimum Hipertrofi',
    days: [
      ProgramDay(
        id: 'ul-u1',
        name: 'Üst A (Kuvvet)',
        focusTr: 'Göğüs • Sırt • Omuz • Kol',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-bench-press',
            sets: 4,
            repRange: '6-8',
            restSeconds: 150,
          ),
          ProgramExerciseSlot(
            exerciseId: 'barbell-row',
            sets: 4,
            repRange: '8-10',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'overhead-press',
            sets: 3,
            repRange: '6-8',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lat-pulldown',
            sets: 3,
            repRange: '8-12',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'hammer-curl',
            sets: 3,
            repRange: '10-12',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: 'ul-l1',
        name: 'Alt A (Quad Odaklı)',
        focusTr: 'Ön Uyluk • Arka Uyluk • Baldır',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-back-squat',
            sets: 4,
            repRange: '6-8',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'romanian-deadlift',
            sets: 3,
            repRange: '8-10',
            restSeconds: 150,
          ),
          ProgramExerciseSlot(
            exerciseId: 'leg-extension',
            sets: 3,
            repRange: '12-15',
            restSeconds: 75,
          ),
          ProgramExerciseSlot(
            exerciseId: 'standing-calf-raise',
            sets: 4,
            repRange: '12-15',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: 'ul-u2',
        name: 'Üst B (Hacim)',
        focusTr: 'Göğüs • Dikey çekiş • Arka omuz • Kollar',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'incline-dumbbell-press',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'pull-up',
            sets: 3,
            repRange: '6-10',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'chest-supported-row',
            sets: 3,
            repRange: '8-12',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lateral-raise',
            sets: 3,
            repRange: '12-20',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'triceps-pushdown',
            sets: 2,
            repRange: '10-15',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'incline-db-curl',
            sets: 2,
            repRange: '10-15',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: 'ul-l2',
        name: 'Alt B (Arka Zincir)',
        focusTr: 'Kalça • Arka Uyluk • Tek Bacak • Baldır',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'romanian-deadlift',
            sets: 3,
            repRange: '6-10',
            restSeconds: 150,
          ),
          ProgramExerciseSlot(
            exerciseId: 'bulgarian-split-squat',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lying-leg-curl',
            sets: 3,
            repRange: '10-15',
            restSeconds: 75,
          ),
          ProgramExerciseSlot(
            exerciseId: 'hip-thrust',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'seated-calf-raise',
            sets: 3,
            repRange: '12-20',
            restSeconds: 60,
          ),
        ],
      ),
    ],
  ),
  WorkoutProgram(
    id: 'ppl-6d',
    name: 'Push / Pull / Legs (PPL)',
    subtitle: '6 Gün / Hafta • İleri Seviye',
    descriptionTr:
        'İtiş, çekiş ve bacak günlerini ayırarak yüksek haftalık hacim üreten ileri düzey program.',
    level: 'expert',
    daysPerWeek: 6,
    goalTr: 'İleri Düzey Hipertrofi',
    days: [
      ProgramDay(
        id: 'ppl-push',
        name: 'Push (İtiş)',
        focusTr: 'Göğüs • Omuz • Triceps',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-bench-press',
            sets: 4,
            repRange: '6-8',
            restSeconds: 150,
          ),
          ProgramExerciseSlot(
            exerciseId: 'incline-dumbbell-press',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lateral-raise',
            sets: 4,
            repRange: '12-15',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'triceps-pushdown',
            sets: 3,
            repRange: '10-12',
            restSeconds: 75,
          ),
        ],
      ),
      ProgramDay(
        id: 'ppl-pull',
        name: 'Pull (Çekiş)',
        focusTr: 'Sırt • Üst Sırt • Biceps',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'pull-up',
            sets: 4,
            repRange: '6-10',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'barbell-row',
            sets: 4,
            repRange: '8-10',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'face-pull',
            sets: 3,
            repRange: '15',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'barbell-curl',
            sets: 3,
            repRange: '10-12',
            restSeconds: 75,
          ),
        ],
      ),
      ProgramDay(
        id: 'ppl-legs',
        name: 'Legs (Bacak)',
        focusTr: 'Quad • Hamstring • Kalça • Baldır',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'barbell-back-squat',
            sets: 4,
            repRange: '6-8',
            restSeconds: 180,
          ),
          ProgramExerciseSlot(
            exerciseId: 'hip-thrust',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'seated-leg-curl',
            sets: 3,
            repRange: '12-15',
            restSeconds: 75,
          ),
          ProgramExerciseSlot(
            exerciseId: 'standing-calf-raise',
            sets: 4,
            repRange: '12-15',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: 'ppl-push-b',
        name: 'Push B (Hacim)',
        focusTr: 'Göğüs • Yan Omuz • Triceps',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'push-up',
            sets: 3,
            repRange: '8-15',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'dumbbell-fly',
            sets: 3,
            repRange: '10-15',
            restSeconds: 75,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lateral-raise',
            sets: 4,
            repRange: '12-20',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'overhead-triceps-ext',
            sets: 3,
            repRange: '10-15',
            restSeconds: 75,
          ),
        ],
      ),
      ProgramDay(
        id: 'ppl-pull-b',
        name: 'Pull B (Hacim)',
        focusTr: 'Sırt • Arka Omuz • Biceps',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'single-arm-db-row',
            sets: 3,
            repRange: '8-12',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lat-pulldown',
            sets: 3,
            repRange: '10-15',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'rear-delt-fly',
            sets: 3,
            repRange: '12-20',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'incline-db-curl',
            sets: 3,
            repRange: '10-15',
            restSeconds: 60,
          ),
        ],
      ),
      ProgramDay(
        id: 'ppl-legs-b',
        name: 'Legs B (Tek Bacak)',
        focusTr: 'Ön Uyluk • Arka Uyluk • Kalça • Core',
        exercises: [
          ProgramExerciseSlot(
            exerciseId: 'goblet-squat',
            sets: 3,
            repRange: '10-15',
            restSeconds: 90,
          ),
          ProgramExerciseSlot(
            exerciseId: 'bulgarian-split-squat',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'lying-leg-curl',
            sets: 3,
            repRange: '10-15',
            restSeconds: 75,
          ),
          ProgramExerciseSlot(
            exerciseId: 'hip-thrust',
            sets: 3,
            repRange: '8-12',
            restSeconds: 120,
          ),
          ProgramExerciseSlot(
            exerciseId: 'seated-calf-raise',
            sets: 3,
            repRange: '12-20',
            restSeconds: 60,
          ),
          ProgramExerciseSlot(
            exerciseId: 'pallof-press',
            sets: 2,
            repRange: '10-12',
            restSeconds: 60,
          ),
        ],
      ),
    ],
  ),
];
