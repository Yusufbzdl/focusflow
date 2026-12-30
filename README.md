# FocusFlow Fit

Bilimsel temelli spor, anatomi, evrensel egzersiz ansiklopedisi, aşamalı yüklenme (progressive overload) ve birebir koçluk uygulaması.

## Öne Çıkan Özellikler

- **İnteraktif Kas Haritası:** Ön/arka tıklanabilir SVG insan vücut haritası; 16 ana kas bölgesi, 60+ alt kas başı, haftalık MEV/MAV/MRV set hedefleri ve son 7 günlük toparlanma ısı haritası.
- **Evrensel Egzersiz Ansiklopedisi:** Çevrimdışı çalışan kapsamlı Türkçe çekirdek veritabanı + tek tıkla **800+ açık kaynak (`free-exercise-db`) hareketi** indirip birleştirme + özel hareket oluşturma.
- **Bilimsel Program Şablonları:** Temel 5x5 Full Body, 3x5 Kuvvet/Hipertrofi, Upper/Lower, PPL, Evde Kalistenik, Atlet (Concurrent) ve özel program oluşturucu.
- **Canlı Antrenman Modu:** Set bazlı giriş, RIR, otomatik 1RM tahmini, dinlenme sayacı, plaka hesaplayıcı ve çevrimdışı kalıcı kayıt.
- **Akıllı Progresyon Motoru:** Double progression önerileri, Epley/Brzycki 1RM, tonaj ve haftalık kas hacmi analitiği.
- **Koçluk Sistemi:** Koç/Sporcu rol değiştirme, program ve makro/beslenme/supplement atama, haftalık check-in, form videosu inceleme (zaman damgalı notlar) ve mesajlaşma.
- **Hesaplayıcılar:** 1RM, TDEE/Makro, ABD Donanma (Navy) yağ oranı, halter plaka hesaplayıcı.
- **Supabase Hazır:** PostgreSQL şeması ve Row Level Security (RLS) politikaları `supabase/migrations/001_initial_schema.sql` dosyasında hazırdır.

## Kurulum & Çalıştırma

```powershell
# Bağımlılıkları yükle (PowerShell'de execution policy nedeniyle npm.cmd kullanabilirsiniz)
npm.cmd install

# Geliştirme sunucusunu başlat
npm.cmd run dev

# Tip kontrolü ve üretim derlemesi
npm.cmd run build

# Birim ve veri bütünlük testleri
npm.cmd test
```

## Ortam Değişkenleri (İsteğe Bağlı Bulut Modu)

`.env.example` dosyasını `.env` olarak kopyalayıp kendi ücretsiz Supabase proje bilgilerinizi girin. Girilmediğinde uygulama tamamen çevrimdışı/yerel depolama (Offline-First) modunda çalışır.
