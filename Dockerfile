
# syntax=docker/dockerfile:1

# ============================================================
# STAGE 1: BUILD FRONTEND ASSETS
# ============================================================
FROM node:20-bookworm-slim AS frontend

WORKDIR /app

# Copy package configuration
COPY package.json package-lock.json ./

# Install frontend dependencies
RUN npm ci

# Copy frontend source files
COPY resources ./resources
COPY public ./public
COPY vite.config.js tailwind.config.js postcss.config.js ./

# Build Vite assets
RUN npm run build


# ============================================================
# STAGE 2: INSTALL PHP DEPENDENCIES
# ============================================================
FROM php:8.3-cli AS vendor

# Install system libraries and PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libicu-dev \
    libonig-dev \
    unzip \
    git \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        mbstring \
        zip \
        gd \
        intl \
        bcmath \
        exif \
        pcntl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy Composer executable
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

WORKDIR /app

# Copy Composer configuration
COPY composer.json composer.lock ./

# Verify Composer installation
RUN composer --version

# Install Laravel dependencies
RUN composer install \
    --no-dev \
    --no-scripts \
    --no-autoloader \
    --prefer-dist \
    --no-interaction

# Copy Laravel application source
COPY . .

# Generate optimized autoload files
RUN composer dump-autoload --optimize --no-dev


# ============================================================
# STAGE 3: RUNTIME - APACHE + PHP 8.3
# ============================================================
FROM php:8.3-apache AS app

# Install system libraries and PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libicu-dev \
    libonig-dev \
    default-mysql-client \
    unzip \
    git \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        mbstring \
        zip \
        gd \
        intl \
        bcmath \
        exif \
        pcntl \
    && a2enmod rewrite \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*


# ------------------------------------------------------------
# APACHE CONFIGURATION
# ------------------------------------------------------------

# Laravel public directory
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

# EthioDeploy application port
ENV PORT=3000

# Configure Apache document root and port
RUN sed -ri -e "s!/var/www/html!${APACHE_DOCUMENT_ROOT}!g" \
    /etc/apache2/sites-available/*.conf \
    && sed -ri -e "s!/var/www/!${APACHE_DOCUMENT_ROOT}!g" \
    /etc/apache2/apache2.conf \
    /etc/apache2/conf-available/*.conf \
    && sed -ri 's/Listen 80/Listen 3000/' \
    /etc/apache2/ports.conf \
    && sed -ri 's/<VirtualHost \*:80>/<VirtualHost *:3000>/' \
    /etc/apache2/sites-available/000-default.conf \
    && echo "ServerName localhost" >> /etc/apache2/apache2.conf \
    && apache2ctl -t


# ------------------------------------------------------------
# COPY APPLICATION FILES
# ------------------------------------------------------------

WORKDIR /var/www/html

# Copy Laravel application and Composer dependencies
COPY --from=vendor /app /var/www/html

# Copy compiled frontend assets
COPY --from=frontend /app/public/build /var/www/html/public/build


# ------------------------------------------------------------
# LARAVEL PERMISSIONS
# ------------------------------------------------------------

RUN mkdir -p \
    /var/www/html/storage/framework/cache \
    /var/www/html/storage/framework/sessions \
    /var/www/html/storage/framework/views \
    /var/www/html/storage/logs \
    /var/www/html/bootstrap/cache \
    && chown -R www-data:www-data \
        /var/www/html/storage \
        /var/www/html/bootstrap/cache


# ------------------------------------------------------------
# ENTRYPOINT
# ------------------------------------------------------------

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh


# ------------------------------------------------------------
# START CONTAINER
# ------------------------------------------------------------

EXPOSE 3000

ENTRYPOINT ["/bin/sh", "/usr/local/bin/entrypoint.sh"]
CMD ["apache2-foreground"]