#!/usr/bin/env python3
"""
MKK Demo Veritabanı - Örnek Veri Üretici
Merkezi Kayıt Kuruluşu Metabase Demo Ortamı için
gerçekçi Türk sermaye piyasası verisi üretir.
"""

import random
import math
import os
from datetime import date, timedelta
from faker import Faker

fake = Faker("tr_TR")
random.seed(42)
Faker.seed(42)

OUTPUT_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "db", "02-seed-data.sql")

# ============================================================
# SABIT VERİLER
# ============================================================

HISSELER = [
    ("TRATHYAO91M5", "THYAO", "Türk Hava Yolları A.O.", "Ulaştırma", "BIST 30", 290.0),
    ("TRAGARAN91N1", "GARAN", "Türkiye Garanti Bankası A.Ş.", "Bankacılık", "BIST 30", 125.0),
    ("TRAASELS91H2", "ASELS", "Aselsan Elektronik Sanayi A.Ş.", "Savunma", "BIST 30", 58.0),
    ("TRASISEW91Q3", "SISE", "Türkiye Şişe ve Cam Fabrikaları A.Ş.", "Cam", "BIST 30", 48.0),
    ("TRAEREGL91G3", "EREGL", "Ereğli Demir ve Çelik Fabrikaları A.Ş.", "Demir Çelik", "BIST 30", 52.0),
    ("TRATUPRS91E8", "TUPRS", "Tüpraş Türkiye Petrol Rafineleri A.Ş.", "Enerji", "BIST 30", 175.0),
    ("TRASAHOL91E4", "SAHOL", "Hacı Ömer Sabancı Holding A.Ş.", "Holding", "BIST 30", 82.0),
    ("TRAKCHOL91Q8", "KCHOL", "Koç Holding A.Ş.", "Holding", "BIST 30", 195.0),
    ("TRAAKBNK91N6", "AKBNK", "Akbank T.A.Ş.", "Bankacılık", "BIST 30", 62.0),
    ("TRAYKBNK91N6", "YKBNK", "Yapı ve Kredi Bankası A.Ş.", "Bankacılık", "BIST 30", 32.0),
    ("TRAARCLK91H5", "ARCLK", "Arçelik A.Ş.", "Dayanıklı Tüketim", "BIST 30", 175.0),
    ("TRABIMAS91Q3", "BIMAS", "BİM Birleşik Mağazalar A.Ş.", "Perakende", "BIST 30", 620.0),
    ("TRAPGSUS91Q3", "PGSUS", "Pegasus Hava Taşımacılığı A.Ş.", "Ulaştırma", "BIST 30", 850.0),
    ("TRAFROTO91H3", "FROTO", "Ford Otomotiv Sanayi A.Ş.", "Otomotiv", "BIST 30", 1100.0),
    ("TRATCELL91M1", "TCELL", "Turkcell İletişim Hizmetleri A.Ş.", "Telekomünikasyon", "BIST 30", 95.0),
    ("TRATOASO91H3", "TOASO", "Tofaş Türk Otomobil Fabrikası A.Ş.", "Otomotiv", "BIST 30", 280.0),
    ("TRAEKGYO91Q3", "EKGYO", "Emlak Konut GYO A.Ş.", "Gayrimenkul", "BIST 30", 14.0),
    ("TRAKOZAL91Q3", "KOZAL", "Koza Altın İşletmeleri A.Ş.", "Madencilik", "BIST 30", 120.0),
    ("TRAPETKM91E1", "PETKM", "Petkim Petrokimya Holding A.Ş.", "Kimya", "BIST 30", 22.0),
    ("TRATTKOM91M4", "TTKOM", "Türk Telekomünikasyon A.Ş.", "Telekomünikasyon", "BIST 30", 42.0),
    ("TRAHALKB91E4", "HALKB", "Türkiye Halk Bankası A.Ş.", "Bankacılık", "BIST 100", 18.0),
    ("TRAVAKBN91E4", "VAKBN", "Türkiye Vakıflar Bankası A.Ş.", "Bankacılık", "BIST 100", 22.0),
    ("TRAISCTR91N2", "ISCTR", "Türkiye İş Bankası A.Ş.", "Bankacılık", "BIST 30", 16.0),
    ("TRASASA091Q3", "SASA", "SASA Polyester Sanayi A.Ş.", "Kimya", "BIST 100", 42.0),
    ("TRAENKAI91Q8", "ENKAI", "Enka İnşaat ve Sanayi A.Ş.", "İnşaat", "BIST 30", 36.0),
    ("TRATAVHL91Q3", "TAVHL", "TAV Havalimanları Holding A.Ş.", "Ulaştırma", "BIST 100", 68.0),
    ("TRAKRDMD91Q3", "KRDMD", "Kardemir Karabük Demir Çelik A.Ş.", "Demir Çelik", "BIST 100", 28.0),
    ("TRADOHOL91Q3", "DOHOL", "Doğan Şirketler Grubu Holding A.Ş.", "Holding", "BIST 100", 12.0),
    ("TRAOYAKC91Q3", "OYAKC", "Oyak Çimento Fabrikaları A.Ş.", "Çimento", "BIST 100", 38.0),
    ("TRACEMTS91Q3", "CEMTS", "Çemtaş Çelik Makina Sanayi A.Ş.", "Demir Çelik", "BIST 100", 42.0),
    ("TRAVESTL91Q3", "VESTL", "Vestel Elektronik Sanayi A.Ş.", "Teknoloji", "BIST 100", 36.0),
    ("TRAOTKAR91Q3", "OTKAR", "Otokar Otomotiv ve Savunma Sanayi A.Ş.", "Otomotiv", "BIST 100", 520.0),
    ("TRAMGROS91Q3", "MGROS", "Migros Ticaret A.Ş.", "Perakende", "BIST 100", 420.0),
    ("TRABERA091Q3", "BERA", "Bera Holding A.Ş.", "Holding", "BIST YILDIZ", 8.5),
    ("TRATSKB091Q3", "TSKB", "Türkiye Sınai Kalkınma Bankası A.Ş.", "Bankacılık", "BIST 100", 24.0),
    ("TRAAGYO091Q3", "AGYO", "Atakule GYO A.Ş.", "Gayrimenkul", "BIST YILDIZ", 6.5),
    ("TRAALBRK91Q3", "ALBRK", "Albaraka Türk Katılım Bankası A.Ş.", "Bankacılık", "BIST YILDIZ", 4.8),
    ("TRAANELE91Q3", "ANELE", "Anel Elektrik Proje Taahhüt A.Ş.", "Enerji", "BIST YILDIZ", 15.0),
    ("TRABAGFS91Q3", "BAGFS", "Bagfaş Bandırma Gübre Fabrikaları A.Ş.", "Kimya", "BIST YILDIZ", 90.0),
    ("TRABRISA91Q3", "BRISA", "Brisa Bridgestone Sabancı Lastik A.Ş.", "Otomotiv", "BIST 100", 180.0),
    ("TRACIMSA91Q3", "CIMSA", "Çimsa Çimento Sanayi A.Ş.", "Çimento", "BIST 100", 32.0),
    ("TRADOAS091Q3", "DOAS", "Doğuş Otomotiv Servis ve Ticaret A.Ş.", "Otomotiv", "BIST 100", 220.0),
    ("TRAEGEEN91Q3", "EGEEN", "Ege Endüstri ve Ticaret A.Ş.", "Otomotiv", "BIST YILDIZ", 750.0),
    ("TRAGLYHO91Q3", "GLYHO", "Global Yatırım Holding A.Ş.", "Holding", "BIST YILDIZ", 5.2),
    ("TRAGOODY91Q3", "GOODY", "Goodyear Lastikleri T.A.Ş.", "Otomotiv", "BIST YILDIZ", 85.0),
    ("TRAHEKTS91Q3", "HEKTS", "Hektaş Ticaret A.Ş.", "Kimya", "BIST 100", 56.0),
    ("TRAIPEKE91Q3", "IPEKE", "İpek Doğal Enerji A.Ş.", "Enerji", "BIST YILDIZ", 18.0),
    ("TRAKARSN91Q3", "KARSN", "Karsan Otomotiv Sanayii A.Ş.", "Otomotiv", "BIST YILDIZ", 28.0),
    ("TRALOGO091Q3", "LOGO", "Logo Yazılım Sanayi A.Ş.", "Teknoloji", "BIST 100", 145.0),
    ("TRANETAS91Q3", "NETAS", "Netaş Telekomünikasyon A.Ş.", "Teknoloji", "BIST YILDIZ", 62.0),
]

