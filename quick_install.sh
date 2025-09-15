#!/bin/bash

# 🚀 Быстрая установка SilentCalc без GitHub
# Использование: ./quick_install.sh

set -e

# Цвета
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[$(date +'%H:%M:%S')]${NC} $1"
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

echo "🚀 SilentCalc - Быстрая установка"
echo "=================================="

# Проверка Python
if ! command -v python3 &> /dev/null; then
    error "Python 3 не найден. Установите Python 3.11+"
    exit 1
fi

# Создание директории
PROJECT_DIR="SilentCalc_$(date +%Y%m%d_%H%M%S)"
log "Создание проекта: $PROJECT_DIR"
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR

# Создание виртуального окружения
log "Создание виртуального окружения..."
python3 -m venv venv
source venv/bin/activate

# Установка зависимостей
log "Установка зависимостей..."
pip install Django==5.0.1 djangorestframework==3.14.0 django-cors-headers==4.3.1 python-decouple==3.8 gunicorn==21.2.0

# Создание Django проекта
log "Создание Django проекта..."
django-admin startproject SilentCalc .
python manage.py startapp hello

# Создание settings.py
log "Настройка Django..."
cat > SilentCalc/settings.py << 'EOF'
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
EOF

# Создание views.py
log "Создание API views..."
cat > hello/views.py << 'EOF'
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
EOF

# Создание URLs
log "Настройка URL маршрутов..."
cat > hello/urls.py << 'EOF'
from django.urls import path
from . import views

app_name = 'hello'

urlpatterns = [
    path('hello/', views.hello_world, name='hello_world'),
    path('health/', views.health_check, name='health_check'),
]
EOF

# Обновление главных URLs
cat > SilentCalc/urls.py << 'EOF'
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include('hello.urls')),
]
EOF

# Создание HTML тестера
log "Создание HTML тестера..."
cat > test_api.html << 'EOF'
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SilentCalc API Test</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; text-align: center; }
        .form-group { margin-bottom: 20px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input, textarea { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; }
        button { background: #007bff; color: white; padding: 12px 24px; border: none; border-radius: 5px; cursor: pointer; margin-right: 10px; }
        button:hover { background: #0056b3; }
        .result { margin-top: 20px; padding: 15px; border-radius: 5px; font-family: monospace; white-space: pre-wrap; }
        .success { background: #d4edda; border: 1px solid #c3e6cb; color: #155724; }
        .error { background: #f8d7da; border: 1px solid #f5c6cb; color: #721c24; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔧 SilentCalc API Test</h1>
        <div class="form-group">
            <label for="name">Имя:</label>
            <input type="text" id="name" value="Тестовый пользователь">
        </div>
        <div class="form-group">
            <label for="message">Сообщение:</label>
            <textarea id="message">Привет от HTML клиента!</textarea>
        </div>
        <button onclick="testAPI()">🚀 Тест API</button>
        <button onclick="checkHealth()">❤️ Проверка сервера</button>
        <div id="result" class="result" style="display: none;"></div>
    </div>

    <script>
        const API_BASE_URL = 'http://localhost:8000/api';
        const API_KEY = 'silentcalc_api_key_2024';
        
        async function testAPI() {
            const name = document.getElementById('name').value;
            const message = document.getElementById('message').value;
            const resultDiv = document.getElementById('result');
            
            try {
                const response = await fetch(`${API_BASE_URL}/hello/`, {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/json',
                        'X-API-Key': API_KEY
                    },
                    body: JSON.stringify({ name, message })
                });
                
                const data = await response.json();
                
                if (response.ok) {
                    resultDiv.textContent = `✅ Успешно!\n${JSON.stringify(data, null, 2)}`;
                    resultDiv.className = 'result success';
                } else {
                    resultDiv.textContent = `❌ Ошибка ${response.status}:\n${JSON.stringify(data, null, 2)}`;
                    resultDiv.className = 'result error';
                }
            } catch (error) {
                resultDiv.textContent = `❌ Ошибка соединения: ${error.message}`;
                resultDiv.className = 'result error';
            }
            
            resultDiv.style.display = 'block';
        }
        
        async function checkHealth() {
            const resultDiv = document.getElementById('result');
            
            try {
                const response = await fetch(`${API_BASE_URL}/health/`);
                const data = await response.json();
                
                if (response.ok) {
                    resultDiv.textContent = `✅ Сервер работает!\n${JSON.stringify(data, null, 2)}`;
                    resultDiv.className = 'result success';
                } else {
                    resultDiv.textContent = `❌ Сервер недоступен: ${response.status}`;
                    resultDiv.className = 'result error';
                }
            } catch (error) {
                resultDiv.textContent = `❌ Ошибка соединения: ${error.message}`;
                resultDiv.className = 'result error';
            }
            
            resultDiv.style.display = 'block';
        }
    </script>
</body>
</html>
EOF

# Миграции
log "Выполнение миграций..."
python manage.py migrate

# Создание директории для логов
mkdir -p logs

success "SilentCalc установлен успешно!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Запустите сервер: python manage.py runserver 8000"
echo "2. Откройте test_api.html в браузере"
echo "3. Протестируйте API"
echo ""
echo "🌐 Доступные endpoints:"
echo "• POST http://localhost:8000/api/hello/"
echo "• GET  http://localhost:8000/api/health/"
echo ""
echo "🔑 API Key: silentcalc_api_key_2024"
echo ""
warning "Не забудьте изменить SECRET_KEY в продакшене!"

# Создание скрипта запуска
cat > start_server.sh << 'EOF'
#!/bin/bash
echo "🚀 Запуск SilentCalc сервера..."
source venv/bin/activate
python manage.py runserver 8000
EOF

chmod +x start_server.sh

echo ""
echo "💡 Для запуска сервера используйте: ./start_server.sh"
echo "📁 Проект создан в директории: $(pwd)"
