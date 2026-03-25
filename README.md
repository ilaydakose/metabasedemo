# Metabase Demo — Sermaye Piyasası Verileri

Türk sermaye piyasası verileriyle hazırlanmış, tek komutla ayağa kalkan Metabase demo ortamı. Kurumsal BI ihtiyaçlarını (raporlama, export, embedding, zamanlanmış e-posta) canlı olarak göstermek için tasarlandı.

![Metabase](https://img.shields.io/badge/Metabase-v0.52-509EE3?logo=metabase&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)

## Ne var?

- **57,000+ satir** gercekci demo veri (BIST hisseleri, yatirimcilar, takas hareketleri)
- **4 hazir dashboard** — Piyasa Gorunum, Yatirimci Analizi, Kurumsal Eylemler, Takas & Saklama
- **Interaktif filtreler** — Tarih araligi, sektor, yatirimci tipi
- **Web embedding** — Dashboard'lari herhangi bir web sayfasina JWT ile gomme ornegi
- **Otomatik kurulum** — Metabase setup, dashboard olusturma, embedding aktivasyonu scriptlerle

## Hizli Baslangic

```bash
# 1. Repo'yu klonla
git clone <repo-url>
cd demometabase

# 2. .env olustur
cp .env.example .env

# 3. Servisleri baslat
docker compose up -d
# PostgreSQL + Metabase + Embedding sunucusu ayaga kalkar
# Ilk baslatmada ~2 dk bekleyin

# 4. Metabase kurulumu (admin kullanici + veritabani baglantisi)
./metabase-setup/setup-metabase.sh

# 5. Dashboard'lari olustur
./metabase-setup/create-dashboards.sh

# 6. Embedding'i aktif et
./metabase-setup/enable-embedding.sh
# Cikan secret key'i .env dosyasindaki MB_EMBEDDING_SECRET_KEY'e yaz

# 7. Embedding sunucusunu yeniden baslat
docker compose restart embedding
```

## Erisim

| Servis | URL | Bilgi |
|--------|-----|-------|
| Metabase | http://localhost:3000 | `admin@mkk-demo.local` / `DemoMKK2024!` |
| Embedded Dashboard | http://localhost:3001 | Giris gerektirmez |
| PostgreSQL | localhost:5432 | `metabase` / `metabase123` |

> Portlar `.env` dosyasindan degistirilebilir.

## Demo Verisi

6 aylik (Ekim 2025 — Mart 2026) simule edilmis Turk sermaye piyasasi verisi:

| Tablo | Satir | Aciklama |
|-------|-------|----------|
| `menkul_kiymetler` | 65 | BIST hisseleri (THYAO, GARAN, ASELS...), tahviller, fonlar |
| `gunluk_islem_hacimleri` | ~7,800 | Gunluk OHLC fiyat + islem hacmi |
| `yatirimcilar` | 1,000 | Bireysel, kurumsal, yabanci kurumsal |
| `portfoy_dagilimi` | ~6,500 | Yatirimci bazinda pozisyonlar |
| `kurumsal_eylemler` | ~50 | Temettu, sermaye artirimlari |
| `takas_hareketleri` | ~41,000 | Takas ve saklama hareketleri (T+2) |

Fiyatlar geometric Brownian motion ile uretilmistir. Gercek BIST kodlari kullanilmis, fiyatlar tamamen simülasyondur.

## Dashboard'lar

### Piyasa Genel Gorunum
Gunluk islem hacimleri, en cok islenen hisseler, sektor dagilimi, piyasa KPI'lari. Tarih filtresi ile belirli doneme daraltilabilir.

### Yatirimci Analizi
Yatirimci tipi dagilimi (bireysel/kurumsal/yabanci), sehir bazli dagilim, en buyuk portfoyler. Yatirimci tipi filtresi mevcut.

### Kurumsal Eylemler
Temettu, bedelli/bedelsiz sermaye artirimi, hisse bolunmesi takvimleri ve durum dagilimi.

### Takas ve Saklama
Gunluk takas hacmi, durum dagilimi (tamamlandi/beklemede/iptal), kanal analizi (borsa/tezgahustu/virman). Tarih filtresi mevcut.

## Embedding

`embedding/` klasoru, Metabase dashboard'larini herhangi bir web sayfasina gommeyi gosteren minimal bir Node.js uygulamasi icerir.

**Nasil calisir:**
- Express sunucu JWT token uretir
- Token ile imzalanmis embed URL olusturulur
- Dashboard bir `<iframe>` icinde guvenli sekilde goruntulenir
- Kullanicinin Metabase'e giris yapmasi gerekmez

## E-posta ile Zamanlanmis Rapor

SMTP yapilandirilirsa Metabase, dashboard'lari PDF/CSV/XLSX eki olarak belirlenen saatlerde otomatik gonderebilir:

```bash
SMTP_USER=email@gmail.com SMTP_PASS=app_password ./metabase-setup/configure-smtp.sh
```

Gmail icin [Uygulama Sifresi](https://myaccount.google.com/apppasswords) olusturmaniz gerekir.

## Veriyi Yeniden Uretme

```bash
pip install -r seed/requirements.txt
python seed/generate_seed_data.py
# db/02-seed-data.sql yeniden uretilir
```

## Sifirdan Baslatma

```bash
docker compose down -v    # Volume'lari sil
docker compose up -d      # Temiz baslat
# Sonra adim 4-7'yi tekrarla
```

## Proje Yapisi

```
demometabase/
├── docker-compose.yml            # PostgreSQL + Metabase + Embedding
├── .env.example                  # Ortam degiskenleri sablonu
├── db/
│   ├── 01-init.sql               # Veritabani semasi (6 tablo + 2 view)
│   └── 02-seed-data.sql          # 57K satir ornek veri
├── seed/
│   ├── generate_seed_data.py     # Veri uretici (Python + Faker)
│   └── requirements.txt
├── metabase-setup/
│   ├── setup-metabase.sh         # Ilk kurulum (admin + DB)
│   ├── create-dashboards.sh      # 4 dashboard, ~19 kart
│   ├── enable-embedding.sh       # Embedding aktivasyonu
│   └── configure-smtp.sh         # E-posta yapilandirmasi
└── embedding/
    ├── Dockerfile
    ├── package.json
    ├── server.js                 # JWT signed embedding sunucusu
    └── public/
        ├── index.html            # Embedding demo sayfasi
        └── style.css
```

## Notlar

- **XML Export:** Metabase native XML desteklemez. CSV, XLSX, JSON, PDF desteklenir. JSON ciktisi ayni yapilandirilmis veriyi saglar.
- **Veri Hacmi:** Metabase milyonlarca satiri rahatlikla yonetir. Export limiti varsayilan 1M satir, `MB_ATTACHMENT_ROW_LIMIT` ile ayarlanabilir.
- **Embedding:** Bu demo Static Embedding (ucretsiz) kullanir. Pro/Enterprise surumde Interactive Embedding da mevcuttur.
- **Surekle-Birak:** Metabase arayuzunde dashboard'lar surekle-birak ile duzenlenebilir. Bunun icin Metabase'e giris yapip herhangi bir dashboard'u edit moduna alin.

## Lisans

MIT