TAHVILLER = [
    ("TRT010226T18", "DİBS-0226", "Devlet İç Borçlanma Senedi 02/2026", 100.0),
    ("TRT150626T19", "DİBS-0626", "Devlet İç Borçlanma Senedi 06/2026", 100.0),
    ("TRT011226T20", "DİBS-1226", "Devlet İç Borçlanma Senedi 12/2026", 100.0),
    ("TRT150327T21", "DİBS-0327", "Devlet İç Borçlanma Senedi 03/2027", 100.0),
    ("TRT010927T22", "DİBS-0927", "Devlet İç Borçlanma Senedi 09/2027", 100.0),
    ("TRT150328T23", "DİBS-0328", "Devlet İç Borçlanma Senedi 03/2028", 100.0),
    ("TRT011228T24", "DİBS-1228", "Devlet İç Borçlanma Senedi 12/2028", 100.0),
    ("TRT150629T25", "DİBS-0629", "Devlet İç Borçlanma Senedi 06/2029", 100.0),
    ("TRT010330T26", "DİBS-0330", "Devlet İç Borçlanma Senedi 03/2030", 100.0),
    ("TRT150930T27", "DİBS-0930", "Devlet İç Borçlanma Senedi 09/2030", 100.0),
]

FONLAR = [
    ("TRGYGFON0001", "GYG-FON1", "Garanti Portföy Birinci Değişken Fon", 12.5),
    ("TRISFON00001", "IS-FON1", "İş Portföy Hisse Senedi Fonu", 8.3),
    ("TRYAPFON0001", "YAP-FON1", "Yapı Kredi Portföy Kısa Vadeli Borç. Araç. Fonu", 45.0),
    ("TRAKPFON0001", "AKP-FON1", "Ak Portföy Altın Fonu", 22.0),
    ("TRDNZFON0001", "DNZ-FON1", "Deniz Portföy Para Piyasası Fonu", 0.85),
]

