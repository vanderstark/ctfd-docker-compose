#!/usr/bin/env bash
#
# generate-env.sh
#
# Membuat file .env dari .env.example dengan password database & secret
# key yang di-generate random secara aman.
#
# Penggunaan:
#   bash generate-env.sh
#
set -euo pipefail

if [ -f .env ]; then
    read -rp ".env sudah ada. Timpa? (y/N): " confirm
    [[ "$confirm" =~ ^[Yy]$ ]] || exit 0
fi

cp .env.example .env

DB_PASSWORD="$(openssl rand -base64 24 | tr -d '=+/' | cut -c1-24)"
DB_ROOT_PASSWORD="$(openssl rand -base64 24 | tr -d '=+/' | cut -c1-24)"
SECRET_KEY="$(openssl rand -base64 64 | tr -d '=+/\n' | cut -c1-50)"

sed -i "s#^DB_PASSWORD=.*#DB_PASSWORD=${DB_PASSWORD}#" .env
sed -i "s#^DB_ROOT_PASSWORD=.*#DB_ROOT_PASSWORD=${DB_ROOT_PASSWORD}#" .env
sed -i "s#^SECRET_KEY=.*#SECRET_KEY=${SECRET_KEY}#" .env

echo ""
echo "════════════════════════════════════════════════════════"
echo "  .env berhasil dibuat dengan kredensial random"
echo "════════════════════════════════════════════════════════"
echo ""
echo "  Setelah 'docker compose up -d', akses http://localhost:8000"
echo "  dan ikuti wizard setup awal (buat event CTF + akun admin"
echo "  pertama langsung dari Web UI, tidak perlu isi database manual)."
echo ""
echo "════════════════════════════════════════════════════════"
