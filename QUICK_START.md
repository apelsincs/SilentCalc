# 🚀 Быстрый старт SilentCalc

## Что готово

✅ **Django сервер** с API endpoints  
✅ **Аутентификация** по API ключу  
✅ **Логирование** всех запросов  
✅ **HTML тестер** для браузера  
✅ **Инструкции** для Excel клиента  

## Запуск за 3 шага

### 1. Активируйте виртуальное окружение
```bash
cd /Users/apelsincs/development/python/SilentCalc
source venv/bin/activate
```

### 2. Запустите сервер
```bash
python manage.py runserver 8000
```

### 3. Протестируйте API

#### Вариант A: HTML тестер (рекомендуется)
Откройте файл `test_api.html` в браузере

#### Вариант B: curl команды
```bash
# Тест Hello World
curl -X POST http://localhost:8000/api/hello/ \
  -H "Content-Type: application/json" \
  -H "X-API-Key: silentcalc_api_key_2024" \
  -d '{"name": "Тест", "message": "Привет!"}'

# Проверка состояния
curl http://localhost:8000/api/health/
```

## Доступные endpoints

- **POST** `/api/hello/` - Тест связи с Excel
- **GET** `/api/health/` - Проверка состояния сервера

## Создание Excel клиента

Следуйте подробным инструкциям в файле `excel_client_instructions.md`

## Логи

Все запросы логируются в `logs/silentcalc.log`

## Следующие шаги

После успешного тестирования "Hello World" можно переходить к разработке полноценной системы расчетов коммерческих предложений.

---

**Статус**: ✅ Готово к тестированию  
**Версия**: 1.0.0  
**API ключ**: `silentcalc_api_key_2024`