SEKTORLER = [
    "Bankacılık", "Ulaştırma", "Savunma", "Cam", "Demir Çelik", "Enerji",
    "Holding", "Dayanıklı Tüketim", "Perakende", "Otomotiv", "Telekomünikasyon",
    "Gayrimenkul", "Madencilik", "Kimya", "İnşaat", "Çimento", "Teknoloji"
]

ILLER = [
    "İstanbul", "Ankara", "İzmir", "Bursa", "Antalya", "Adana", "Konya",
    "Gaziantep", "Mersin", "Kayseri", "Eskişehir", "Trabzon", "Samsun",
    "Denizli", "Malatya", "Sakarya", "Muğla", "Tekirdağ", "Manisa", "Balıkesir"
]

IL_DAGILIM = [0.35, 0.15, 0.10, 0.05, 0.04, 0.03, 0.03, 0.03, 0.02, 0.02,
              0.02, 0.02, 0.02, 0.02, 0.01, 0.01, 0.01, 0.01, 0.01, 0.01]

KURUMSAL_YATIRIMCILAR_TR = [
    "Garanti BBVA Portföy Yönetimi A.Ş.",
    "İş Portföy Yönetimi A.Ş.",
    "Yapı Kredi Portföy Yönetimi A.Ş.",
    "Ak Portföy Yönetimi A.Ş.",
    "Deniz Portföy Yönetimi A.Ş.",
    "QNB Finans Portföy Yönetimi A.Ş.",
    "Ziraat Portföy Yönetimi A.Ş.",
    "Halk Portföy Yönetimi A.Ş.",
    "Vakıf Portföy Yönetimi A.Ş.",
    "TEB Portföy Yönetimi A.Ş.",
    "Oyak Portföy Yönetimi A.Ş.",
    "Ata Portföy Yönetimi A.Ş.",
    "Allianz Hayat ve Emeklilik A.Ş.",
    "Anadolu Hayat Emeklilik A.Ş.",
    "BNP Paribas Portföy Yönetimi A.Ş.",
    "HSBC Portföy Yönetimi A.Ş.",
    "ING Portföy Yönetimi A.Ş.",
    "Maxis Portföy Yönetimi A.Ş.",
    "Tacirler Portföy Yönetimi A.Ş.",
    "Atlas Portföy Yönetimi A.Ş.",
]

YABANCI_KURUMSAL = [
    ("BlackRock Fund Advisors", "ABD"),
    ("Vanguard Group Inc.", "ABD"),
    ("HSBC Global Asset Management", "İngiltere"),
    ("JPMorgan Asset Management", "ABD"),
    ("Goldman Sachs Asset Management", "ABD"),
    ("Morgan Stanley Investment Management", "ABD"),
    ("Fidelity International", "İngiltere"),
    ("Schroders Investment Management", "İngiltere"),
    ("Aberdeen Standard Investments", "İngiltere"),
    ("Amundi Asset Management", "Fransa"),
    ("BNP Paribas Asset Management", "Fransa"),
    ("Deutsche Bank Asset Management", "Almanya"),
    ("UBS Asset Management", "İsviçre"),
    ("Credit Suisse Asset Management", "İsviçre"),
    ("Nomura Asset Management", "Japonya"),
    ("Samsung Asset Management", "Güney Kore"),
    ("Government Pension Fund Global", "Norveç"),
    ("Kuwait Investment Authority", "Kuveyt"),
    ("Qatar Investment Authority", "Katar"),
    ("Abu Dhabi Investment Authority", "BAE"),
    ("GIC Private Limited", "Singapur"),
    ("Temasek Holdings", "Singapur"),
    ("Canada Pension Plan Investment Board", "Kanada"),
    ("Norges Bank Investment Management", "Norveç"),
    ("APG Asset Management", "Hollanda"),
    ("Baillie Gifford & Co", "İngiltere"),
    ("Capital Group Companies", "ABD"),
    ("T. Rowe Price Group", "ABD"),
    ("Dimensional Fund Advisors", "ABD"),
    ("State Street Global Advisors", "ABD"),
]

