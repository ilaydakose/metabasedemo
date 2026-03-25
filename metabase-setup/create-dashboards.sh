#!/bin/bash
# MKK Demo - Dashboard Oluşturma Scripti
# Kullanım: ./metabase-setup/create-dashboards.sh

set -e

METABASE_URL="${METABASE_URL:-http://localhost:3000}"

# Session bilgilerini oku
if [ -f /tmp/metabase-session.txt ]; then
    SESSION=$(cat /tmp/metabase-session.txt)
else
    echo "Önce setup-metabase.sh çalıştırın."
    exit 1
fi

if [ -f /tmp/metabase-db-id.txt ]; then
    DB_ID=$(cat /tmp/metabase-db-id.txt)
else
    echo "Veritabanı ID bulunamadı. Önce setup-metabase.sh çalıştırın."
    exit 1
fi

AUTH="X-Metabase-Session: ${SESSION}"

echo "========================================="
echo "  MKK Demo - Dashboard'lar Oluşturuluyor"
echo "========================================="

# Yardımcı fonksiyon: SQL sorgusu ile kart oluştur
create_card() {
    local name="$1"
    local sql="$2"
    local display="$3"
    local collection_id="$4"

    RESPONSE=$(curl -s -X POST "${METABASE_URL}/api/card" \
        -H "${AUTH}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${name}\",
            \"dataset_query\": {
                \"type\": \"native\",
                \"native\": {\"query\": \"${sql}\"},
                \"database\": ${DB_ID}
            },
            \"display\": \"${display}\",
            \"visualization_settings\": {},
            \"collection_id\": ${collection_id}
        }")

    CARD_ID=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)
    echo "$CARD_ID"
}

# Yardımcı fonksiyon: Dashboard oluştur
create_dashboard() {
    local name="$1"
    local description="$2"
    local collection_id="$3"

    RESPONSE=$(curl -s -X POST "${METABASE_URL}/api/dashboard" \
        -H "${AUTH}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"${name}\",
            \"description\": \"${description}\",
            \"collection_id\": ${collection_id}
        }")

    DASH_ID=$(echo "$RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)
    echo "$DASH_ID"
}

# Yardımcı fonksiyon: Dashboard'a kart ekle
add_card_to_dashboard() {
    local dash_id="$1"
    local card_id="$2"
    local row="$3"
    local col="$4"
    local width="$5"
    local height="$6"

    curl -s -X POST "${METABASE_URL}/api/dashboard/${dash_id}/cards" \
        -H "${AUTH}" \
        -H "Content-Type: application/json" \
        -d "{
            \"cardId\": ${card_id},
            \"row\": ${row},
            \"col\": ${col},
            \"size_x\": ${width},
            \"size_y\": ${height}
        }" > /dev/null 2>&1
}

# Koleksiyon oluştur
echo ""
echo "Koleksiyon oluşturuluyor..."
COLLECTION_RESPONSE=$(curl -s -X POST "${METABASE_URL}/api/collection" \
    -H "${AUTH}" \
    -H "Content-Type: application/json" \
    -d '{"name": "MKK Demo Dashboard'"'"'ları", "description": "MKK Demo ortamı için oluşturulmuş dashboard ve sorgular"}')
