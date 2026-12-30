import React, { useMemo } from 'react';
import {
  Activity,
  ArrowRight,
  Calculator,
  Dumbbell,
  Flame,
  Play,
  Sparkles,
  Users,
} from 'lucide-react';
import { MUSCLE_GROUPS } from '../../data/muscles';
import { calculateSessionVolume, weightFromKg } from '../../lib/calculations';
import { getAllExercises, useAppStore } from '../../store/useAppStore';

export const DashboardView: React.FC = () => {
  const {
    sessions,
    programs,
    customExercises,
    externalExercises,
    activeWorkout,
    messages,
    videoReviews,
    setActiveTab,
    unit,
  } = useAppStore();

  const allExercises = useMemo(
    () => getAllExercises({ customExercises, externalExercises }),
    [customExercises, externalExercises],
  );

  const lastSession = sessions[0];
  const lastVolume = lastSession
    ? Math.round(weightFromKg(calculateSessionVolume(lastSession), unit))
    : 0;
  const pendingVideos = videoReviews.filter((v) => v.status === 'pending').length;
  const unreadMessages = messages.filter((m) => !m.read).length;

  return (
    <div className="space-y-6">
      {/* Hero Banner */}
      <div className="relative overflow-hidden rounded-3xl border border-amber-500/20 bg-gradient-to-br from-zinc-900 via-zinc-900 to-amber-950/40 p-6 md:p-8">
        <div className="relative z-10 max-w-2xl">
          <div className="inline-flex items-center gap-1.5 rounded-full border border-amber-500/30 bg-amber-500/10 px-3 py-1 text-xs font-medium text-amber-300">
            <Sparkles className="h-3.5 w-3.5" />
            Bilimsel Fitness & Koçluk Ekosistemi
          </div>
          <h1 className="mt-4 text-3xl font-extrabold tracking-tight text-white md:text-4xl">
            FocusFlow <span className="text-amber-400">Fit</span>
          </h1>
          <p className="mt-2 text-sm leading-relaxed text-zinc-300 md:text-base">
            İnsandaki <strong>{MUSCLE_GROUPS.length} ana kas bölgesi ve 60+ alt kas başı</strong>,
            bilimsel program şablonları, aşamalı yüklenme (progressive overload) motoru ve birebir koçluk sistemi tek çatı altında.
          </p>

          <div className="mt-6 flex flex-wrap gap-3">
            <button
              onClick={() => setActiveTab(activeWorkout ? 'workout' : 'programs')}
              className="inline-flex items-center gap-2 rounded-xl bg-amber-500 px-5 py-2.5 text-sm font-semibold text-zinc-950 transition hover:bg-amber-400"
            >
              <Play className="h-4 w-4 fill-current" />
              {activeWorkout ? 'Aktif Antrenmana Dön' : 'Antrenman Başlat'}
            </button>
            <button
              onClick={() => setActiveTab('anatomy')}
              className="inline-flex items-center gap-2 rounded-xl border border-zinc-700 bg-zinc-900/80 px-5 py-2.5 text-sm font-semibold text-white transition hover:border-amber-500/50"
            >
              Kas Haritasını Aç
              <ArrowRight className="h-4 w-4" />
            </button>
          </div>
        </div>
      </div>

      {/* Özet Kartlar */}
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-4">
        <button
          onClick={() => setActiveTab('exercises')}
          className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4 text-left transition hover:border-amber-500/40"
        >
          <Dumbbell className="h-5 w-5 text-amber-400" />
          <div className="mt-3 text-2xl font-extrabold text-white">{allExercises.length}+</div>
          <div className="text-xs text-zinc-400">Egzersiz Ansiklopedisi</div>
        </button>

        <button
          onClick={() => setActiveTab('anatomy')}
          className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4 text-left transition hover:border-amber-500/40"
        >
          <Activity className="h-5 w-5 text-emerald-400" />
          <div className="mt-3 text-2xl font-extrabold text-white">{MUSCLE_GROUPS.length}</div>
          <div className="text-xs text-zinc-400">Anatomik Kas Bölgesi</div>
        </button>

        <button
          onClick={() => setActiveTab('analytics')}
          className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4 text-left transition hover:border-amber-500/40"
        >
          <Flame className="h-5 w-5 text-orange-400" />
          <div className="mt-3 text-2xl font-extrabold text-white">
            {lastVolume.toLocaleString('tr-TR')} {unit}
          </div>
          <div className="text-xs text-zinc-400">Son Seans Tonajı</div>
        </button>

        <button
          onClick={() => setActiveTab('coaching')}
          className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4 text-left transition hover:border-amber-500/40"
        >
          <Users className="h-5 w-5 text-sky-400" />
          <div className="mt-3 text-2xl font-extrabold text-white">
            {pendingVideos + unreadMessages}
          </div>
          <div className="text-xs text-zinc-400">Bekleyen Video / Mesaj</div>
        </button>
      </div>

      {/* Hızlı Modüller */}
      <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
        <div
          onClick={() => setActiveTab('programs')}
          className="cursor-pointer rounded-2xl border border-zinc-800 bg-zinc-900/70 p-5 transition hover:border-amber-500/40"
        >
          <h3 className="text-base font-bold text-white">Bilimsel Programlar ({programs.length})</h3>
          <p className="mt-1.5 text-xs text-zinc-400">
            Temel 5x5 Full Body, 3x5 Kuvvet/Hipertrofi, Upper/Lower, PPL, Evde Kalistenik ve Atlet (Concurrent) şablonları.
          </p>
        </div>

        <div
          onClick={() => setActiveTab('calculators')}
          className="cursor-pointer rounded-2xl border border-zinc-800 bg-zinc-900/70 p-5 transition hover:border-amber-500/40"
        >
          <div className="flex items-center gap-2">
            <Calculator className="h-4 w-4 text-amber-400" />
            <h3 className="text-base font-bold text-white">1RM, TDEE & Yağ Oranı</h3>
          </div>
          <p className="mt-1.5 text-xs text-zinc-400">
            Epley & Brzycki 1RM tahmini, kalori/makro planlaması, Navy vücut yağ oranı ve halter plaka hesaplayıcı.
          </p>
        </div>

        <div
          onClick={() => setActiveTab('coaching')}
          className="cursor-pointer rounded-2xl border border-zinc-800 bg-zinc-900/70 p-5 transition hover:border-amber-500/40"
        >
          <h3 className="text-base font-bold text-white">Koç ↔ Sporcu Paneli</h3>
          <p className="mt-1.5 text-xs text-zinc-400">
            Kişiselleştirilmiş beslenme/supplement planı, haftalık check-in, zaman damgalı form videosu geri bildirimi ve mesajlaşma.
          </p>
        </div>
      </div>
    </div>
  );
};