EYLEM_TURLERI = ["Temettü", "Bedelli Sermaye Artırımı", "Bedelsiz Sermaye Artırımı", "Hisse Bölünmesi"]
HAREKET_TURLERI = ["Alım", "Satım", "Virman", "Teminat"]
TAKAS_DURUMLARI = ["Tamamlandı", "Beklemede", "İptal"]
KANALLAR = ["Borsa", "Tezgahüstü", "Virman"]
HESAP_TURLERI = ["Yatırım Hesabı", "Saklama Hesabı"]

# Türk resmi tatilleri (2025-2026)
TATILLER = {
    date(2025, 10, 29),  # Cumhuriyet Bayramı
    date(2025, 11, 10),  # Atatürk'ü Anma
    date(2026, 1, 1),    # Yılbaşı
    date(2026, 3, 28),   # Ramazan Bayramı (tahmini)
    date(2026, 3, 29),
    date(2026, 3, 30),
    date(2026, 4, 23),   # Ulusal Egemenlik
    date(2026, 5, 1),    # İşçi Bayramı
    date(2026, 5, 19),   # Gençlik Bayramı
}

# ============================================================
# YARDIMCI FONKSİYONLAR
# ============================================================

def escape_sql(s):
    """SQL string'i için tek tırnak escape"""
    if s is None:
        return "NULL"
    return s.replace("'", "''")

def sql_str(s):
    if s is None:
        return "NULL"
    return f"'{escape_sql(s)}'"

def sql_num(n):
    if n is None:
        return "NULL"
    return str(n)

def sql_date(d):
    if d is None:
        return "NULL"
    return f"'{d.isoformat()}'"

def is_trading_day(d):
    """Hafta içi ve tatil olmayan günler"""
    return d.weekday() < 5 and d not in TATILLER

def get_trading_days(start, end):
    """Belirli tarih aralığındaki işlem günleri"""
    days = []
    current = start
    while current <= end:
        if is_trading_day(current):
            days.append(current)
        current += timedelta(days=1)
    return days

def geometric_brownian_motion(start_price, days, mu=0.0003, sigma=0.025):
    """Geometric Brownian Motion ile fiyat simülasyonu"""
    prices = [start_price]
    for _ in range(days - 1):
        dt = 1
        drift = (mu - 0.5 * sigma**2) * dt
        shock = sigma * random.gauss(0, 1) * math.sqrt(dt)
        new_price = prices[-1] * math.exp(drift + shock)
        new_price = max(new_price, 0.01)
        prices.append(round(new_price, 4))
    return prices

def masked_tckn():
    """Maskelenmiş TCKN üret"""
    first = str(random.randint(1, 9))
    mid = "".join([str(random.randint(0, 9)) for _ in range(5)])
    return f"{first}{mid}*****"

# ============================================================
# VERİ ÜRETİMİ
# ============================================================

def generate_menkul_kiymetler():
    """Menkul kıymetler tablosu verisi"""
    rows = []
    mk_id = 1

    # Hisseler
    for isin, bist, unvan, sektor, pazar, base_price in HISSELER:
        ihrac = fake.date_between(start_date="-20y", end_date="-1y")
        rows.append((mk_id, isin, bist, unvan, "Hisse Senedi", sektor, pazar, ihrac, 1.00, "TRY", "Aktif", base_price))
        mk_id += 1

    # Tahviller
    for isin, bist, unvan, base_price in TAHVILLER:
        ihrac = fake.date_between(start_date="-3y", end_date="-6m")
        rows.append((mk_id, isin, bist, unvan, "Tahvil", "Kamu", None, ihrac, 100.00, "TRY", "Aktif", base_price))
        mk_id += 1

    # Fonlar
    for isin, bist, unvan, base_price in FONLAR:
        ihrac = fake.date_between(start_date="-10y", end_date="-1y")
        rows.append((mk_id, isin, bist, unvan, "Yatırım Fonu", "Fon", None, ihrac, 1.00, "TRY", "Aktif", base_price))
        mk_id += 1

    return rows

