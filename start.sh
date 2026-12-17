
#!/bin/bash

set -e

cd /var/www/html

echo "===================================="
echo "       ECOLOCATE STARTING"
echo "===================================="

# Clear old Laravel configuration
echo "===> Clearing config..."
php artisan config:clear

# Cache fresh configuration
echo "===> Caching config..."
php artisan config:cache

# Check database connection
echo "===> Checking database connection..."
php artisan migrate:status

# Run database migrations
echo "===> Running database migrations..."
php artisan migrate --force

# Seed admin, cities and devices
echo "===> Seeding database..."
php artisan db:seed --force

# Create storage symbolic link
echo "===> Linking storage..."
php artisan storage:link || true

# Start queue worker in background
echo "===> Starting queue worker..."
php artisan queue:work --tries=3 &

# Start Laravel web server
echo "===> Starting Laravel server..."
exec php artisan serve \
    --host=0.0.0.0 \
    --port="${PORT:-10000}"
