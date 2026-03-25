#!/bin/bash
# MKK Demo - SMTP Konfigürasyonu
# Kullanım: SMTP_USER=email@gmail.com SMTP_PASS=app_password ./metabase-setup/configure-smtp.sh
#
# Gmail kullanmak için:
# 1. Google Hesabı → Güvenlik → 2 Adımlı Doğrulama açık olmalı
# 2. Google Hesabı → Güvenlik → Uygulama Şifreleri → Yeni şifre oluştur
# 3. Oluşan 16 haneli şifreyi SMTP_PASS olarak kullan

set -e

METABASE_URL="${METABASE_URL:-http://localhost:3030}"
SMTP_HOST="${SMTP_HOST:-smtp.gmail.com}"
SMTP_PORT="${SMTP_PORT:-587}"
SMTP_USER="${SMTP_USER:-}"
SMTP_PASS="${SMTP_PASS:-}"
SMTP_FROM="${SMTP_FROM:-$SMTP_USER}"

if [ -z "$SMTP_USER" ] || [ -z "$SMTP_PASS" ]; then
    echo "Kullanım:"
    echo "  SMTP_USER=email@gmail.com SMTP_PASS=uygulama_sifresi ./metabase-setup/configure-smtp.sh"
    echo ""
    echo "Gmail Uygulama Şifresi almak için:"
    echo "  1. https://myaccount.google.com/security adresine git"
    echo "  2. 2 Adımlı Doğrulama'yı aç"
    echo "  3. Uygulama Şifreleri bölümünden yeni şifre oluştur"
    exit 1
fi

# Session
if [ -f /tmp/metabase-session.txt ]; then
    SESSION=$(cat /tmp/metabase-session.txt)
else
    echo "Önce setup-metabase.sh çalıştırın."
    exit 1
fi

AUTH="X-Metabase-Session: ${SESSION}"

echo "SMTP ayarları yapılandırılıyor..."

curl -s -X PUT "${METABASE_URL}/api/setting/email-smtp-host" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d "{\"value\": \"${SMTP_HOST}\"}" > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-smtp-port" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d "{\"value\": ${SMTP_PORT}}" > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-smtp-security" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d '{"value": "tls"}' > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-smtp-username" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d "{\"value\": \"${SMTP_USER}\"}" > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-smtp-password" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d "{\"value\": \"${SMTP_PASS}\"}" > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-from-address" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d "{\"value\": \"${SMTP_FROM}\"}" > /dev/null

curl -s -X PUT "${METABASE_URL}/api/setting/email-from-name" \
    -H "${AUTH}" -H "Content-Type: application/json" \
    -d '{"value": "MKK Demo Raporlama"}' > /dev/null

# Test gönder
echo "Test e-postası gönderiliyor..."
TEST_RESULT=$(curl -s -X POST "${METABASE_URL}/api/email/test" -H "${AUTH}" 2>&1)
echo "Sonuç: ${TEST_RESULT}"

echo ""
echo "✓ SMTP yapılandırması tamamlandı!"
echo "  Artık Dashboard Subscription (zamanlanmış rapor) oluşturabilirsiniz."