def generate_yatirimcilar():
    """Yatırımcılar tablosu verisi"""
    rows = []
    y_id = 1

    # Bireysel yatırımcılar (700)
    for _ in range(700):
        ad = fake.first_name()
        soyad = fake.last_name()
        il = random.choices(ILLER, weights=IL_DAGILIM, k=1)[0]
        kayit = fake.date_between(start_date="-10y", end_date="-1m")
        rows.append((y_id, f"YAT{y_id:06d}", ad, soyad, "Bireysel", masked_tckn(), None, "Türkiye", il, kayit, "Aktif"))
        y_id += 1

    # Kurumsal yatırımcılar TR (200)
    for i, kurum in enumerate(KURUMSAL_YATIRIMCILAR_TR):
        kayit = fake.date_between(start_date="-15y", end_date="-2y")
        rows.append((y_id, f"YAT{y_id:06d}", None, None, "Kurumsal", None, kurum, "Türkiye", "İstanbul", kayit, "Aktif"))
        y_id += 1

    for _ in range(180):
        kurum = fake.company()
        il = random.choices(ILLER, weights=IL_DAGILIM, k=1)[0]
        kayit = fake.date_between(start_date="-10y", end_date="-6m")
        rows.append((y_id, f"YAT{y_id:06d}", None, None, "Kurumsal", None, kurum, "Türkiye", il, kayit, "Aktif"))
        y_id += 1

    # Yabancı kurumsal (100)
    for kurum, ulke in YABANCI_KURUMSAL:
        kayit = fake.date_between(start_date="-15y", end_date="-1y")
        rows.append((y_id, f"YAT{y_id:06d}", None, None, "Yabancı Kurumsal", None, kurum, ulke, None, kayit, "Aktif"))
        y_id += 1

    for _ in range(70):
        kurum = fake.company()
        ulke = random.choice(["ABD", "İngiltere", "Almanya", "Fransa", "Japonya", "Güney Kore", "Hollanda", "İsviçre"])
        kayit = fake.date_between(start_date="-10y", end_date="-6m")
        rows.append((y_id, f"YAT{y_id:06d}", None, None, "Yabancı Kurumsal", None, kurum, ulke, None, kayit, "Aktif"))
        y_id += 1

    return rows

def generate_islem_hacimleri(menkul_kiymetler, trading_days):
    """Günlük işlem hacimleri"""
    rows = []
    row_id = 1

    for mk in menkul_kiymetler:
        mk_id = mk[0]
        base_price = mk[11]  # base_price
        tur = mk[4]
        pazar = mk[6]

        # Fiyat simülasyonu
        prices = geometric_brownian_motion(base_price, len(trading_days))

        # Hacim çarpanı (BIST 30 daha yüksek)
        if pazar == "BIST 30":
            vol_base = random.randint(5_000_000, 50_000_000)
        elif pazar == "BIST 100":
            vol_base = random.randint(1_000_000, 10_000_000)
        elif tur == "Tahvil":
            vol_base = random.randint(100_000, 2_000_000)
        elif tur == "Yatırım Fonu":
            vol_base = random.randint(50_000, 500_000)
        else:
            vol_base = random.randint(500_000, 5_000_000)

        for i, day in enumerate(trading_days):
            close = prices[i]
            daily_vol = max(0.3, random.gauss(1.0, 0.4))

            high = close * random.uniform(1.001, 1.035)
            low = close * random.uniform(0.965, 0.999)
            opn = low + (high - low) * random.random()

            volume = int(vol_base * daily_vol)
            value = round(volume * close, 2)
            trades = int(volume / random.randint(50, 500))

            rows.append((
                row_id, mk_id, day,
                round(opn, 4), round(close, 4),
                round(high, 4), round(low, 4),
                volume, value, trades
            ))
            row_id += 1

    return rows

