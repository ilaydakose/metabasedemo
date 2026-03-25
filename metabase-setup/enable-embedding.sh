#!/bin/bash
# MKK Demo - Embedding Aktifleştirme Scripti
# Kullanım: ./metabase-setup/enable-embedding.sh

set -e

METABASE_URL="${METABASE_URL:-http://localhost:3000}"

# Session bilgilerini oku
if [ -f /tmp/metabase-session.txt ]; then
    SESSION=$(cat /tmp/metabase-session.txt)
else
    echo "Önce setup-metabase.sh çalıştırın."
    exit 1
fi

AUTH="X-Metabase-Session: ${SESSION}"

echo "========================================="
echo "  MKK Demo - Embedding Aktifleştiriliyor"
echo "========================================="

# 1. Embedding'i aktifleştir
echo ""
echo "[1/3] Embedding özelliği aktifleştiriliyor..."
curl -s -X PUT "${METABASE_URL}/api/setting/enable-embedding" \
    -H "${AUTH}" \
    -H "Content-Type: application/json" \
    -d '{"value": true}' > /dev/null 2>&1
echo "  ✓ Embedding aktif"

# 2. Secret key oku
echo ""
echo "[2/3] Embedding secret key alınıyor..."
SECRET_KEY=$(curl -s "${METABASE_URL}/api/setting/embedding-secret-key" \
    -H "${AUTH}" | python3 -c "import sys,json; print(json.load(sys.stdin))" 2>/dev/null)

if [ -z "$SECRET_KEY" ] || [ "$SECRET_KEY" = "None" ]; then
    echo "  Secret key bulunamadı, yeni üretiliyor..."
    # Yeni key üret
    NEW_KEY=$(python3 -c "import secrets; print(secrets.token_hex(32))")
    curl -s -X PUT "${METABASE_URL}/api/setting/embedding-secret-key" \
        -H "${AUTH}" \
        -H "Content-Type: application/json" \
        -d "{\"value\": \"${NEW_KEY}\"}" > /dev/null 2>&1
    SECRET_KEY="$NEW_KEY"
fi
echo "  ✓ Secret Key: ${SECRET_KEY}"

# 3. Dashboard'larda embedding'i aç
echo ""
echo "[3/3] Dashboard'larda embedding aktifleştiriliyor..."

if [ -f /tmp/metabase-dashboard-ids.txt ]; then
    IFS=',' read -r DASH1 DASH2 DASH3 DASH4 < /tmp/metabase-dashboard-ids.txt

    for DASH_ID in $DASH1 $DASH2 $DASH3 $DASH4; do
        if [ -n "$DASH_ID" ]; then
            curl -s -X PUT "${METABASE_URL}/api/dashboard/${DASH_ID}" \
                -H "${AUTH}" \
                -H "Content-Type: application/json" \
                -d "{\"enable_embedding\": true, \"embedding_params\": {}}" > /dev/null 2>&1
            echo "  ✓ Dashboard ${DASH_ID} embedding aktif"
        fi
    done
else
    echo "  ⚠ Dashboard ID'leri bulunamadı. Önce create-dashboards.sh çalıştırın."
fi

# .env dosyasını güncelle
echo ""
echo "========================================="
echo "  ✓ Embedding Hazır!"
echo "========================================="
echo ""
echo "  Secret Key: ${SECRET_KEY}"
echo ""
echo "  .env dosyasındaki MB_EMBEDDING_SECRET_KEY değerini güncelleyin:"
echo "  MB_EMBEDDING_SECRET_KEY=${SECRET_KEY}"
echo ""
echo "  Ardından embedding sunucusunu yeniden başlatın:"
echo "  docker compose restart embedding"
echo ""

# Secret key'i dosyaya kaydet
echo "${SECRET_KEY}" > /tmp/metabase-secret-key.txt
