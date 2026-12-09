
#!/bin/sh
set -Ee

cd /var/www/html

echo "[1/8] Starting Laravel application..."

if [ -z "$APP_KEY" ]; then
    echo "ERROR: APP_KEY environment variable is missing."
    exit 1
fi

mkdir -p storage/framework/cache
mkdir -p storage/framework/sessions
mkdir -p storage/framework/views
mkdir -p storage/logs
mkdir -p bootstrap/cache

chown -R www-data:www-data storage bootstrap/cache

echo "[2/8] Creating storage link..."
php artisan storage:link --force || true

echo "[3/8] Clearing Laravel cache..."
php artisan optimize:clear

echo "[4/8] Caching Laravel configuration..."
php artisan config:cache

echo "[5/8] Caching Laravel routes..."
php artisan route:cache

echo "[6/8] Caching Laravel views..."
php artisan view:cache

echo "[7/8] Checking Apache configuration..."
apache2ctl -t

echo "[8/8] Laravel initialization completed."
echo "Starting Apache on port ${PORT:-3000}..."

exec "$@"
