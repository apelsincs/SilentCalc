# 🔒 SilentCalc - Система защищенного расчета коммерческих предложений

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://python.org)
[![Django](https://img.shields.io/badge/Django-5.0.1-green.svg)](https://djangoproject.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## 📋 Описание проекта

SilentCalc - это защищенная система расчетов коммерческих предложений, состоящая из Django веб-API и Excel клиента. Система предназначена для защиты конфиденциальной бизнес-логики и данных от утечек, обеспечивая централизованное управление расчетами.

## 🚀 Быстрое развертывание

### Вариант 1: Автоматическое развертывание (рекомендуется)

```bash
# Клонирование репозитория
git clone git@github.com:apelsincs/SilentCalc.git
cd SilentCalc

# Развертывание на VPS
chmod +x deploy.sh
./deploy.sh production

# Развертывание с Docker
./deploy.sh docker

# Развертывание staging окружения
./deploy.sh staging
```

### Вариант 2: Ручное развертывание

```bash
# Клонирование
git clone git@github.com:apelsincs/SilentCalc.git
cd SilentCalc

# Создание виртуального окружения
python3 -m venv venv
source venv/bin/activate

# Установка зависимостей
pip install -r requirements.txt

# Настройка базы данных
python manage.py migrate

# Запуск сервера
python manage.py runserver 8000
```

## 🌐 Тестирование API

После запуска сервера доступны следующие способы тестирования:

### 1. HTML тестер (самый простой)
Откройте файл `test_api.html` в браузере

### 2. Python тестер
```bash
python test_api_client.py
```

### 3. curl команды
```bash
# Тест Hello World API
curl -X POST http://localhost:8000/api/hello/ \
  -H "Content-Type: application/json" \
  -H "X-API-Key: silentcalc_api_key_2024" \
  -d '{"name": "Тест", "message": "Привет!"}'

# Проверка состояния сервера
curl http://localhost:8000/api/health/
```

## 📊 Excel клиент

Для работы с Excel клиентом:

1. **Скопируйте код** из файла `Simple_VBA_Test.vba`
2. **Вставьте в Excel** (Alt+F11 → Вставка → Модуль)
3. **Запустите** `CreateSimpleButton`
4. **Нажмите кнопку** "🚀 Тест API"

> **Примечание**: На Mac Excel может не поддерживать HTTP объекты. Используйте HTML тестер как альтернативу.

## Архитектура системы

- **Backend**: Django REST API с аутентификацией по API ключу
- **Frontend**: Excel файл с VBA кодом для взаимодействия с API
- **База данных**: SQLite (для разработки), PostgreSQL (для продакшена)
- **Безопасность**: HTTPS, валидация данных, логирование запросов

## Текущий статус

✅ **Этап 1: Hello World** - Завершен
- Django проект настроен
- API endpoint `/api/hello/` работает
- Excel клиент готов к тестированию
- HTML тестер для браузера

## Быстрый старт

### 1. Активация виртуального окружения

```bash
cd /Users/apelsincs/development/python/SilentCalc
source venv/bin/activate
```

### 2. Запуск Django сервера

```bash
python manage.py runserver 8000
```

Сервер будет доступен по адресу: http://localhost:8000

### 3. Тестирование API

#### Вариант A: Через браузер
Откройте файл `test_api.html` в браузере для интерактивного тестирования.

#### Вариант B: Через curl
```bash
# Тест Hello World API
curl -X POST http://localhost:8000/api/hello/ \
  -H "Content-Type: application/json" \
  -H "X-API-Key: silentcalc_api_key_2024" \
  -d '{"name": "Тест", "message": "Привет!"}'

# Проверка состояния сервера
curl http://localhost:8000/api/health/
```

#### Вариант C: Через Excel
Следуйте инструкциям в файле `excel_client_instructions.md`

## Структура проекта

```
SilentCalc/
├── manage.py                 # Django управляющий скрипт
├── requirements.txt         # Зависимости Python
├── README.md               # Этот файл
├── test_api.html           # HTML тестер для браузера
├── excel_client_instructions.md  # Инструкции по Excel клиенту
├── logs/                   # Папка для логов
│   └── silentcalc.log      # Лог файл
├── SilentCalc/             # Основной Django проект
│   ├── __init__.py
│   ├── settings.py         # Настройки Django
│   ├── urls.py            # Главные URL маршруты
│   ├── wsgi.py            # WSGI конфигурация
│   └── asgi.py            # ASGI конфигурация
├── hello/                  # Django приложение
│   ├── __init__.py
│   ├── views.py           # API представления
│   ├── urls.py            # URL маршруты приложения
│   ├── models.py          # Модели данных
│   ├── admin.py           # Админ панель
│   └── migrations/        # Миграции БД
└── venv/                  # Виртуальное окружение
```

## API Endpoints

### POST /api/hello/
Тестовый endpoint для проверки связи с Excel клиентом.

**Заголовки:**
- `Content-Type: application/json`
- `X-API-Key: silentcalc_api_key_2024`

**Тело запроса:**
```json
{
  "name": "Имя пользователя",
  "message": "Тестовое сообщение"
}
```

**Ответ:**
```json
{
  "message": "Hello World!",
  "status": "success",
  "received_data": {
    "name": "Имя пользователя",
    "message": "Тестовое сообщение"
  },
  "timestamp": "N/A"
}
```

### GET /api/health/
Проверка состояния сервера.

**Ответ:**
```json
{
  "status": "healthy",
  "message": "SilentCalc API работает корректно",
  "version": "1.0.0"
}
```

## Настройки безопасности

### API ключ
- Текущий ключ: `silentcalc_api_key_2024`
- В продакшене должен быть изменен на сложный ключ
- Рекомендуется использовать переменные окружения

### CORS
- Настроен для разрешения запросов от Excel клиентов
- В продакшене должен быть ограничен конкретными доменами

### Логирование
- Все запросы логируются в `logs/silentcalc.log`
- Включает IP адрес, заголовки и данные запросов

## Следующие этапы разработки

### Этап 2: База данных и модели
- [ ] Создание моделей для товаров и цен
- [ ] Настройка PostgreSQL для продакшена
- [ ] Миграции данных

### Этап 3: Расчетная логика
- [ ] Перенос формул из Excel на сервер
- [ ] API для расчетов коммерческих предложений
- [ ] Валидация входных данных

### Этап 4: Excel клиент
- [ ] Полноценный интерфейс ввода данных
- [ ] Обработка результатов расчетов
- [ ] Формирование готовых КП

### Этап 5: Безопасность и развертывание
- [ ] HTTPS сертификаты
- [ ] Настройка брандмауэра
- [ ] Мониторинг и алерты

## Разработка

### Добавление новых API endpoints

1. Добавьте view в `hello/views.py`
2. Добавьте URL в `hello/urls.py`
3. Обновите документацию

### Тестирование

```bash
# Запуск тестов Django
python manage.py test

# Проверка кода
python manage.py check
```

### Логи

Логи доступны в файле `logs/silentcalc.log`. Для мониторинга в реальном времени:

```bash
tail -f logs/silentcalc.log
```

## Поддержка

При возникновении проблем:

1. Проверьте логи в `logs/silentcalc.log`
2. Убедитесь, что сервер запущен на порту 8000
3. Проверьте правильность API ключа
4. Убедитесь, что Excel клиент имеет доступ к интернету

## Лицензия

Проект разработан для внутреннего использования компании.
