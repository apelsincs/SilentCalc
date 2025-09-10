#!/bin/bash

# Скрипт автоматического развертывания SilentCalc
# Использование: ./deploy.sh [production|staging|docker]

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функция для вывода сообщений
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

# Проверка аргументов
if [ $# -eq 0 ]; then
    echo "Использование: $0 [production|staging|docker]"
    echo ""
    echo "production  - Развертывание на VPS с Nginx + Gunicorn"
    echo "staging     - Развертывание staging окружения"
    echo "docker      - Развертывание с Docker Compose"
    exit 1
fi

ENVIRONMENT=$1

# Функция для развертывания на VPS
deploy_production() {
    log "Начинаем развертывание SilentCalc в продакшене..."
    
    # Проверка прав sudo
    if ! sudo -n true 2>/dev/null; then
        error "Требуются права sudo для развертывания"
        exit 1
    fi
    
    # Обновление системы
    log "Обновление системы..."
    sudo apt update && sudo apt upgrade -y
    
    # Установка зависимостей
    log "Установка системных зависимостей..."
    sudo apt install -y python3 python3-pip python3-venv postgresql postgresql-contrib nginx supervisor git curl
    
    # Создание пользователя
    if ! id "silentcalc" &>/dev/null; then
        log "Создание пользователя silentcalc..."
        sudo adduser --disabled-password --gecos "" silentcalc
        sudo usermod -aG sudo silentcalc
    fi
    
    # Настройка PostgreSQL
    log "Настройка PostgreSQL..."
    sudo -u postgres psql -c "CREATE DATABASE silentcalc_db;" 2>/dev/null || true
    sudo -u postgres psql -c "CREATE USER silentcalc_user WITH PASSWORD 'silentcalc_secure_password';" 2>/dev/null || true
    sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE silentcalc_db TO silentcalc_user;" 2>/dev/null || true
    
    # Переключение на пользователя приложения
    sudo su - silentcalc << 'EOF'
    # Клонирование или обновление репозитория
    if [ -d "SilentCalc" ]; then
        cd SilentCalc
        git pull origin main
    else
        git clone https://github.com/your-username/SilentCalc.git
        cd SilentCalc
    fi
    
    # Создание виртуального окружения
    python3 -m venv venv
    source venv/bin/activate
    
    # Установка зависимостей
    pip install -r requirements.txt
    
    # Настройка переменных окружения
    if [ ! -f ".env" ]; then
        cat > .env << 'ENVEOF'
SECRET_KEY=your-super-secret-key-change-this-in-production
DEBUG=False
ALLOWED_HOSTS=your-domain.com,www.your-domain.com,your-server-ip
DATABASE_URL=postgresql://silentcalc_user:silentcalc_secure_password@localhost:5432/silentcalc_db
API_KEY=your-production-api-key-change-this
SECURE_SSL_REDIRECT=True
SECURE_HSTS_SECONDS=31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS=True
SECURE_HSTS_PRELOAD=True
LOG_LEVEL=INFO
LOG_FILE=/var/log/silentcalc/silentcalc.log
ENVEOF
    fi
    
    # Миграции базы данных
    python manage.py migrate
    
    # Сбор статических файлов
    python manage.py collectstatic --noinput
EOF
    
    # Создание директории для логов
    sudo mkdir -p /var/log/silentcalc
    sudo chown silentcalc:silentcalc /var/log/silentcalc
    
    # Настройка Supervisor
    log "Настройка Supervisor..."
    sudo tee /etc/supervisor/conf.d/silentcalc.conf > /dev/null << 'EOF'
[program:silentcalc]
command=/home/silentcalc/SilentCalc/venv/bin/gunicorn --config gunicorn.conf.py SilentCalc.wsgi:application
directory=/home/silentcalc/SilentCalc
user=silentcalc
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/silentcalc/gunicorn.log
EOF
    
    # Настройка Nginx
    log "Настройка Nginx..."
    sudo tee /etc/nginx/sites-available/silentcalc > /dev/null << 'EOF'
server {
    listen 80;
    server_name your-domain.com www.your-domain.com;
    
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    location /static/ {
        alias /home/silentcalc/SilentCalc/staticfiles/;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF
    
    # Активация сайта
    sudo ln -sf /etc/nginx/sites-available/silentcalc /etc/nginx/sites-enabled/
    sudo rm -f /etc/nginx/sites-enabled/default
    
    # Проверка конфигурации
    sudo nginx -t
    
    # Запуск сервисов
    log "Запуск сервисов..."
    sudo supervisorctl reread
    sudo supervisorctl update
    sudo supervisorctl start silentcalc
    sudo systemctl reload nginx
    
    success "Развертывание завершено!"
    warning "Не забудьте:"
    echo "  1. Настроить SSL сертификат (Let's Encrypt)"
    echo "  2. Изменить пароли в .env файле"
    echo "  3. Настроить домен в ALLOWED_HOSTS"
    echo "  4. Создать суперпользователя: sudo su - silentcalc && cd SilentCalc && source venv/bin/activate && python manage.py createsuperuser"
}

# Функция для развертывания с Docker
deploy_docker() {
    log "Начинаем развертывание SilentCalc с Docker..."
    
    # Проверка Docker
    if ! command -v docker &> /dev/null; then
        error "Docker не установлен. Установите Docker и Docker Compose"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        error "Docker Compose не установлен"
        exit 1
    fi
    
    # Создание .env файла для Docker
    if [ ! -f ".env" ]; then
        log "Создание .env файла для Docker..."
        cat > .env << 'EOF'
SECRET_KEY=your-super-secret-key-change-this-in-production
DEBUG=False
DB_PASSWORD=silentcalc_secure_password
API_KEY=your-production-api-key-change-this
ALLOWED_HOSTS=localhost,127.0.0.1,your-domain.com
EOF
    fi
    
    # Сборка и запуск
    log "Сборка и запуск контейнеров..."
    docker-compose down
    docker-compose up -d --build
    
    # Ожидание запуска базы данных
    log "Ожидание запуска базы данных..."
    sleep 10
    
    # Миграции
    log "Выполнение миграций..."
    docker-compose exec web python manage.py migrate
    
    # Сбор статических файлов
    log "Сбор статических файлов..."
    docker-compose exec web python manage.py collectstatic --noinput
    
    success "Docker развертывание завершено!"
    warning "Не забудьте:"
    echo "  1. Настроить SSL сертификаты в папке ./ssl/"
    echo "  2. Изменить пароли в .env файле"
    echo "  3. Создать суперпользователя: docker-compose exec web python manage.py createsuperuser"
    echo "  4. Настроить домен в nginx.conf"
}

# Функция для развертывания staging
deploy_staging() {
    log "Начинаем развертывание SilentCalc в staging..."
    
    # Создание staging окружения
    if [ ! -f ".env.staging" ]; then
        cat > .env.staging << 'EOF'
SECRET_KEY=staging-secret-key-not-for-production
DEBUG=True
ALLOWED_HOSTS=staging.your-domain.com,localhost,127.0.0.1
DATABASE_URL=sqlite:///db.sqlite3
API_KEY=staging-api-key
EOF
    fi
    
    # Активация виртуального окружения
    if [ ! -d "venv" ]; then
        python3 -m venv venv
    fi
    
    source venv/bin/activate
    
    # Установка зависимостей
    pip install -r requirements.txt
    
    # Настройка staging окружения
    export DJANGO_SETTINGS_MODULE=SilentCalc.settings_staging
    
    # Миграции
    python manage.py migrate
    
    # Сбор статических файлов
    python manage.py collectstatic --noinput
    
    # Запуск сервера
    log "Запуск staging сервера..."
    python manage.py runserver 0.0.0.0:8000 &
    
    success "Staging развертывание завершено!"
    echo "Сервер доступен по адресу: http://localhost:8000"
}

# Основная логика
case $ENVIRONMENT in
    "production")
        deploy_production
        ;;
    "staging")
        deploy_staging
        ;;
    "docker")
        deploy_docker
        ;;
    *)
        error "Неизвестное окружение: $ENVIRONMENT"
        echo "Доступные варианты: production, staging, docker"
        exit 1
        ;;
esac

log "Развертывание завершено успешно!"
