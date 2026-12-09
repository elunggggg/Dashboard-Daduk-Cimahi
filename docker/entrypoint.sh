#!/bin/sh
set -e

cd /var/www/html

echo "Starting Laravel application..."

# Pastikan APP_KEY tersedia dari environment production
if [ -z "$APP_KEY" ]; then
    echo "ERROR: APP_KEY environment variable is missing."
    exit 1
fi

# Pastikan direktori Laravel dapat ditulis
mkdir -p storage/framework/cache
mkdir -p storage/framework/sessions
mkdir -p storage/framework/views
mkdir -p storage/logs
mkdir -p bootstrap/cache

chown -R www-data:www-data storage bootstrap/cache

# Buat symbolic link storage
php artisan storage:link --force || true

# Bersihkan cache lama
php artisan optimize:clear

# Buat cache konfigurasi production
php artisan config:cache
php artisan route:cache
php artisan view:cache

echo "Laravel initialization completed."

echo "========== PRODUCTION DIAGNOSTIC =========="

echo "--- Laravel Version ---"
php artisan --version

echo "--- Root Route ---"
php artisan route:list --path=/ --columns=method,uri,name,action

echo "--- Public Controller ---"
php artisan route:list --name=dashboard.publik

echo "--- Public View ---"
ls -lah resources/views/dashboard-publik/

echo "========== END DIAGNOSTIC =========="

exec "$@"
