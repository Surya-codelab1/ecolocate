
#!/bin/bash
set -e

echo "===> Clearing cached config..."
php artisan config:clear

echo "===> Caching fresh config..."
php artisan config:cache

echo "===> Checking PostgreSQL connection..."
php artisan migrate:status

echo "===> Running database migrations..."
php artisan migrate --force

echo "===> Linking storage..."
php artisan storage:link || true

echo "===> Starting queue worker in background..."
php artisan queue:work --tries=3 &

echo "===> Starting web server..."
exec php artisan serve --host=0.0.0.0 --port="${PORT:-10000}"