def generate_portfoy(yatirimcilar, menkul_kiymetler, trading_days):
    """Portföy dağılımı"""
    rows = []
    row_id = 1
    last_day = trading_days[-1]

    hisse_ids = [m[0] for m in menkul_kiymetler if m[4] == "Hisse Senedi"]
    tahvil_ids = [m[0] for m in menkul_kiymetler if m[4] == "Tahvil"]
    fon_ids = [m[0] for m in menkul_kiymetler if m[4] == "Yatırım Fonu"]

    mk_prices = {m[0]: m[11] for m in menkul_kiymetler}

    used_combos = set()

    for yat in yatirimcilar:
        yat_id = yat[0]
        tip = yat[4]

        if tip == "Bireysel":
            num_holdings = random.randint(1, 8)
        elif tip == "Kurumsal":
            num_holdings = random.randint(5, 20)
        else:  # Yabancı
            num_holdings = random.randint(3, 15)

        # Rastgele menkul kıymet seç
        available = list(hisse_ids)
        if random.random() < 0.3:
            available += tahvil_ids
        if random.random() < 0.2:
            available += fon_ids

        holdings = random.sample(available, min(num_holdings, len(available)))
        hesap = random.choice(HESAP_TURLERI)

        for mk_id in holdings:
            combo = (yat_id, mk_id, hesap)
            if combo in used_combos:
                continue
            used_combos.add(combo)

            base = mk_prices.get(mk_id, 100)
            if tip == "Bireysel":
                miktar = random.randint(10, 5000)
            elif tip == "Kurumsal":
                miktar = random.randint(10000, 500000)
            else:
                miktar = random.randint(50000, 2000000)

            maliyet = base * random.uniform(0.8, 1.2)
            guncel = base * random.uniform(0.9, 1.1)

            rows.append((
                row_id, yat_id, mk_id, miktar,
                round(maliyet, 4), round(miktar * guncel, 2),
                last_day, hesap
            ))
            row_id += 1

    return rows

