# 🚀 Быстрая установка SilentCalc

## 📋 Требования

- **Python 3.11+**
- **Git**
- **PostgreSQL** (для продакшена)
- **Docker** (опционально)

## ⚡ Установка за 5 минут

### 1. Клонирование репозитория

```bash
git clone git@github.com:apelsincs/SilentCalc.git
cd SilentCalc
```

### 2. Автоматическая установка

```bash
# Сделать скрипт исполняемым
chmod +x deploy.sh

# Развертывание для разработки
./deploy.sh staging

# Или развертывание с Docker
./deploy.sh docker
```

### 3. Ручная установка (если нужен контроль)

```bash
# Создание виртуального окружения
python3 -m venv venv
source venv/bin/activate

# Установка зависимостей
pip install -r requirements.txt

# Настройка базы данных
python manage.py migrate

# Создание суперпользователя (опционально)
python manage.py createsuperuser

# Запуск сервера
python manage.py runserver 8000
```

## 🌐 Тестирование

После запуска сервера:

### HTML тестер (рекомендуется)
Откройте `test_api.html` в браузере

### Python тестер
```bash
python test_api_client.py
```

### curl тест
```bash
curl -X POST http://localhost:8000/api/hello/ \
  -H "Content-Type: application/json" \
  -H "X-API-Key: silentcalc_api_key_2024" \
  -d '{"name": "Тест", "message": "Привет!"}'
```

## 📊 Excel клиент

1. Откройте Excel
2. Скопируйте код из `Simple_VBA_Test.vba`
3. Вставьте в модуль VBA (Alt+F11)
4. Запустите `CreateSimpleButton`

## 🐳 Docker развертывание

```bash
# Создание .env файла
cp .env.example .env
# Отредактируйте .env с вашими настройками

# Запуск
docker-compose up -d

# Миграции
docker-compose exec web python manage.py migrate

# Создание суперпользователя
docker-compose exec web python manage.py createsuperuser
```

## 🖥️ Продакшен развертывание

```bash
# На VPS сервере
./deploy.sh production

# Настройка SSL (Let's Encrypt)
sudo certbot --nginx -d your-domain.com
```

## 🔧 Настройка

### Переменные окружения (.env)

```env
SECRET_KEY=your-super-secret-key
DEBUG=False
ALLOWED_HOSTS=your-domain.com,localhost
DATABASE_URL=postgresql://user:pass@localhost:5432/db
API_KEY=your-api-key
```

### База данных

**SQLite (разработка):**
```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
```

**PostgreSQL (продакшен):**
```python
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'silentcalc_db',
        'USER': 'silentcalc_user',
        'PASSWORD': 'password',
        'HOST': 'localhost',
        'PORT': '5432',
    }
}
```

## 📁 Структура проекта

```
SilentCalc/
├── 📄 README.md              # Основная документация
├── 📄 INSTALL.md             # Этот файл
├── 🚀 deploy.sh              # Скрипт автоматического развертывания
├── 🐳 Dockerfile             # Docker образ
├── 🐳 docker-compose.yml     # Docker Compose конфигурация
├── 🌐 test_api.html          # HTML тестер
├── 🐍 test_api_client.py     # Python тестер
├── 📊 Simple_VBA_Test.vba    # Excel VBA клиент
├── ⚙️ requirements.txt       # Python зависимости
├── 📁 SilentCalc/            # Django проект
├── 📁 hello/                 # Django приложение
└── 📁 logs/                  # Логи приложения
```

## 🆘 Решение проблем

### Ошибка "ModuleNotFoundError: No module named 'django'"
```bash
# Активируйте виртуальное окружение
source venv/bin/activate
pip install -r requirements.txt
```

### Ошибка "Port already in use"
```bash
# Найдите процесс на порту 8000
lsof -i :8000
# Убейте процесс
kill -9 PID
```

### Ошибка VBA на Mac
Используйте HTML тестер (`test_api.html`) вместо Excel VBA.

### Проблемы с Docker
```bash
# Пересборка контейнеров
docker-compose down
docker-compose up -d --build
```

## 📞 Поддержка

- **Документация**: `README.md`
- **Развертывание**: `DEPLOYMENT_GUIDE.md`
- **Excel клиент**: `Simple_Excel_Guide.md`
- **Проблемы Mac**: `Mac_Error_Guide.md`

## 🎯 Следующие шаги

После успешной установки:

1. ✅ Протестируйте API через HTML тестер
2. ✅ Настройте Excel клиент (если нужно)
3. ✅ Переходите к разработке полноценной системы расчетов
4. ✅ Настройте продакшен окружение

---

**Готово! SilentCalc установлен и готов к работе!** 🚀
