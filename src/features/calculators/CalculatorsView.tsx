import React, { useState } from 'react';
import { Calculator, Flame, Percent, Scale } from 'lucide-react';
import {
  calculateNavyBodyFat,
  calculatePlates,
  calculateTDEE,
  estimate1RMBrzycki,
  estimate1RMEpley,
} from '../../lib/calculations';

export const CalculatorsView: React.FC = () => {
  // 1RM
  const [weight, setWeight] = useState(80);
  const [reps, setReps] = useState(6);
  const epley = estimate1RMEpley(weight, reps);
  const brzycki = estimate1RMBrzycki(weight, reps);

  // TDEE
  const [sex, setSex] = useState<'male' | 'female'>('male');
  const [bodyWeight, setBodyWeight] = useState(78);
  const [height, setHeight] = useState(178);
  const [age, setAge] = useState(26);
  const [activity, setActivity] = useState(1.55);
  const [goal, setGoal] = useState<'cut' | 'maintain' | 'bulk'>('bulk');
  const { bmr, tdee } = calculateTDEE({
    sex,
    weightKg: bodyWeight,
    heightCm: height,
    age,
    activityFactor: activity,
  });
  const targetCalories =
    goal === 'cut' ? tdee - 450 : goal === 'bulk' ? tdee + 300 : tdee;
  const proteinG = Math.round(bodyWeight * 2.0);
  const fatG = Math.round((targetCalories * 0.25) / 9);
  const carbG = Math.max(50, Math.round((targetCalories - proteinG * 4 - fatG * 9) / 4));

  // Navy Body Fat
  const [neck, setNeck] = useState(39);
  const [waist, setWaist] = useState(83);
  const [hip, setHip] = useState(96);
  const bodyFat = calculateNavyBodyFat({
    sex,
    heightCm: height,
    neckCm: neck,
    waistCm: waist,
    hipCm: hip,
  });

  // Plates
  const [targetBarTotal, setTargetBarTotal] = useState(120);
  const [barWeight, setBarWeight] = useState(20);
  const plateResult = calculatePlates(targetBarTotal, barWeight);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-white">
          Bilimsel Hesaplayıcılar
        </h1>
        <p className="mt-1 text-sm text-zinc-400">
          1RM tahmini, TDEE & makro planlaması, Navy vücut yağ oranı ve plaka hesaplama araçları.
        </p>
      </div>

      <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
        {/* 1RM */}
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <div className="flex items-center gap-2 text-amber-400">
            <Calculator className="h-5 w-5" />
            <h2 className="text-lg font-bold text-white">1RM (Tek Tekrar Maksimum) Hesaplayıcı</h2>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Kaldırılan Ağırlık (kg)</label>
              <input
                type="number"
                step="0.5"
                value={weight}
                onChange={(e) => setWeight(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Tekrar Sayısı</label>
              <input
                type="number"
                min="1"
                max="30"
                value={reps}
                onChange={(e) => setReps(parseInt(e.target.value, 10) || 1)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3">
            <div className="rounded-xl border border-amber-500/20 bg-amber-500/5 p-3">
              <div className="text-xs text-zinc-400">Epley Tahmini</div>
              <div className="mt-1 text-2xl font-extrabold text-amber-300">{epley} kg</div>
            </div>
            <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3">
              <div className="text-xs text-zinc-400">Brzycki Tahmini</div>
              <div className="mt-1 text-2xl font-extrabold text-white">{brzycki} kg</div>
            </div>
          </div>

          <div className="mt-4 grid grid-cols-4 gap-2 text-center text-xs">
            {[95, 90, 85, 80, 75, 70, 65, 60].map((pct) => (
              <div key={pct} className="rounded-lg border border-zinc-800 bg-zinc-950/50 py-2">
                <div className="text-[10px] text-zinc-500">%{pct}</div>
                <div className="font-semibold text-zinc-200">
                  {Math.round(epley * (pct / 100) * 2) / 2} kg
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* TDEE & Makro */}
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <div className="flex items-center gap-2 text-orange-400">
            <Flame className="h-5 w-5" />
            <h2 className="text-lg font-bold text-white">Kalori (TDEE) & Makro Planı</h2>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-4">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Cinsiyet</label>
              <select
                value={sex}
                onChange={(e) => setSex(e.target.value as 'male' | 'female')}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              >
                <option value="male">Erkek</option>
                <option value="female">Kadın</option>
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Kilo (kg)</label>
              <input
                type="number"
                value={bodyWeight}
                onChange={(e) => setBodyWeight(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Boy (cm)</label>
              <input
                type="number"
                value={height}
                onChange={(e) => setHeight(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Yaş</label>
              <input
                type="number"
                value={age}
                onChange={(e) => setAge(parseInt(e.target.value, 10) || 18)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              />
            </div>
          </div>

          <div className="mt-3 grid grid-cols-2 gap-3">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Aktivite Düzeyi</label>
              <select
                value={activity}
                onChange={(e) => setActivity(parseFloat(e.target.value))}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              >
                <option value={1.2}>Hareketsiz (1.2)</option>
                <option value={1.375}>Hafif Aktif (1-3 gün)</option>
                <option value={1.55}>Orta Aktif (3-5 gün)</option>
                <option value={1.725}>Çok Aktif (6-7 gün)</option>
              </select>
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Hedef</label>
              <select
                value={goal}
                onChange={(e) => setGoal(e.target.value as 'cut' | 'maintain' | 'bulk')}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-2.5 py-2 text-xs text-white"
              >
                <option value="cut">Yağ Yakımı (-450 kcal)</option>
                <option value="maintain">Kilo Koruma</option>
                <option value="bulk">Temiz Hacim (+300 kcal)</option>
              </select>
            </div>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3 sm:grid-cols-4">
            <div className="rounded-xl border border-amber-500/25 bg-amber-500/10 p-3 text-center">
              <div className="text-[11px] text-zinc-300">Hedef Kalori</div>
              <div className="mt-0.5 text-xl font-bold text-amber-300">{targetCalories}</div>
              <div className="text-[10px] text-zinc-400">BMR: {bmr}</div>
            </div>
            <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3 text-center">
              <div className="text-[11px] text-zinc-400">Protein</div>
              <div className="mt-0.5 text-lg font-bold text-emerald-400">{proteinG} g</div>
            </div>
            <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3 text-center">
              <div className="text-[11px] text-zinc-400">Karbonhidrat</div>
              <div className="mt-0.5 text-lg font-bold text-sky-400">{carbG} g</div>
            </div>
            <div className="rounded-xl border border-zinc-800 bg-zinc-950/60 p-3 text-center">
              <div className="text-[11px] text-zinc-400">Yağ</div>
              <div className="mt-0.5 text-lg font-bold text-rose-400">{fatG} g</div>
            </div>
          </div>
        </div>

        {/* Navy Yağ Oranı */}
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <div className="flex items-center gap-2 text-emerald-400">
            <Percent className="h-5 w-5" />
            <h2 className="text-lg font-bold text-white">ABD Donanma (Navy) Yağ Oranı</h2>
          </div>

          <div className="mt-4 grid grid-cols-3 gap-3">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Boyun (cm)</label>
              <input
                type="number"
                step="0.5"
                value={neck}
                onChange={(e) => setNeck(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Bel (cm)</label>
              <input
                type="number"
                step="0.5"
                value={waist}
                onChange={(e) => setWaist(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            {sex === 'female' ? (
              <div>
                <label className="mb-1 block text-xs text-zinc-400">Kalça (cm)</label>
                <input
                  type="number"
                  step="0.5"
                  value={hip}
                  onChange={(e) => setHip(parseFloat(e.target.value) || 0)}
                  className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
                />
              </div>
            ) : (
              <div className="flex flex-col justify-end rounded-lg border border-zinc-800 bg-zinc-950/60 p-2 text-center">
                <span className="text-[10px] text-zinc-400">Tahmini Yağ Oranı</span>
                <span className="text-xl font-bold text-emerald-400">%{bodyFat}</span>
              </div>
            )}
          </div>
          {sex === 'female' && (
            <div className="mt-3 rounded-xl border border-emerald-500/20 bg-emerald-500/10 p-3 text-center">
              <span className="text-xs text-zinc-300">Tahmini Vücut Yağ Oranı: </span>
              <strong className="text-xl text-emerald-300">%{bodyFat}</strong>
            </div>
          )}
        </div>

        {/* Plaka Hesaplayıcı */}
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
          <div className="flex items-center gap-2 text-sky-400">
            <Scale className="h-5 w-5" />
            <h2 className="text-lg font-bold text-white">Halter Plaka Hesaplayıcı</h2>
          </div>

          <div className="mt-4 grid grid-cols-2 gap-3">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Hedef Toplam (kg)</label>
              <input
                type="number"
                step="2.5"
                value={targetBarTotal}
                onChange={(e) => setTargetBarTotal(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Bar Ağırlığı (kg)</label>
              <input
                type="number"
                step="5"
                value={barWeight}
                onChange={(e) => setBarWeight(parseFloat(e.target.value) || 20)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
          </div>

          <div className="mt-4 rounded-xl border border-zinc-800 bg-zinc-950/60 p-4">
            <div className="text-xs text-zinc-400">Her bir tarafa takılacak plakalar:</div>
            <div className="mt-2 flex flex-wrap gap-2">
              {plateResult.perSide.length === 0 ? (
                <span className="text-sm text-zinc-300">Sadece boş bar ({barWeight} kg)</span>
              ) : (
                plateResult.perSide.map((p) => (
                  <span
                    key={p.plate}
                    className="rounded-lg border border-amber-500/30 bg-amber-500/15 px-3 py-1.5 text-sm font-bold text-amber-300"
                  >
                    {p.count} × {p.plate} kg
                  </span>
                ))
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
