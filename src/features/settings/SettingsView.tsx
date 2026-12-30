import React from 'react';
import { Database, Download, Moon, Sun } from 'lucide-react';
import { isSupabaseConfigured } from '../../lib/supabase';
import { useAppStore } from '../../store/useAppStore';

export const SettingsView: React.FC = () => {
  const {
    theme,
    toggleTheme,
    unit,
    setUnit,
    userRole,
    setUserRole,
    sessions,
    checkIns,
    programs,
    customExercises,
  } = useAppStore();

  const handleExportJson = () => {
    const payload = {
      exportedAt: new Date().toISOString(),
      app: 'FocusFlow Fit',
      unit,
      customExercises,
      programs,
      sessions,
      checkIns,
    };
    const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `focusflow-fit-backup-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
  };

  return (
    <div className="max-w-2xl space-y-6">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-white">Ayarlar & Veri Yönetimi</h1>
        <p className="mt-1 text-sm text-zinc-400">
          Görünüm, birim tercihleri, bulut bağlantısı ve veri yedekleme seçenekleri.
        </p>
      </div>

      <div className="space-y-4 rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
        <div className="flex items-center justify-between">
          <div>
            <div className="text-sm font-semibold text-white">Tema</div>
            <div className="text-xs text-zinc-400">Koyu / Açık arayüz modu</div>
          </div>
          <button
            onClick={toggleTheme}
            className="inline-flex items-center gap-2 rounded-lg border border-zinc-700 bg-zinc-950 px-3.5 py-2 text-xs font-medium text-white hover:border-amber-500/50"
          >
            {theme === 'dark' ? <Moon className="h-3.5 w-3.5 text-amber-400" /> : <Sun className="h-3.5 w-3.5 text-amber-400" />}
            {theme === 'dark' ? 'Koyu Tema' : 'Açık Tema'}
          </button>
        </div>

        <div className="flex items-center justify-between border-t border-zinc-800 pt-4">
          <div>
            <div className="text-sm font-semibold text-white">Ağırlık Birimi</div>
            <div className="text-xs text-zinc-400">Tüm antrenman ve grafiklerde gösterim</div>
          </div>
          <div className="flex rounded-lg border border-zinc-800 bg-zinc-950 p-1 text-xs">
            {(['kg', 'lb'] as const).map((u) => (
              <button
                key={u}
                onClick={() => setUnit(u)}
                className={`rounded px-3 py-1 font-medium uppercase ${
                  unit === u ? 'bg-amber-500 text-zinc-950' : 'text-zinc-400'
                }`}
              >
                {u}
              </button>
            ))}
          </div>
        </div>

        <div className="flex items-center justify-between border-t border-zinc-800 pt-4">
          <div>
            <div className="text-sm font-semibold text-white">Aktif Rol</div>
            <div className="text-xs text-zinc-400">Koçluk ekranındaki görünümü ve yetkileri belirler</div>
          </div>
          <div className="flex rounded-lg border border-zinc-800 bg-zinc-950 p-1 text-xs">
            <button
              onClick={() => setUserRole('athlete')}
              className={`rounded px-3 py-1 font-medium ${
                userRole === 'athlete' ? 'bg-amber-500 text-zinc-950' : 'text-zinc-400'
              }`}
            >
              Sporcu
            </button>
            <button
              onClick={() => setUserRole('coach')}
              className={`rounded px-3 py-1 font-medium ${
                userRole === 'coach' ? 'bg-amber-500 text-zinc-950' : 'text-zinc-400'
              }`}
            >
              Koç
            </button>
          </div>
        </div>
      </div>

      <div className="rounded-2xl border border-zinc-800 bg-zinc-900/75 p-5">
        <div className="flex items-center gap-2 text-sm font-semibold text-white">
          <Database className="h-4 w-4 text-amber-400" />
          Supabase Bulut Senkronizasyon Durumu
        </div>
        <p className="mt-2 text-xs leading-relaxed text-zinc-400">
          {isSupabaseConfigured
            ? 'Supabase ortam değişkenleri algılandı; bulut senkronizasyonu aktif.'
            : 'Şu anda çevrimdışı / yerel depolama (Offline-First) modunda çalışıyorsunuz. Tüm verileriniz tarayıcınızda güvenle saklanır. Bulut senkronizasyonu için .env dosyasına VITE_SUPABASE_URL ve VITE_SUPABASE_ANON_KEY ekleyebilirsiniz (SQL şeması supabase/migrations/001_initial_schema.sql içinde hazırdır).'}
        </p>

        <button
          onClick={handleExportJson}
          className="mt-4 inline-flex items-center gap-2 rounded-lg bg-amber-500 px-4 py-2 text-xs font-semibold text-zinc-950 hover:bg-amber-400"
        >
          <Download className="h-3.5 w-3.5" />
          Tüm Verilerimi JSON Olarak İndir
        </button>
      </div>
    </div>
  );
};
