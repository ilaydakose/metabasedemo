#!/bin/bash
# MKK Demo - Metabase İlk Kurulum Scripti
# Kullanım: ./metabase-setup/setup-metabase.sh

set -e

METABASE_URL="${METABASE_URL:-http://localhost:3000}"
ADMIN_EMAIL="admin@mkk-demo.local"
ADMIN_PASSWORD="DemoMKK2024!"
ADMIN_FIRST="Demo"
ADMIN_LAST="Admin"

echo "========================================="
echo "  MKK Metabase Demo - Kurulum Başlıyor"
echo "========================================="

# 1. Metabase'in hazır olmasını bekle
echo ""
echo "[1/4] Metabase başlatılması bekleniyor..."
MAX_RETRIES=60
RETRY=0
while [ $RETRY -lt $MAX_RETRIES ]; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${METABASE_URL}/api/health" 2>/dev/null || echo "000")
    if [ "$STATUS" = "200" ]; then
        echo "  ✓ Metabase hazır!"
        break
    fi
    RETRY=$((RETRY + 1))
    echo "  Bekleniyor... (${RETRY}/${MAX_RETRIES})"
    sleep 5
done

if [ $RETRY -eq $MAX_RETRIES ]; then
    echo "  ✗ Metabase başlatılamadı. Lütfen docker compose logs metabase kontrol edin."
    exit 1
fi

# 2. Setup token al
echo ""
echo "[2/4] İlk kurulum yapılıyor..."
SETUP_TOKEN=$(curl -s "${METABASE_URL}/api/session/properties" | python3 -c "import sys,json; print(json.load(sys.stdin).get('setup-token',''))" 2>/dev/null)

if [ -z "$SETUP_TOKEN" ] || [ "$SETUP_TOKEN" = "None" ]; then
    echo "  ⚠ Setup token bulunamadı. Metabase zaten kurulmuş olabilir."
    echo "  Giriş deneyelim..."

    SESSION=$(curl -s -X POST "${METABASE_URL}/api/session" \
        -H "Content-Type: application/json" \
        -d "{\"username\":\"${ADMIN_EMAIL}\",\"password\":\"${ADMIN_PASSWORD}\"}" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)

    if [ -z "$SESSION" ]; then
        echo "  ✗ Giriş yapılamadı. Kurulumu manuel tamamlayın: ${METABASE_URL}"
        exit 1
    fi
    echo "  ✓ Mevcut kuruluma giriş yapıldı."
else
    # İlk kurulum
    SETUP_RESPONSE=$(curl -s -X POST "${METABASE_URL}/api/setup" \
        -H "Content-Type: application/json" \
        -d "{
            \"token\": \"${SETUP_TOKEN}\",
            \"user\": {
                \"email\": \"${ADMIN_EMAIL}\",
                \"password\": \"${ADMIN_PASSWORD}\",
                \"first_name\": \"${ADMIN_FIRST}\",
                \"last_name\": \"${ADMIN_LAST}\",
                \"site_name\": \"MKK Demo\"
            },
            \"prefs\": {
                \"site_name\": \"MKK Demo\",
                \"site_locale\": \"tr\"
            }
        }")

    SESSION=$(echo "$SETUP_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)
    if [ -z "$SESSION" ]; then
        echo "  ✗ Kurulum başarısız. Yanıt: ${SETUP_RESPONSE}"
        exit 1
    fi
    echo "  ✓ Admin kullanıcı oluşturuldu: ${ADMIN_EMAIL}"
fi

AUTH_HEADER="X-Metabase-Session: ${SESSION}"

# 3. mkk_demo veritabanını ekle
echo ""
echo "[3/4] mkk_demo veritabanı bağlanıyor..."

# Mevcut veritabanlarını kontrol et
EXISTING_DBS=$(curl -s -H "${AUTH_HEADER}" "${METABASE_URL}/api/database")
MKK_DB_EXISTS=$(echo "$EXISTING_DBS" | python3 -c "
import sys, json
data = json.load(sys.stdin)
dbs = data if isinstance(data, list) else data.get('data', [])
for db in dbs:
    if db.get('name') == 'MKK Demo':
        print(db['id'])
        break
" 2>/dev/null)

if [ -n "$MKK_DB_EXISTS" ]; then
    echo "  ⚠ MKK Demo veritabanı zaten ekli (ID: ${MKK_DB_EXISTS})"
    DB_ID=$MKK_DB_EXISTS
else
    DB_RESPONSE=$(curl -s -X POST "${METABASE_URL}/api/database" \
        -H "${AUTH_HEADER}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"MKK Demo\",
            \"engine\": \"postgres\",
            \"details\": {
                \"host\": \"postgres\",
                \"port\": 5432,
                \"dbname\": \"mkk_demo\",
                \"user\": \"metabase\",
                \"password\": \"metabase123\",
                \"ssl\": false
            }
        }")

    DB_ID=$(echo "$DB_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null)
    if [ -z "$DB_ID" ]; then
        echo "  ✗ Veritabanı eklenemedi. Yanıt: ${DB_RESPONSE}"
        exit 1
    fi
    echo "  ✓ MKK Demo veritabanı eklendi (ID: ${DB_ID})"
fi

# 4. Schema sync bekle
echo ""
echo "[4/4] Veritabanı şeması senkronize ediliyor..."
curl -s -X POST "${METABASE_URL}/api/database/${DB_ID}/sync_schema" -H "${AUTH_HEADER}" > /dev/null 2>&1
sleep 10

echo "  ✓ Şema senkronizasyonu tamamlandı"

# Session bilgilerini kaydet
echo ""
echo "========================================="
echo "  ✓ Kurulum Tamamlandı!"
echo "========================================="
echo ""
echo "  Metabase URL  : ${METABASE_URL}"
echo "  Admin Email   : ${ADMIN_EMAIL}"
echo "  Admin Şifre   : ${ADMIN_PASSWORD}"
echo "  Veritabanı ID : ${DB_ID}"
echo ""
echo "  Sonraki adım: ./metabase-setup/create-dashboards.sh"
echo ""

# Session ve DB ID'yi dosyaya kaydet (diğer scriptler için)
echo "${SESSION}" > /tmp/metabase-session.txt
echo "${DB_ID}" > /tmp/metabase-db-id.txt