def generate_kurumsal_eylemler(menkul_kiymetler, trading_days):
    """Kurumsal eylemler"""
    rows = []
    row_id = 1
    hisse_mks = [m for m in menkul_kiymetler if m[4] == "Hisse Senedi"]

    for mk in hisse_mks:
        mk_id = mk[0]
        bist = mk[2]

        # %60 ihtimalle en az bir kurumsal eylem
        if random.random() < 0.6:
            num_events = random.randint(1, 3)
            for _ in range(num_events):
                eylem = random.choice(EYLEM_TURLERI)
                duyuru = random.choice(trading_days[:len(trading_days)//2])
                kayit = duyuru + timedelta(days=random.randint(15, 45))
                uygulama = kayit + timedelta(days=random.randint(5, 20))

                if eylem == "Temettü":
                    oran = round(random.uniform(0.02, 0.25), 4)
                    tutar = round(random.uniform(0.5, 15.0), 4)
                    aciklama = f"{bist} {oran*100:.1f}% brüt temettü dağıtımı"
                elif eylem == "Bedelli Sermaye Artırımı":
                    oran = round(random.uniform(0.1, 0.5), 4)
                    tutar = round(random.uniform(1.0, 10.0), 4)
                    aciklama = f"{bist} %{oran*100:.0f} oranında bedelli sermaye artırımı"
                elif eylem == "Bedelsiz Sermaye Artırımı":
                    oran = round(random.uniform(0.05, 0.30), 4)
                    tutar = None
                    aciklama = f"{bist} %{oran*100:.0f} oranında bedelsiz sermaye artırımı"
                else:
                    oran = round(random.choice([2, 4, 5, 10]), 4)
                    tutar = None
                    aciklama = f"{bist} 1:{int(oran)} hisse bölünmesi"

                durum = random.choice(["Planlandı", "Onaylandı", "Tamamlandı"])
                rows.append((
                    row_id, mk_id, eylem, duyuru, kayit, uygulama,
                    oran, tutar, "TRY", aciklama, durum
                ))
                row_id += 1

    return rows

def generate_takas_hareketleri(menkul_kiymetler, yatirimcilar, trading_days):
    """Takas hareketleri"""
    rows = []
    row_id = 1
    yat_ids = [y[0] for y in yatirimcilar]
    mk_prices = {m[0]: m[11] for m in menkul_kiymetler}
    hisse_ids = [m[0] for m in menkul_kiymetler if m[4] == "Hisse Senedi"]

    for day in trading_days:
        # Her gün 200-500 takas hareketi
        num_trades = random.randint(200, 500)
        for _ in range(num_trades):
            mk_id = random.choice(hisse_ids)
            base_price = mk_prices.get(mk_id, 100)
            price = base_price * random.uniform(0.95, 1.05)
            miktar = random.randint(10, 10000)
            tutar = round(miktar * price, 2)

            gonderen = random.choice(yat_ids)
            alan = random.choice(yat_ids)
            while alan == gonderen:
                alan = random.choice(yat_ids)

            hareket = random.choices(HAREKET_TURLERI, weights=[40, 40, 15, 5], k=1)[0]
            kanal = random.choices(KANALLAR, weights=[75, 15, 10], k=1)[0]
            durum = random.choices(TAKAS_DURUMLARI, weights=[92, 5, 3], k=1)[0]

            valor = day + timedelta(days=2)
            # Valör gününü iş gününe ayarla
            while valor.weekday() >= 5:
                valor += timedelta(days=1)

            rows.append((
                row_id, f"TKS{day.strftime('%Y%m%d')}{row_id:07d}",
                mk_id, gonderen, alan,
                day, valor, miktar,
                round(price, 4), tutar,
                hareket, durum, kanal
            ))
            row_id += 1

    return rows

# ============================================================
# SQL YAZIMI
# ============================================================

def write_sql(filename, menkul_kiymetler, yatirimcilar, islem_hacimleri,
              portfoy, kurumsal_eylemler, takas):
    """Tüm verileri SQL dosyasına yaz"""
    with open(filename, "w", encoding="utf-8") as f:
        f.write("-- MKK Demo Veritabanı - Örnek Veriler\n")
        f.write("-- Otomatik üretilmiştir, düzenlemeyin.\n\n")
        f.write("\\c mkk_demo;\n\n")

        # Menkul Kıymetler
        f.write("-- MENKUL KIYMETLER\n")
        for mk in menkul_kiymetler:
            f.write(
                f"INSERT INTO menkul_kiymetler (id, isin_kodu, bist_kodu, unvan, tur, sektor, pazar, ihrac_tarihi, nominal_deger, para_birimi, durum) VALUES ("
                f"{mk[0]}, {sql_str(mk[1])}, {sql_str(mk[2])}, {sql_str(mk[3])}, {sql_str(mk[4])}, {sql_str(mk[5])}, {sql_str(mk[6])}, "
                f"{sql_date(mk[7])}, {mk[8]}, {sql_str(mk[9])}, {sql_str(mk[10])});\n"
            )
        f.write(f"SELECT setval('menkul_kiymetler_id_seq', {menkul_kiymetler[-1][0]});\n\n")

        # Yatırımcılar
        f.write("-- YATIRIMCILAR\n")
        for y in yatirimcilar:
            f.write(
                f"INSERT INTO yatirimcilar (id, yatirimci_kodu, ad, soyad, tip, tckn_vkn, kurum_adi, ulke, il, kayit_tarihi, durum) VALUES ("
                f"{y[0]}, {sql_str(y[1])}, {sql_str(y[2])}, {sql_str(y[3])}, {sql_str(y[4])}, {sql_str(y[5])}, {sql_str(y[6])}, "
                f"{sql_str(y[7])}, {sql_str(y[8])}, {sql_date(y[9])}, {sql_str(y[10])});\n"
            )
        f.write(f"SELECT setval('yatirimcilar_id_seq', {yatirimcilar[-1][0]});\n\n")

        # Günlük İşlem Hacimleri (batch insert)
        f.write("-- GÜNLÜK İŞLEM HACİMLERİ\n")
        batch_size = 500
        for i in range(0, len(islem_hacimleri), batch_size):
            batch = islem_hacimleri[i:i+batch_size]
            f.write("INSERT INTO gunluk_islem_hacimleri (id, menkul_kiymet_id, tarih, acilis_fiyati, kapanis_fiyati, en_yuksek, en_dusuk, islem_hacmi, islem_tutari, islem_adedi) VALUES\n")
            lines = []
            for r in batch:
                lines.append(
                    f"({r[0]}, {r[1]}, {sql_date(r[2])}, {r[3]}, {r[4]}, {r[5]}, {r[6]}, {r[7]}, {r[8]}, {r[9]})"
                )
            f.write(",\n".join(lines) + ";\n\n")
        f.write(f"SELECT setval('gunluk_islem_hacimleri_id_seq', {islem_hacimleri[-1][0]});\n\n")

        # Portföy Dağılımı (batch insert)
        f.write("-- PORTFÖY DAĞILIMI\n")
        for i in range(0, len(portfoy), batch_size):
            batch = portfoy[i:i+batch_size]
            f.write("INSERT INTO portfoy_dagilimi (id, yatirimci_id, menkul_kiymet_id, miktar, ortalama_maliyet, guncel_deger, son_guncelleme, hesap_turu) VALUES\n")
            lines = []
            for r in batch:
                lines.append(
                    f"({r[0]}, {r[1]}, {r[2]}, {r[3]}, {r[4]}, {r[5]}, {sql_date(r[6])}, {sql_str(r[7])})"
                )
            f.write(",\n".join(lines) + ";\n\n")
        f.write(f"SELECT setval('portfoy_dagilimi_id_seq', {portfoy[-1][0]});\n\n")

        # Kurumsal Eylemler
        f.write("-- KURUMSAL EYLEMLER\n")
        for r in kurumsal_eylemler:
            f.write(
                f"INSERT INTO kurumsal_eylemler (id, menkul_kiymet_id, eylem_turu, duyuru_tarihi, kayit_tarihi, uygulama_tarihi, oran, tutar, para_birimi, aciklama, durum) VALUES ("
                f"{r[0]}, {r[1]}, {sql_str(r[2])}, {sql_date(r[3])}, {sql_date(r[4])}, {sql_date(r[5])}, {sql_num(r[6])}, {sql_num(r[7])}, "
                f"{sql_str(r[8])}, {sql_str(r[9])}, {sql_str(r[10])});\n"
            )
        f.write(f"SELECT setval('kurumsal_eylemler_id_seq', {kurumsal_eylemler[-1][0]});\n\n")

        # Takas Hareketleri (batch insert - büyük veri)
        f.write("-- TAKAS HAREKETLERİ\n")
        batch_size_takas = 1000
        for i in range(0, len(takas), batch_size_takas):
            batch = takas[i:i+batch_size_takas]
            f.write("INSERT INTO takas_hareketleri (id, referans_no, menkul_kiymet_id, gonderen_yatirimci_id, alan_yatirimci_id, islem_tarihi, valor_tarihi, miktar, fiyat, tutar, hareket_turu, takas_durumu, kanal) VALUES\n")
            lines = []
            for r in batch:
                lines.append(
                    f"({r[0]}, {sql_str(r[1])}, {r[2]}, {r[3]}, {r[4]}, {sql_date(r[5])}, {sql_date(r[6])}, {r[7]}, {r[8]}, {r[9]}, {sql_str(r[10])}, {sql_str(r[11])}, {sql_str(r[12])})"
                )
            f.write(",\n".join(lines) + ";\n\n")
        f.write(f"SELECT setval('takas_hareketleri_id_seq', {takas[-1][0]});\n\n")

        f.write("-- Veri yükleme tamamlandı.\n")

# ============================================================
# ANA PROGRAM
# ============================================================

def main():
    print("MKK Demo Veri Üretici başlatılıyor...")

    # Tarih aralığı: 6 ay (Ekim 2025 - Mart 2026)
    start_date = date(2025, 10, 1)
    end_date = date(2026, 3, 20)
    trading_days = get_trading_days(start_date, end_date)
    print(f"  İşlem günü sayısı: {len(trading_days)}")

    # 1. Menkul Kıymetler
    print("  Menkul kıymetler üretiliyor...")
    menkul_kiymetler = generate_menkul_kiymetler()
    print(f"    → {len(menkul_kiymetler)} menkul kıymet")

    # 2. Yatırımcılar
    print("  Yatırımcılar üretiliyor...")
    yatirimcilar = generate_yatirimcilar()
    print(f"    → {len(yatirimcilar)} yatırımcı")

    # 3. Günlük İşlem Hacimleri
    print("  Günlük işlem hacimleri üretiliyor...")
    islem_hacimleri = generate_islem_hacimleri(menkul_kiymetler, trading_days)
    print(f"    → {len(islem_hacimleri)} satır")

    # 4. Portföy Dağılımı
    print("  Portföy dağılımı üretiliyor...")
    portfoy = generate_portfoy(yatirimcilar, menkul_kiymetler, trading_days)
    print(f"    → {len(portfoy)} satır")

    # 5. Kurumsal Eylemler
    print("  Kurumsal eylemler üretiliyor...")
    kurumsal_eylemler = generate_kurumsal_eylemler(menkul_kiymetler, trading_days)
    print(f"    → {len(kurumsal_eylemler)} eylem")

    # 6. Takas Hareketleri
    print("  Takas hareketleri üretiliyor (bu biraz sürebilir)...")
    takas = generate_takas_hareketleri(menkul_kiymetler, yatirimcilar, trading_days)
    print(f"    → {len(takas)} hareket")

    # SQL dosyasına yaz
    print(f"\n  SQL dosyası yazılıyor: {OUTPUT_FILE}")
    write_sql(OUTPUT_FILE, menkul_kiymetler, yatirimcilar, islem_hacimleri,
              portfoy, kurumsal_eylemler, takas)

    print("\n✓ Tamamlandı!")
    print(f"  Toplam satır: {len(menkul_kiymetler) + len(yatirimcilar) + len(islem_hacimleri) + len(portfoy) + len(kurumsal_eylemler) + len(takas)}")

if __name__ == "__main__":
    main()