COLLECTION_ID=$(echo "$COLLECTION_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)

if [ -z "$COLLECTION_ID" ]; then
    echo "  ⚠ Koleksiyon oluşturulamadı, varsayılan kullanılacak."
    COLLECTION_ID="null"
fi
echo "  ✓ Koleksiyon oluşturuldu (ID: ${COLLECTION_ID})"

# ============================================================
# DASHBOARD 1: PİYASA GENEL GÖRÜNÜM
# ============================================================
echo ""
echo "Dashboard 1: Piyasa Genel Görünüm..."
DASH1=$(create_dashboard "Piyasa Genel Görünüm" "Günlük piyasa verileri ve işlem hacim özeti" "$COLLECTION_ID")
echo "  Dashboard ID: ${DASH1}"

# Kart 1.1: Günlük Toplam İşlem Hacmi
CARD1_1=$(create_card \
    "Günlük Toplam İşlem Tutarı" \
    "SELECT tarih, SUM(islem_tutari) as toplam_tutar FROM gunluk_islem_hacimleri GROUP BY tarih ORDER BY tarih" \
    "bar" \
    "$COLLECTION_ID")
echo "  + Günlük Toplam İşlem Tutarı (ID: ${CARD1_1})"

# Kart 1.2: En Çok İşlem Gören 10 Hisse
CARD1_2=$(create_card \
    "En Çok İşlem Gören 10 Hisse" \
    "SELECT mk.bist_kodu, SUM(g.islem_tutari) as toplam_tutar FROM gunluk_islem_hacimleri g JOIN menkul_kiymetler mk ON g.menkul_kiymet_id = mk.id WHERE mk.tur = 'Hisse Senedi' GROUP BY mk.bist_kodu ORDER BY toplam_tutar DESC LIMIT 10" \
    "bar" \
    "$COLLECTION_ID")
echo "  + En Çok İşlem Gören 10 Hisse (ID: ${CARD1_2})"

# Kart 1.3: Sektör Dağılımı
CARD1_3=$(create_card \
    "Sektör Bazlı İşlem Dağılımı" \
    "SELECT mk.sektor, SUM(g.islem_tutari) as toplam_tutar FROM gunluk_islem_hacimleri g JOIN menkul_kiymetler mk ON g.menkul_kiymet_id = mk.id WHERE mk.sektor IS NOT NULL GROUP BY mk.sektor ORDER BY toplam_tutar DESC" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Sektör Bazlı İşlem Dağılımı (ID: ${CARD1_3})"

# Kart 1.4: Piyasa Özet KPI
CARD1_4=$(create_card \
    "Piyasa Özet İstatistikleri" \
    "SELECT COUNT(DISTINCT menkul_kiymet_id) as islem_goren_mk, SUM(islem_hacmi) as toplam_hacim, SUM(islem_tutari) as toplam_tutar, SUM(islem_adedi) as toplam_islem FROM gunluk_islem_hacimleri WHERE tarih = (SELECT MAX(tarih) FROM gunluk_islem_hacimleri)" \
    "scalar" \
    "$COLLECTION_ID")
echo "  + Piyasa Özet İstatistikleri (ID: ${CARD1_4})"

# Kart 1.5: Pazar Bazlı Dağılım
CARD1_5=$(create_card \
    "Pazar Bazlı İşlem Dağılımı" \
    "SELECT mk.pazar, SUM(g.islem_tutari) as toplam_tutar, COUNT(DISTINCT mk.id) as mk_sayisi FROM gunluk_islem_hacimleri g JOIN menkul_kiymetler mk ON g.menkul_kiymet_id = mk.id WHERE mk.pazar IS NOT NULL GROUP BY mk.pazar ORDER BY toplam_tutar DESC" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Pazar Bazlı İşlem Dağılımı (ID: ${CARD1_5})"

# Dashboard'a kartları ekle
if [ -n "$DASH1" ] && [ "$DASH1" != "" ]; then
    add_card_to_dashboard "$DASH1" "$CARD1_1" 0 0 12 6
    add_card_to_dashboard "$DASH1" "$CARD1_2" 6 0 6 6
    add_card_to_dashboard "$DASH1" "$CARD1_3" 6 6 6 6
    add_card_to_dashboard "$DASH1" "$CARD1_4" 0 12 12 3
    add_card_to_dashboard "$DASH1" "$CARD1_5" 12 6 6 6
fi

# ============================================================
# DASHBOARD 2: YATIRIMCI ANALİZİ
# ============================================================
echo ""
echo "Dashboard 2: Yatırımcı Analizi..."
DASH2=$(create_dashboard "Yatırımcı Analizi" "Yatırımcı profili ve portföy dağılım analizi" "$COLLECTION_ID")
echo "  Dashboard ID: ${DASH2}"

# Kart 2.1: Yatırımcı Tip Dağılımı
CARD2_1=$(create_card \
    "Yatırımcı Tip Dağılımı" \
    "SELECT tip, COUNT(*) as sayi FROM yatirimcilar GROUP BY tip ORDER BY sayi DESC" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Yatırımcı Tip Dağılımı (ID: ${CARD2_1})"

# Kart 2.2: Şehir Bazlı Dağılım
CARD2_2=$(create_card \
    "Şehir Bazlı Yatırımcı Dağılımı" \
    "SELECT il, COUNT(*) as sayi FROM yatirimcilar WHERE il IS NOT NULL GROUP BY il ORDER BY sayi DESC LIMIT 15" \
    "bar" \
    "$COLLECTION_ID")
echo "  + Şehir Bazlı Yatırımcı Dağılımı (ID: ${CARD2_2})"

# Kart 2.3: Aylık Yeni Yatırımcı Kayıtları
CARD2_3=$(create_card \
    "Aylık Yeni Yatırımcı Kayıtları" \
    "SELECT DATE_TRUNC('month', kayit_tarihi) as ay, tip, COUNT(*) as sayi FROM yatirimcilar GROUP BY DATE_TRUNC('month', kayit_tarihi), tip ORDER BY ay" \
    "bar" \
    "$COLLECTION_ID")
echo "  + Aylık Yeni Yatırımcı Kayıtları (ID: ${CARD2_3})"

# Kart 2.4: En Büyük Portföyler
CARD2_4=$(create_card \
    "En Büyük 20 Portföy" \
    "SELECT COALESCE(y.kurum_adi, y.ad || ' ' || y.soyad) as yatirimci, y.tip, SUM(p.guncel_deger) as toplam_deger FROM portfoy_dagilimi p JOIN yatirimcilar y ON p.yatirimci_id = y.id GROUP BY y.id, yatirimci, y.tip ORDER BY toplam_deger DESC LIMIT 20" \
    "table" \
    "$COLLECTION_ID")
echo "  + En Büyük 20 Portföy (ID: ${CARD2_4})"

# Kart 2.5: Yatırımcı Tipi vs Portföy Büyüklüğü
CARD2_5=$(create_card \
    "Yatırımcı Tipi vs Ortalama Portföy Değeri" \
    "SELECT y.tip, AVG(toplam) as ort_deger, COUNT(*) as yatirimci_sayisi FROM (SELECT yatirimci_id, SUM(guncel_deger) as toplam FROM portfoy_dagilimi GROUP BY yatirimci_id) sub JOIN yatirimcilar y ON sub.yatirimci_id = y.id GROUP BY y.tip" \
    "bar" \
    "$COLLECTION_ID")
echo "  + Yatırımcı Tipi vs Portföy Değeri (ID: ${CARD2_5})"

if [ -n "$DASH2" ] && [ "$DASH2" != "" ]; then
    add_card_to_dashboard "$DASH2" "$CARD2_1" 0 0 6 6
    add_card_to_dashboard "$DASH2" "$CARD2_2" 0 6 6 6
    add_card_to_dashboard "$DASH2" "$CARD2_3" 6 0 12 6
    add_card_to_dashboard "$DASH2" "$CARD2_4" 12 0 12 8
    add_card_to_dashboard "$DASH2" "$CARD2_5" 6 6 6 6
fi

# ============================================================
# DASHBOARD 3: KURUMSAL EYLEMLER
# ============================================================
echo ""
echo "Dashboard 3: Kurumsal Eylemler..."
DASH3=$(create_dashboard "Kurumsal Eylemler" "Temettü, sermaye artırımı ve hisse bölünmesi takibi" "$COLLECTION_ID")
echo "  Dashboard ID: ${DASH3}"

# Kart 3.1: Eylem Takvimi
CARD3_1=$(create_card \
    "Kurumsal Eylem Takvimi" \
    "SELECT mk.bist_kodu, ke.eylem_turu, ke.duyuru_tarihi, ke.uygulama_tarihi, ke.oran, ke.tutar, ke.durum FROM kurumsal_eylemler ke JOIN menkul_kiymetler mk ON ke.menkul_kiymet_id = mk.id ORDER BY ke.uygulama_tarihi DESC" \
    "table" \
    "$COLLECTION_ID")
echo "  + Kurumsal Eylem Takvimi (ID: ${CARD3_1})"

# Kart 3.2: Eylem Türü Dağılımı
CARD3_2=$(create_card \
    "Eylem Türü Dağılımı" \
    "SELECT eylem_turu, COUNT(*) as sayi FROM kurumsal_eylemler GROUP BY eylem_turu ORDER BY sayi DESC" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Eylem Türü Dağılımı (ID: ${CARD3_2})"

# Kart 3.3: Aylık Temettü Dağılımı
CARD3_3=$(create_card \
    "Aylık Temettü Dağıtım Tutarı" \
    "SELECT DATE_TRUNC('month', uygulama_tarihi) as ay, SUM(tutar) as toplam_tutar FROM kurumsal_eylemler WHERE eylem_turu = 'Temettü' AND tutar IS NOT NULL GROUP BY DATE_TRUNC('month', uygulama_tarihi) ORDER BY ay" \
    "line" \
    "$COLLECTION_ID")
echo "  + Aylık Temettü Dağılımı (ID: ${CARD3_3})"

# Kart 3.4: Durum Dağılımı
CARD3_4=$(create_card \
    "Kurumsal Eylem Durum Dağılımı" \
    "SELECT durum, COUNT(*) as sayi FROM kurumsal_eylemler GROUP BY durum" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Durum Dağılımı (ID: ${CARD3_4})"

if [ -n "$DASH3" ] && [ "$DASH3" != "" ]; then
    add_card_to_dashboard "$DASH3" "$CARD3_1" 0 0 12 8
    add_card_to_dashboard "$DASH3" "$CARD3_2" 8 0 6 6
    add_card_to_dashboard "$DASH3" "$CARD3_3" 8 6 6 6
    add_card_to_dashboard "$DASH3" "$CARD3_4" 0 12 6 6
fi

# ============================================================
# DASHBOARD 4: TAKAS VE SAKLAMA
# ============================================================
echo ""
echo "Dashboard 4: Takas ve Saklama..."
DASH4=$(create_dashboard "Takas ve Saklama" "Takas hareketleri, settlement durumları ve kanal analizi" "$COLLECTION_ID")
echo "  Dashboard ID: ${DASH4}"

# Kart 4.1: Günlük Takas Hacmi
CARD4_1=$(create_card \
    "Günlük Takas Hacmi" \
    "SELECT islem_tarihi, SUM(tutar) as toplam_tutar, COUNT(*) as islem_sayisi FROM takas_hareketleri GROUP BY islem_tarihi ORDER BY islem_tarihi" \
    "line" \
    "$COLLECTION_ID")
echo "  + Günlük Takas Hacmi (ID: ${CARD4_1})"

# Kart 4.2: Takas Durum Dağılımı
CARD4_2=$(create_card \
    "Takas Durum Dağılımı" \
    "SELECT takas_durumu, COUNT(*) as sayi, SUM(tutar) as toplam_tutar FROM takas_hareketleri GROUP BY takas_durumu" \
    "pie" \
    "$COLLECTION_ID")
echo "  + Takas Durum Dağılımı (ID: ${CARD4_2})"

# Kart 4.3: Kanal Dağılımı
CARD4_3=$(create_card \
    "İşlem Kanalı Dağılımı" \
    "SELECT kanal, COUNT(*) as sayi, SUM(tutar) as toplam_tutar FROM takas_hareketleri GROUP BY kanal ORDER BY toplam_tutar DESC" \
    "bar" \
    "$COLLECTION_ID")
echo "  + İşlem Kanalı Dağılımı (ID: ${CARD4_3})"

# Kart 4.4: Hareket Türü Dağılımı
CARD4_4=$(create_card \
    "Hareket Türü Dağılımı" \
    "SELECT hareket_turu, COUNT(*) as sayi, SUM(tutar) as toplam_tutar FROM takas_hareketleri GROUP BY hareket_turu ORDER BY toplam_tutar DESC" \
    "bar" \
    "$COLLECTION_ID")
echo "  + Hareket Türü Dağılımı (ID: ${CARD4_4})"

# Kart 4.5: İptal/Başarısız Takas Oranı
CARD4_5=$(create_card \
    "Günlük İptal Takas Oranı (%)" \
    "SELECT islem_tarihi, ROUND(100.0 * SUM(CASE WHEN takas_durumu = 'İptal' THEN 1 ELSE 0 END) / COUNT(*), 2) as iptal_orani FROM takas_hareketleri GROUP BY islem_tarihi ORDER BY islem_tarihi" \
    "line" \
    "$COLLECTION_ID")
echo "  + Günlük İptal Takas Oranı (ID: ${CARD4_5})"

if [ -n "$DASH4" ] && [ "$DASH4" != "" ]; then
    add_card_to_dashboard "$DASH4" "$CARD4_1" 0 0 12 6
    add_card_to_dashboard "$DASH4" "$CARD4_2" 6 0 6 6
    add_card_to_dashboard "$DASH4" "$CARD4_3" 6 6 6 6
    add_card_to_dashboard "$DASH4" "$CARD4_4" 12 0 6 6
    add_card_to_dashboard "$DASH4" "$CARD4_5" 12 6 6 6
fi

echo ""
echo "========================================="
echo "  ✓ Dashboard'lar Oluşturuldu!"
echo "========================================="
echo ""
echo "  Dashboard 1: Piyasa Genel Görünüm (ID: ${DASH1})"
echo "  Dashboard 2: Yatırımcı Analizi (ID: ${DASH2})"
echo "  Dashboard 3: Kurumsal Eylemler (ID: ${DASH3})"
echo "  Dashboard 4: Takas ve Saklama (ID: ${DASH4})"
echo ""
echo "  Metabase'de görüntüleyin: ${METABASE_URL}"
echo ""
echo "  Sonraki adım: ./metabase-setup/enable-embedding.sh"

# Dashboard ID'leri kaydet
echo "${DASH1},${DASH2},${DASH3},${DASH4}" > /tmp/metabase-dashboard-ids.txt
