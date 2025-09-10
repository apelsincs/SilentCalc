# 🚀 Руководство по развертыванию SilentCalc на удаленном сервере

## 📋 Обзор

Это руководство поможет вам развернуть SilentCalc API на удаленном сервере (VPS, облачный сервер, или выделенный сервер).

## 🎯 Варианты развертывания

### 1. **VPS/Облачный сервер** (рекомендуется)
- DigitalOcean, AWS EC2, Google Cloud, Azure
- Полный контроль над сервером
- Возможность настройки HTTPS

### 2. **Heroku** (простой вариант)
- Автоматическое развертывание
- Встроенный HTTPS
- Ограниченные возможности настройки

### 3. **Docker** (контейнеризация)
- Изолированная среда
- Легкое масштабирование
- Простое развертывание

## 🛠️ Подготовка к развертыванию

### Шаг 1: Подготовка проекта

Создайте файл `.env` для продакшена:

```bash
# Создайте файл .env
touch .env
```

Содержимое `.env`:
```env
# Django настройки
SECRET_KEY=your-super-secret-key-here-change-this-in-production
DEBUG=False
ALLOWED_HOSTS=your-domain.com,www.your-domain.com,your-server-ip

# База данных (PostgreSQL для продакшена)
DATABASE_URL=postgresql://username:password@localhost:5432/silentcalc_db

# API настройки
API_KEY=your-production-api-key-change-this

# Безопасность
SECURE_SSL_REDIRECT=True
SECURE_HSTS_SECONDS=31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS=True
SECURE_HSTS_PRELOAD=True

# Логирование
LOG_LEVEL=INFO
LOG_FILE=/var/log/silentcalc/silentcalc.log
```

### Шаг 2: Обновление requirements.txt

```txt
Django==5.0.1
djangorestframework==3.14.0
django-cors-headers==4.3.1
python-decouple==3.8
gunicorn==21.2.0
requests==2.31.0
psycopg2-binary==2.9.9
whitenoise==6.6.0
django-environ==0.11.2
```

### Шаг 3: Создание production настроек

Создайте файл `SilentCalc/settings_production.py`:

```python
import os
from .settings import *
from decouple import config

# Безопасность
SECRET_KEY = config('SECRET_KEY')
DEBUG = config('DEBUG', default=False, cast=bool)
ALLOWED_HOSTS = config('ALLOWED_HOSTS').split(',')

# База данных PostgreSQL
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': config('DB_NAME'),
        'USER': config('DB_USER'),
        'PASSWORD': config('DB_PASSWORD'),
        'HOST': config('DB_HOST', default='localhost'),
        'PORT': config('DB_PORT', default='5432'),
    }
}

# Статические файлы
STATIC_ROOT = os.path.join(BASE_DIR, 'staticfiles')
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'

# Безопасность
SECURE_SSL_REDIRECT = config('SECURE_SSL_REDIRECT', default=True, cast=bool)
SECURE_HSTS_SECONDS = config('SECURE_HSTS_SECONDS', default=31536000, cast=int)
SECURE_HSTS_INCLUDE_SUBDOMAINS = config('SECURE_HSTS_INCLUDE_SUBDOMAINS', default=True, cast=bool)
SECURE_HSTS_PRELOAD = config('SECURE_HSTS_PRELOAD', default=True, cast=bool)

# Логирование
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'file': {
            'level': 'INFO',
            'class': 'logging.FileHandler',
            'filename': config('LOG_FILE', default='/var/log/silentcalc/silentcalc.log'),
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['file'],
        'level': 'INFO',
    },
}
```

## 🖥️ Развертывание на VPS

### Шаг 1: Подготовка сервера

```bash
# Обновление системы
sudo apt update && sudo apt upgrade -y

# Установка необходимых пакетов
sudo apt install -y python3 python3-pip python3-venv postgresql postgresql-contrib nginx supervisor git

# Создание пользователя для приложения
sudo adduser silentcalc
sudo usermod -aG sudo silentcalc
```

### Шаг 2: Настройка PostgreSQL

```bash
# Переключение на пользователя postgres
sudo -u postgres psql

# Создание базы данных и пользователя
CREATE DATABASE silentcalc_db;
CREATE USER silentcalc_user WITH PASSWORD 'your-secure-password';
GRANT ALL PRIVILEGES ON DATABASE silentcalc_db TO silentcalc_user;
\q
```

### Шаг 3: Развертывание приложения

```bash
# Переключение на пользователя приложения
sudo su - silentcalc

# Клонирование репозитория
git clone https://github.com/your-username/SilentCalc.git
cd SilentCalc

# Создание виртуального окружения
python3 -m venv venv
source venv/bin/activate

# Установка зависимостей
pip install -r requirements.txt

# Копирование настроек
cp .env.example .env
# Отредактируйте .env с реальными значениями

# Миграции базы данных
python manage.py migrate

# Создание суперпользователя
python manage.py createsuperuser

# Сбор статических файлов
python manage.py collectstatic --noinput
```

### Шаг 4: Настройка Gunicorn

Создайте файл `gunicorn.conf.py`:

```python
bind = "127.0.0.1:8000"
workers = 3
worker_class = "sync"
worker_connections = 1000
max_requests = 1000
max_requests_jitter = 100
timeout = 30
keepalive = 2
preload_app = True
```

### Шаг 5: Настройка Supervisor

Создайте файл `/etc/supervisor/conf.d/silentcalc.conf`:

```ini
[program:silentcalc]
command=/home/silentcalc/SilentCalc/venv/bin/gunicorn --config gunicorn.conf.py SilentCalc.wsgi:application
directory=/home/silentcalc/SilentCalc
user=silentcalc
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/silentcalc/gunicorn.log
```

