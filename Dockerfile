FROM php:8.2-apache-bookworm

# ── System deps ────────────────────────────────────────────────────────────
# Bookworm = Debian 12, Python 3.11 — pin tránh Trixie (Python 3.13) incompatibility
RUN apt-get update && apt-get install -y --no-install-recommends \
        libpng-dev libjpeg-dev libwebp-dev \
        python3 python3-pip \
        libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 \
    && rm -rf /var/lib/apt/lists/*

# ── PHP extensions ─────────────────────────────────────────────────────────
RUN docker-php-ext-configure gd --with-jpeg --with-webp \
 && docker-php-ext-install mysqli pdo pdo_mysql gd

# ── Python face-embedding dependencies ─────────────────────────────────────
COPY scripts/requirements.txt /tmp/py-requirements.txt
RUN pip3 install --no-cache-dir --break-system-packages \
        opencv-python-headless==4.8.1.78 \
        Pillow==10.1.0 \
        numpy==1.24.3 \
        mediapipe==0.10.7 \
    && rm /tmp/py-requirements.txt

# ── Apache / PHP config ─────────────────────────────────────────────────────
RUN a2enmod rewrite \
 && sed -i 's/Listen 80/Listen 8080/'        /etc/apache2/ports.conf \
 && sed -i 's/:80>/:8080>/'                  /etc/apache2/sites-available/000-default.conf

RUN { \
    echo "display_errors = Off"; \
    echo "log_errors = On"; \
    echo "output_buffering = On"; \
    echo "session.cookie_httponly = 1"; \
    echo "session.cookie_samesite = Lax"; \
    echo "session.use_strict_mode = 1"; \
} > /usr/local/etc/php/conf.d/production.ini

# ── App source ──────────────────────────────────────────────────────────────
WORKDIR /var/www/html
COPY . .

# Tạo thư mục upload (ephemeral trên Cloud Run — embeddings lưu DB là chính)
RUN mkdir -p assets/uploads/faces \
 && chown -R www-data:www-data /var/www/html \
 && chmod -R 755 /var/www/html \
 && chmod -R 775 assets/uploads

# ── Env: chỉ đường dẫn Python cho PHP shell_exec ───────────────────────────
ENV PYTHON_EXECUTABLE=/usr/bin/python3

EXPOSE 8080
