-- MKK Demo Veritabanı Şeması
-- Merkezi Kayıt Kuruluşu - Metabase Demo Ortamı

-- mkk_demo veritabanını oluştur
CREATE DATABASE mkk_demo
    WITH ENCODING 'UTF8'
    LC_COLLATE = 'en_US.utf8'
    LC_CTYPE = 'en_US.utf8';

-- mkk_demo veritabanına bağlan
\c mkk_demo;

-- ============================================================
-- 1. MENKUL KIYMETLER (Securities / Instruments)
-- ============================================================
CREATE TABLE menkul_kiymetler (
    id SERIAL PRIMARY KEY,
    isin_kodu VARCHAR(12) NOT NULL UNIQUE,
    bist_kodu VARCHAR(10) NOT NULL,
    unvan VARCHAR(200) NOT NULL,
    tur VARCHAR(50) NOT NULL,           -- 'Hisse Senedi', 'Tahvil', 'Bono', 'Yatırım Fonu'
    sektor VARCHAR(100),
    pazar VARCHAR(50),                  -- 'BIST 30', 'BIST 100', 'BIST YILDIZ'
    ihrac_tarihi DATE,
    nominal_deger DECIMAL(18,2) DEFAULT 1.00,
    para_birimi VARCHAR(3) DEFAULT 'TRY',
    durum VARCHAR(20) DEFAULT 'Aktif',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_menkul_kiymetler_bist ON menkul_kiymetler(bist_kodu);
CREATE INDEX idx_menkul_kiymetler_tur ON menkul_kiymetler(tur);
CREATE INDEX idx_menkul_kiymetler_sektor ON menkul_kiymetler(sektor);

-- ============================================================
-- 2. GÜNLÜK İŞLEM HACİMLERİ (Daily Trading Volumes)
-- ============================================================
CREATE TABLE gunluk_islem_hacimleri (
    id SERIAL PRIMARY KEY,
    menkul_kiymet_id INTEGER NOT NULL REFERENCES menkul_kiymetler(id),
    tarih DATE NOT NULL,
    acilis_fiyati DECIMAL(18,4),
    kapanis_fiyati DECIMAL(18,4),
    en_yuksek DECIMAL(18,4),
    en_dusuk DECIMAL(18,4),
    islem_hacmi BIGINT,                 -- İşlem gören adet
    islem_tutari DECIMAL(18,2),         -- TL cinsinden işlem tutarı
    islem_adedi INTEGER,                -- İşlem sayısı
    UNIQUE(menkul_kiymet_id, tarih)
);

CREATE INDEX idx_islem_hacimleri_tarih ON gunluk_islem_hacimleri(tarih);
CREATE INDEX idx_islem_hacimleri_mk ON gunluk_islem_hacimleri(menkul_kiymet_id);

-- ============================================================
-- 3. YATIRIMCILAR (Investors)
-- ============================================================
CREATE TABLE yatirimcilar (
    id SERIAL PRIMARY KEY,
    yatirimci_kodu VARCHAR(20) NOT NULL UNIQUE,
    ad VARCHAR(100),
    soyad VARCHAR(100),
    tip VARCHAR(50) NOT NULL,           -- 'Bireysel', 'Kurumsal', 'Yabancı Kurumsal'
    tckn_vkn VARCHAR(11),              -- Maskelenmiş
    kurum_adi VARCHAR(200),             -- Kurumsal yatırımcılar için
    ulke VARCHAR(50) DEFAULT 'Türkiye',
    il VARCHAR(50),
    kayit_tarihi DATE,
    durum VARCHAR(20) DEFAULT 'Aktif'
);

CREATE INDEX idx_yatirimcilar_tip ON yatirimcilar(tip);
CREATE INDEX idx_yatirimcilar_il ON yatirimcilar(il);
CREATE INDEX idx_yatirimcilar_kayit ON yatirimcilar(kayit_tarihi);

-- ============================================================
-- 4. PORTFÖY DAĞILIMI (Portfolio Distribution)
-- ============================================================
CREATE TABLE portfoy_dagilimi (
    id SERIAL PRIMARY KEY,
    yatirimci_id INTEGER NOT NULL REFERENCES yatirimcilar(id),
    menkul_kiymet_id INTEGER NOT NULL REFERENCES menkul_kiymetler(id),
    miktar BIGINT NOT NULL,
    ortalama_maliyet DECIMAL(18,4),
    guncel_deger DECIMAL(18,2),
    son_guncelleme DATE,
    hesap_turu VARCHAR(50),             -- 'Yatırım Hesabı', 'Saklama Hesabı'
    UNIQUE(yatirimci_id, menkul_kiymet_id, hesap_turu)
);

CREATE INDEX idx_portfoy_yatirimci ON portfoy_dagilimi(yatirimci_id);
CREATE INDEX idx_portfoy_mk ON portfoy_dagilimi(menkul_kiymet_id);

-- ============================================================
-- 5. KURUMSAL EYLEMLER (Corporate Actions)
-- ============================================================
CREATE TABLE kurumsal_eylemler (
    id SERIAL PRIMARY KEY,
    menkul_kiymet_id INTEGER NOT NULL REFERENCES menkul_kiymetler(id),
    eylem_turu VARCHAR(100) NOT NULL,   -- 'Temettü', 'Bedelli Sermaye Artırımı', vb.
    duyuru_tarihi DATE,
    kayit_tarihi DATE,
    uygulama_tarihi DATE,
    oran DECIMAL(10,4),                 -- Ör: 0.15 = %15 temettü
    tutar DECIMAL(18,4),                -- Ör: 1.50 TL/hisse
    para_birimi VARCHAR(3) DEFAULT 'TRY',
    aciklama TEXT,
    durum VARCHAR(30) DEFAULT 'Planlandı'  -- 'Planlandı', 'Onaylandı', 'Tamamlandı'
);

CREATE INDEX idx_kurumsal_eylem_tarih ON kurumsal_eylemler(uygulama_tarihi);
CREATE INDEX idx_kurumsal_eylem_tur ON kurumsal_eylemler(eylem_turu);
CREATE INDEX idx_kurumsal_eylem_mk ON kurumsal_eylemler(menkul_kiymet_id);

-- ============================================================
-- 6. TAKAS HAREKETLERİ (Settlement / Custody Movements)
-- ============================================================
CREATE TABLE takas_hareketleri (
    id SERIAL PRIMARY KEY,
    referans_no VARCHAR(30) NOT NULL UNIQUE,
    menkul_kiymet_id INTEGER NOT NULL REFERENCES menkul_kiymetler(id),
    gonderen_yatirimci_id INTEGER REFERENCES yatirimcilar(id),
    alan_yatirimci_id INTEGER REFERENCES yatirimcilar(id),
    islem_tarihi DATE NOT NULL,
    valor_tarihi DATE NOT NULL,         -- Takas tarihi (T+2)
    miktar BIGINT NOT NULL,
    fiyat DECIMAL(18,4),
    tutar DECIMAL(18,2),
    hareket_turu VARCHAR(50),           -- 'Alım', 'Satım', 'Virman', 'Teminat'
    takas_durumu VARCHAR(30),           -- 'Beklemede', 'Tamamlandı', 'İptal'
    kanal VARCHAR(50)                   -- 'Borsa', 'Tezgahüstü', 'Virman'
);

CREATE INDEX idx_takas_islem_tarihi ON takas_hareketleri(islem_tarihi);
CREATE INDEX idx_takas_valor ON takas_hareketleri(valor_tarihi);
CREATE INDEX idx_takas_durum ON takas_hareketleri(takas_durumu);
CREATE INDEX idx_takas_mk ON takas_hareketleri(menkul_kiymet_id);

-- ============================================================
-- 7. ÖZET İSTATİSTİKLER (Summary View)
-- ============================================================
CREATE VIEW ozet_istatistikler AS
SELECT
    g.tarih,
    COUNT(DISTINCT g.menkul_kiymet_id) AS islem_goren_mk_sayisi,
    SUM(g.islem_hacmi) AS toplam_islem_hacmi,
    SUM(g.islem_tutari) AS toplam_islem_tutari,
    SUM(g.islem_adedi) AS toplam_islem_adedi,
    AVG(g.kapanis_fiyati) AS ortalama_kapanis,
    MAX(g.kapanis_fiyati) AS en_yuksek_kapanis,
    MIN(g.kapanis_fiyati) AS en_dusuk_kapanis
FROM gunluk_islem_hacimleri g
GROUP BY g.tarih
ORDER BY g.tarih DESC;

-- ============================================================
-- 8. SEKTÖR BAZLI ÖZET (Sector Summary View)
-- ============================================================
CREATE VIEW sektor_bazli_ozet AS
SELECT
    mk.sektor,
    mk.tur,
    COUNT(DISTINCT mk.id) AS menkul_kiymet_sayisi,
    SUM(g.islem_hacmi) AS toplam_hacim,
    SUM(g.islem_tutari) AS toplam_tutar,
    AVG(g.kapanis_fiyati) AS ortalama_fiyat
FROM menkul_kiymetler mk
LEFT JOIN gunluk_islem_hacimleri g ON mk.id = g.menkul_kiymet_id
GROUP BY mk.sektor, mk.tur;