### Шаг 6: Настройка Nginx

Создайте файл `/etc/nginx/sites-available/silentcalc`:

```nginx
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

    location /media/ {
        alias /home/silentcalc/SilentCalc/media/;
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### Шаг 7: Настройка SSL (Let's Encrypt)

```bash
# Установка Certbot
sudo apt install certbot python3-certbot-nginx

# Получение SSL сертификата
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# Автоматическое обновление
sudo crontab -e
# Добавьте строку:
# 0 12 * * * /usr/bin/certbot renew --quiet
```

### Шаг 8: Запуск сервисов

```bash
# Создание директории для логов
sudo mkdir -p /var/log/silentcalc
sudo chown silentcalc:silentcalc /var/log/silentcalc

# Активация сайта Nginx
sudo ln -s /etc/nginx/sites-available/silentcalc /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# Запуск Supervisor
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start silentcalc

# Проверка статуса
sudo supervisorctl status silentcalc
```

## 🐳 Развертывание с Docker

### Шаг 1: Создание Dockerfile

```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Установка системных зависимостей
RUN apt-get update && apt-get install -y \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Копирование requirements и установка зависимостей
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Копирование приложения
COPY . .

# Сбор статических файлов
RUN python manage.py collectstatic --noinput

# Создание пользователя
RUN adduser --disabled-password --gecos '' appuser
RUN chown -R appuser:appuser /app
USER appuser

# Экспорт порта
EXPOSE 8000

# Запуск приложения
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "SilentCalc.wsgi:application"]
```

### Шаг 2: Создание docker-compose.yml

```yaml
version: '3.8'

services:
  db:
    image: postgres:15
    environment:
      POSTGRES_DB: silentcalc_db
      POSTGRES_USER: silentcalc_user
      POSTGRES_PASSWORD: your-secure-password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  web:
    build: .
    command: gunicorn --bind 0.0.0.0:8000 SilentCalc.wsgi:application
    volumes:
      - .:/app
      - static_volume:/app/staticfiles
    ports:
      - "8000:8000"
    depends_on:
      - db
    environment:
      - DEBUG=False
      - DATABASE_URL=postgresql://silentcalc_user:your-secure-password@db:5432/silentcalc_db

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - static_volume:/app/staticfiles
      - ./ssl:/etc/nginx/ssl
    depends_on:
      - web

volumes:
  postgres_data:
  static_volume:
```

### Шаг 3: Развертывание

```bash
# Сборка и запуск
docker-compose up -d --build

# Миграции
docker-compose exec web python manage.py migrate

# Создание суперпользователя
docker-compose exec web python manage.py createsuperuser
```

## ☁️ Развертывание на Heroku

### Шаг 1: Подготовка

```bash
# Установка Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# Логин в Heroku
heroku login

# Создание приложения
heroku create silentcalc-api
```

### Шаг 2: Настройка

```bash
# Добавление PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev

# Настройка переменных окружения
heroku config:set SECRET_KEY=your-super-secret-key
heroku config:set DEBUG=False
heroku config:set API_KEY=your-production-api-key
heroku config:set ALLOWED_HOSTS=silentcalc-api.herokuapp.com
```

### Шаг 3: Развертывание

```bash
# Добавление Procfile
echo "web: gunicorn SilentCalc.wsgi:application" > Procfile

# Развертывание
git add .
git commit -m "Deploy to Heroku"
git push heroku main

# Миграции
heroku run python manage.py migrate

# Создание суперпользователя
heroku run python manage.py createsuperuser
```

## 🔒 Безопасность

### 1. **Firewall**
```bash
# Настройка UFW
sudo ufw allow ssh
sudo ufw allow 'Nginx Full'
sudo ufw enable
```

### 2. **Fail2Ban**
```bash
# Установка Fail2Ban
sudo apt install fail2ban

# Настройка для Django
sudo nano /etc/fail2ban/jail.local
```

### 3. **Мониторинг**
```bash
# Установка htop для мониторинга
sudo apt install htop

# Настройка логирования
sudo nano /etc/logrotate.d/silentcalc
```

## 📊 Мониторинг и обслуживание

### 1. **Логи**
```bash
# Просмотр логов приложения
tail -f /var/log/silentcalc/silentcalc.log

# Просмотр логов Nginx
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log

# Просмотр логов Gunicorn
tail -f /var/log/silentcalc/gunicorn.log
```

### 2. **Резервное копирование**
```bash
# Скрипт резервного копирования
#!/bin/bash
pg_dump silentcalc_db > backup_$(date +%Y%m%d_%H%M%S).sql
```

### 3. **Обновление**
```bash
# Обновление приложения
cd /home/silentcalc/SilentCalc
git pull origin main
source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py collectstatic --noinput
sudo supervisorctl restart silentcalc
```

## 🎯 Рекомендации

### **Для продакшена:**
1. ✅ Используйте PostgreSQL вместо SQLite
2. ✅ Настройте HTTPS с Let's Encrypt
3. ✅ Используйте Gunicorn + Nginx
4. ✅ Настройте мониторинг и логирование
5. ✅ Регулярно делайте резервные копии
6. ✅ Обновляйте зависимости

### **Для разработки:**
1. ✅ Используйте Docker для изоляции
2. ✅ Настройте CI/CD пайплайн
3. ✅ Используйте staging окружение

---

**Готово к развертыванию!** 🚀

Выберите подходящий вариант и следуйте инструкциям. Для начала рекомендую VPS с Nginx + Gunicorn.
