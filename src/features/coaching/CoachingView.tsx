import React, { useState } from 'react';
import {
  CheckCheck,
  ClipboardCheck,
  MessageSquare,
  Send,
  Shield,
  Users,
  Video,
} from 'lucide-react';
import { useAppStore } from '../../store/useAppStore';

export const CoachingView: React.FC = () => {
  const {
    userRole,
    setUserRole,
    athletes,
    programs,
    videoReviews,
    messages,
    addCheckIn,
    addMessage,
    markAllMessagesRead,
    addVideoReview,
    submitVideoFeedback,
    assignProgramToAthlete,
    updateAthleteNutrition,
  } = useAppStore();

  const [subTab, setSubTab] = useState<'overview' | 'videos' | 'checkin' | 'messages'>('overview');
  const [msgText, setMsgText] = useState('');

  // Check-in formu
  const [ciWeight, setCiWeight] = useState(78.0);
  const [ciWaist, setCiWaist] = useState(83.0);
  const [ciSleep, setCiSleep] = useState(7.5);
  const [ciEnergy, setCiEnergy] = useState(8);
  const [ciStress, setCiStress] = useState(3);
  const [ciNotes, setCiNotes] = useState('');
  const [ciSuccess, setCiSuccess] = useState(false);

  // Video inceleme formu
  const [vidEx, setVidEx] = useState('Halter Bench Press');
  const [vidWeight, setVidWeight] = useState(82.5);
  const [vidReps, setVidReps] = useState(6);
  const [feedbackDrafts, setFeedbackDrafts] = useState<Record<string, string>>({});

  const unreadCount = messages.filter((m) => !m.read).length;

  const handleSendMessage = (e: React.FormEvent) => {
    e.preventDefault();
    if (!msgText.trim()) return;
    addMessage({
      senderRole: userRole,
      senderName: userRole === 'coach' ? 'Koç Emre Demir' : 'Mert Kaya',
      text: msgText.trim(),
    });
    setMsgText('');
  };

  const handleCheckInSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    addCheckIn({
      id: `ci-${Date.now()}`,
      date: new Date().toISOString(),
      weightKg: ciWeight,
      waistCm: ciWaist,
      sleepHours: ciSleep,
      energyScore: ciEnergy,
      stressScore: ciStress,
      sorenessScore: 5,
      notes: ciNotes,
    });
    setCiNotes('');
    setCiSuccess(true);
    setTimeout(() => setCiSuccess(false), 3000);
  };

  const handleUploadVideo = (e: React.FormEvent) => {
    e.preventDefault();
    addVideoReview({
      athleteId: 'ath-1',
      athleteName: 'Mert Kaya',
      exerciseName: vidEx,
      durationSec: 25,
      weightKg: vidWeight,
      reps: vidReps,
    });
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-white">
            Birebir Koçluk Sistemi
          </h1>
          <p className="mt-1 text-sm text-zinc-400">
            Program ve beslenme atama, günlük check-in, form videosu inceleme ve koç-sporcu mesajlaşma merkezi.
          </p>
        </div>

        {/* Rol Değiştirici (Demo & Test için) */}
        <div className="inline-flex items-center gap-1 rounded-xl border border-zinc-800 bg-zinc-900 p-1 text-xs">
          <Shield className="ml-2 h-3.5 w-3.5 text-amber-400" />
          <span className="mr-1 text-zinc-400">Görünüm:</span>
          <button
            onClick={() => setUserRole('athlete')}
            className={`rounded-lg px-3 py-1.5 font-medium transition ${
              userRole === 'athlete' ? 'bg-amber-500 text-zinc-950' : 'text-zinc-300 hover:text-white'
            }`}
          >
            Sporcu
          </button>
          <button
            onClick={() => setUserRole('coach')}
            className={`rounded-lg px-3 py-1.5 font-medium transition ${
              userRole === 'coach' ? 'bg-amber-500 text-zinc-950' : 'text-zinc-300 hover:text-white'
            }`}
          >
            Koç Paneli
          </button>
        </div>
      </div>

      {/* Alt Sekmeler */}
      <div className="flex flex-wrap gap-2 border-b border-zinc-800 pb-3">
        {(
          [
            ['overview', 'Sporcu & Beslenme Planı', Users],
            ['videos', 'Form Video İnceleme', Video],
            ['checkin', 'Haftalık Check-in', ClipboardCheck],
            ['messages', `Mesajlar${unreadCount ? ` (${unreadCount})` : ''}`, MessageSquare],
          ] as const
        ).map(([id, label, Icon]) => (
          <button
            key={id}
            onClick={() => {
              setSubTab(id);
              if (id === 'messages') markAllMessagesRead();
            }}
            className={`inline-flex items-center gap-1.5 rounded-lg px-3.5 py-2 text-xs font-medium transition ${
              subTab === id
                ? 'bg-amber-500 text-zinc-950'
                : 'border border-zinc-800 bg-zinc-900 text-zinc-300 hover:border-zinc-700'
            }`}
          >
            <Icon className="h-3.5 w-3.5" />
            {label}
          </button>
        ))}
      </div>

      {/* Sporcu / Beslenme / Supplement */}
      {subTab === 'overview' && (
        <div className="grid grid-cols-1 gap-5 lg:grid-cols-2">
          {athletes.map((ath) => (
            <div key={ath.id} className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
              <div className="flex items-start justify-between gap-3">
                <div>
                  <h2 className="text-lg font-bold text-white">{ath.name}</h2>
                  <p className="text-xs text-zinc-400">{ath.goalTr}</p>
                </div>
                <span
                  className={`rounded-full px-2.5 py-1 text-[11px] font-medium ${
                    ath.status === 'active'
                      ? 'bg-emerald-500/15 text-emerald-300'
                      : 'bg-amber-500/15 text-amber-300'
                  }`}
                >
                  Uyum: %{ath.compliancePct}
                </span>
              </div>

              <div className="mt-4">
                <label className="mb-1 block text-xs text-zinc-400">Atanan Antrenman Programı</label>
                <select
                  disabled={userRole !== 'coach'}
                  value={ath.assignedProgramId}
                  onChange={(e) => assignProgramToAthlete(ath.id, e.target.value)}
                  className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white disabled:opacity-70"
                >
                  {programs.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.name} ({p.daysPerWeek} gün)
                    </option>
                  ))}
                </select>
              </div>

              <div className="mt-4 grid grid-cols-2 gap-2.5 text-xs sm:grid-cols-4">
                <div className="rounded-lg border border-zinc-800 bg-zinc-950/60 p-2.5">
                  <div className="text-[10px] text-zinc-500">Kalori</div>
                  {userRole === 'coach' ? (
                    <input
                      type="number"
                      value={ath.dailyCalories}
                      onChange={(e) =>
                        updateAthleteNutrition(ath.id, {
                          dailyCalories: parseInt(e.target.value, 10) || 0,
                        })
                      }
                      className="mt-0.5 w-full bg-transparent font-bold text-amber-300 focus:outline-none"
                    />
                  ) : (
                    <div className="mt-0.5 font-bold text-amber-300">{ath.dailyCalories} kcal</div>
                  )}
                </div>
                <div className="rounded-lg border border-zinc-800 bg-zinc-950/60 p-2.5">
                  <div className="text-[10px] text-zinc-500">Protein</div>
                  <div className="mt-0.5 font-bold text-emerald-400">{ath.proteinGrams} g</div>
                </div>
                <div className="rounded-lg border border-zinc-800 bg-zinc-950/60 p-2.5">
                  <div className="text-[10px] text-zinc-500">Su Hedefi</div>
                  <div className="mt-0.5 font-bold text-sky-400">{ath.waterLiters} L</div>
                </div>
                <div className="rounded-lg border border-zinc-800 bg-zinc-950/60 p-2.5">
                  <div className="text-[10px] text-zinc-500">Adım</div>
                  <div className="mt-0.5 font-bold text-white">{ath.stepsTarget.toLocaleString('tr-TR')}</div>
                </div>
              </div>

              <div className="mt-4">
                <div className="text-[11px] font-medium text-zinc-400">Supplement Planı</div>
                <div className="mt-1.5 flex flex-wrap gap-1.5">
                  {ath.supplements.map((sup) => (
                    <span
                      key={sup}
                      className="rounded-md border border-zinc-800 bg-zinc-950 px-2 py-0.5 text-[11px] text-zinc-300"
                    >
                      {sup}
                    </span>
                  ))}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Form Video İnceleme */}
      {subTab === 'videos' && (
        <div className="space-y-4">
          {userRole === 'athlete' && (
            <form
              onSubmit={handleUploadVideo}
              className="grid grid-cols-1 gap-3 rounded-2xl border border-zinc-800 bg-zinc-900/75 p-4 sm:grid-cols-4"
            >
              <input
                value={vidEx}
                onChange={(e) => setVidEx(e.target.value)}
                placeholder="Hareket adı"
                className="rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white"
              />
              <input
                type="number"
                step="0.5"
                value={vidWeight}
                onChange={(e) => setVidWeight(parseFloat(e.target.value) || 0)}
                placeholder="Ağırlık (kg)"
                className="rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white"
              />
              <input
                type="number"
                value={vidReps}
                onChange={(e) => setVidReps(parseInt(e.target.value, 10) || 1)}
                placeholder="Tekrar"
                className="rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white"
              />
              <button
                type="submit"
                className="rounded-lg bg-amber-500 px-3 py-2 text-xs font-semibold text-zinc-950 hover:bg-amber-400"
              >
                Video Kaydı Gönder
              </button>
            </form>
          )}

          {videoReviews.map((vr) => (
            <div key={vr.id} className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <h3 className="text-base font-bold text-white">
                    {vr.exerciseName} — {vr.weightKg} kg × {vr.reps}
                  </h3>
                  <p className="text-xs text-zinc-400">
                    {vr.athleteName} • {new Date(vr.uploadedAt).toLocaleDateString('tr-TR')} • {vr.durationSec} sn
                  </p>
                </div>
                <span
                  className={`rounded-full px-2.5 py-0.5 text-[11px] font-medium ${
                    vr.status === 'reviewed'
                      ? 'bg-emerald-500/15 text-emerald-300'
                      : 'bg-amber-500/15 text-amber-300'
                  }`}
                >
                  {vr.status === 'reviewed' ? 'İncelendi' : 'Koç İncelemesi Bekliyor'}
                </span>
              </div>

              {vr.feedback && (
                <div className="mt-3 rounded-xl border border-zinc-800 bg-zinc-950/60 p-3 text-xs text-zinc-200">
                  <strong className="text-amber-300">Koç Notu:</strong> {vr.feedback}
                  {vr.cueTimestamps && vr.cueTimestamps.length > 0 && (
                    <div className="mt-2 flex flex-wrap gap-2">
                      {vr.cueTimestamps.map((c, i) => (
                        <span
                          key={i}
                          className="rounded bg-zinc-800 px-2 py-0.5 text-[11px] text-zinc-300"
                        >
                          00:{String(c.sec).padStart(2, '0')} — {c.note}
                        </span>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {userRole === 'coach' && vr.status === 'pending' && (
                <div className="mt-3 flex gap-2">
                  <input
                    value={feedbackDrafts[vr.id] ?? ''}
                    onChange={(e) =>
                      setFeedbackDrafts((prev) => ({ ...prev, [vr.id]: e.target.value }))
                    }
                    placeholder="Teknik geri bildirim yaz..."
                    className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white"
                  />
                  <button
                    onClick={() => {
                      const txt = feedbackDrafts[vr.id]?.trim();
                      if (!txt) return;
                      submitVideoFeedback(vr.id, txt, [{ sec: 10, note: 'Kontrollü eksantrik faz' }]);
                    }}
                    className="shrink-0 rounded-lg bg-emerald-500 px-4 py-2 text-xs font-semibold text-zinc-950 hover:bg-emerald-400"
                  >
                    Onayla & Gönder
                  </button>
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {/* Haftalık Check-in */}
      {subTab === 'checkin' && (
        <form
          onSubmit={handleCheckInSubmit}
          className="max-w-xl space-y-4 rounded-2xl border border-zinc-800 bg-zinc-900/75 p-6"
        >
          <h2 className="text-lg font-bold text-white">Haftalık Check-in Formu</h2>

          <div className="grid grid-cols-2 gap-3 sm:grid-cols-3">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Sabah Kilosu (kg)</label>
              <input
                type="number"
                step="0.1"
                value={ciWeight}
                onChange={(e) => setCiWeight(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Bel Çevresi (cm)</label>
              <input
                type="number"
                step="0.5"
                value={ciWaist}
                onChange={(e) => setCiWaist(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Ort. Uyku (saat)</label>
              <input
                type="number"
                step="0.5"
                value={ciSleep}
                onChange={(e) => setCiSleep(parseFloat(e.target.value) || 0)}
                className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-sm text-white"
              />
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Enerji ({ciEnergy}/10)</label>
              <input
                type="range"
                min="1"
                max="10"
                value={ciEnergy}
                onChange={(e) => setCiEnergy(parseInt(e.target.value, 10))}
                className="w-full accent-amber-500"
              />
            </div>
            <div>
              <label className="mb-1 block text-xs text-zinc-400">Stres ({ciStress}/10)</label>
              <input
                type="range"
                min="1"
                max="10"
                value={ciStress}
                onChange={(e) => setCiStress(parseInt(e.target.value, 10))}
                className="w-full accent-rose-500"
              />
            </div>
          </div>

          <div>
            <label className="mb-1 block text-xs text-zinc-400">Haftalık Notlar</label>
            <textarea
              rows={3}
              value={ciNotes}
              onChange={(e) => setCiNotes(e.target.value)}
              placeholder="Ağrı, enerji düşüşü, program geri bildirimi..."
              className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white"
            />
          </div>

          <button
            type="submit"
            className="w-full rounded-lg bg-amber-500 py-2.5 text-sm font-semibold text-zinc-950 hover:bg-amber-400"
          >
            Check-in Kaydet & Koçla Paylaş
          </button>

          {ciSuccess && (
            <p className="text-center text-xs font-medium text-emerald-400">
              Check-in başarıyla kaydedildi ve analitik grafiğine eklendi!
            </p>
          )}
        </form>
      )}

      {/* Mesajlaşma */}
      {subTab === 'messages' && (
        <div className="flex h-[460px] flex-col rounded-2xl border border-zinc-800 bg-zinc-900/75">
          <div className="flex-1 space-y-3 overflow-y-auto p-4">
            {messages.map((m) => {
              const isMine = m.senderRole === userRole;
              return (
                <div key={m.id} className={`flex ${isMine ? 'justify-end' : 'justify-start'}`}>
                  <div
                    className={`max-w-[78%] rounded-2xl px-4 py-2.5 text-xs ${
                      isMine
                        ? 'bg-amber-500 text-zinc-950'
                        : 'border border-zinc-800 bg-zinc-950 text-zinc-200'
                    }`}
                  >
                    <div className="mb-1 text-[10px] font-semibold opacity-75">{m.senderName}</div>
                    <p>{m.text}</p>
                    {m.attachmentTitle && (
                      <div className="mt-1.5 rounded bg-black/15 px-2 py-1 text-[10px]">
                        Ek: {m.attachmentTitle}
                      </div>
                    )}
                    <div className="mt-1 flex items-center justify-end gap-1 text-[9px] opacity-65">
                      {new Date(m.createdAt).toLocaleTimeString('tr-TR', {
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                      {isMine && <CheckCheck className="h-3 w-3" />}
                    </div>
                  </div>
                </div>
              );
            })}
          </div>

          <form onSubmit={handleSendMessage} className="flex gap-2 border-t border-zinc-800 p-3">
            <input
              value={msgText}
              onChange={(e) => setMsgText(e.target.value)}
              placeholder="Mesajınızı yazın..."
              className="w-full rounded-lg border border-zinc-700 bg-zinc-950 px-3 py-2 text-xs text-white focus:border-amber-500 focus:outline-none"
            />
            <button
              type="submit"
              className="inline-flex items-center gap-1.5 rounded-lg bg-amber-500 px-4 py-2 text-xs font-semibold text-zinc-950 hover:bg-amber-400"
            >
              <Send className="h-3.5 w-3.5" />
              Gönder
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
