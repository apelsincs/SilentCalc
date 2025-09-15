# 🚀 Альтернативные способы развертывания SilentCalc

## 📋 Проблема
Нет прав на клонирование из GitHub репозитория.

## ✅ Решения

### **Вариант 1: Скачивание ZIP архива (самый простой)**

1. **Перейдите на GitHub**: https://github.com/apelsincs/SilentCalc
2. **Нажмите зеленую кнопку "Code"**
3. **Выберите "Download ZIP"**
4. **Распакуйте архив** в нужную папку
5. **Запустите установку**:

```bash
cd SilentCalc-main
chmod +x deploy.sh
./deploy.sh staging
```

### **Вариант 2: Ручная установка (пошагово)**

#### Шаг 1: Создание структуры проекта
```bash
mkdir SilentCalc
cd SilentCalc
```

#### Шаг 2: Создание виртуального окружения
```bash
python3 -m venv venv
source venv/bin/activate
```

#### Шаг 3: Установка зависимостей
```bash
pip install Django==5.0.1 djangorestframework==3.14.0 django-cors-headers==4.3.1 python-decouple==3.8 gunicorn==21.2.0
```

#### Шаг 4: Создание Django проекта
```bash
django-admin startproject SilentCalc .
python manage.py startapp hello
```

#### Шаг 5: Настройка Django
Создайте файл `SilentCalc/settings.py`:

```python
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent

SECRET_KEY = "django-insecure-change-this-in-production"
DEBUG = True
ALLOWED_HOSTS = ['localhost', '127.0.0.1']

INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "rest_framework",
    "corsheaders",
    "hello",
]

MIDDLEWARE = [
    "corsheaders.middleware.CorsMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "SilentCalc.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.debug",
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "SilentCalc.wsgi.application"

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}

LANGUAGE_CODE = "ru-ru"
TIME_ZONE = "Europe/Moscow"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# REST Framework
REST_FRAMEWORK = {
    'DEFAULT_PERMISSION_CLASSES': [
        'rest_framework.permissions.AllowAny',
    ],
    'DEFAULT_RENDERER_CLASSES': [
        'rest_framework.renderers.JSONRenderer',
    ],
}

# CORS
CORS_ALLOW_ALL_ORIGINS = True
CORS_ALLOW_CREDENTIALS = True

# API ключ
API_KEY = "silentcalc_api_key_2024"
```

#### Шаг 6: Создание views
Создайте файл `hello/views.py`:

```python
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
from django.conf import settings
import json
import logging

logger = logging.getLogger(__name__)

@csrf_exempt
@require_http_methods(["POST"])
def hello_world(request):
    try:
        logger.info(f"Получен запрос от IP: {request.META.get('REMOTE_ADDR')}")
        
        api_key = request.headers.get('X-API-Key')
        if api_key != settings.API_KEY:
            logger.warning(f"Неверный API ключ: {api_key}")
            return JsonResponse({
                'error': 'Неверный API ключ',
                'status': 'error'
            }, status=401)
        
        try:
            data = json.loads(request.body)
            logger.info(f"Получены данные: {data}")
        except json.JSONDecodeError:
            logger.error("Ошибка парсинга JSON")
            return JsonResponse({
                'error': 'Неверный формат JSON',
                'status': 'error'
            }, status=400)
        
        response_data = {
            'message': 'Hello World!',
            'status': 'success',
            'received_data': data,
            'timestamp': 'N/A'
        }
        
        logger.info(f"Отправлен ответ: {response_data}")
        return JsonResponse(response_data)
        
    except Exception as e:
        logger.error(f"Ошибка в hello_world: {str(e)}")
        return JsonResponse({
            'error': 'Внутренняя ошибка сервера',
            'status': 'error',
            'details': str(e)
        }, status=500)

@require_http_methods(["GET"])
def health_check(request):
    return JsonResponse({
        'status': 'healthy',
        'message': 'SilentCalc API работает корректно',
        'version': '1.0.0'
    })
```

#### Шаг 7: Создание URLs
Создайте файл `hello/urls.py`:

```python
from django.urls import path
from . import views

app_name = 'hello'

urlpatterns = [
    path('hello/', views.hello_world, name='hello_world'),
    path('health/', views.health_check, name='health_check'),
]
```

Обновите `SilentCalc/urls.py`:

```python
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include('hello.urls')),
]
```

#### Шаг 8: Запуск
```bash
python manage.py migrate
python manage.py runserver 8000
```

### **Вариант 3: Создание простого скрипта установки**

Создайте файл `install_silentcalc.sh`:

```bash
#!/bin/bash

echo "🚀 Установка SilentCalc..."

# Создание директории
mkdir -p SilentCalc
cd SilentCalc

# Создание виртуального окружения
python3 -m venv venv
source venv/bin/activate

# Установка зависимостей
pip install Django==5.0.1 djangorestframework==3.14.0 django-cors-headers==4.3.1

# Создание проекта
django-admin startproject SilentCalc .
python manage.py startapp hello

echo "✅ SilentCalc установлен!"
echo "📋 Следующие шаги:"
echo "1. Настройте settings.py"
echo "2. Создайте views.py"
echo "3. Настройте URLs"
echo "4. Запустите: python manage.py runserver 8000"
```

### **Вариант 4: Использование wget/curl**

```bash
# Скачивание отдельных файлов
wget https://raw.githubusercontent.com/apelsincs/SilentCalc/main/requirements.txt
wget https://raw.githubusercontent.com/apelsincs/SilentCalc/main/test_api.html
wget https://raw.githubusercontent.com/apelsincs/SilentCalc/main/test_api_client.py
```

### **Вариант 5: Копирование файлов вручную**

1. **Откройте GitHub**: https://github.com/apelsincs/SilentCalc
2. **Перейдите в нужный файл** (например, `requirements.txt`)
3. **Нажмите "Raw"** для просмотра исходного кода
4. **Скопируйте содержимое** и создайте файл локально
5. **Повторите для всех нужных файлов**

## 🎯 Рекомендуемый подход

### **Для быстрого старта:**
1. **Скачайте ZIP** с GitHub
2. **Распакуйте архив**
3. **Запустите**: `./deploy.sh staging`

### **Для изучения:**
1. **Используйте ручную установку** (Вариант 2)
2. **Создавайте файлы пошагово**
3. **Изучайте каждый компонент**

### **Для автоматизации:**
1. **Создайте скрипт установки** (Вариант 3)
2. **Настройте под свои нужды**
3. **Используйте для развертывания**

## 🔧 Дополнительные возможности

### **Создание собственного репозитория:**
```bash
# Создание нового репозитория
git init
git add .
git commit -m "Initial commit"
git remote add origin your-github-repo
git push -u origin main
```

### **Использование других платформ:**
- **GitLab**: Аналогично GitHub
- **Bitbucket**: Бесплатные приватные репозитории
- **Gitea**: Собственный Git сервер

## 📞 Поддержка

Если нужна помощь с любым из вариантов:
1. **Используйте ZIP скачивание** - самый простой способ
2. **Следуйте ручной установке** - для понимания процесса
3. **Создайте собственный скрипт** - для автоматизации

---

**Выберите подходящий вариант и начинайте развертывание!** 🚀
