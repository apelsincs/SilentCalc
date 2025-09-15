# 🚀 SilentCalc - Установка без GitHub

## 📋 Проблема
Нет доступа к клонированию из GitHub репозитория.

## ✅ Решение: Быстрая установка

### **Способ 1: Автоматическая установка (рекомендуется)**

```bash
# Скачайте файл quick_install.sh
# Сделайте его исполняемым
chmod +x quick_install.sh

# Запустите установку
./quick_install.sh
```

**Что делает скрипт:**
- ✅ Создает Django проект
- ✅ Устанавливает все зависимости
- ✅ Настраивает API endpoints
- ✅ Создает HTML тестер
- ✅ Выполняет миграции
- ✅ Готов к запуску

### **Способ 2: Скачивание ZIP архива**

1. **Перейдите на**: https://github.com/apelsincs/SilentCalc
2. **Нажмите зеленую кнопку "Code"**
3. **Выберите "Download ZIP"**
4. **Распакуйте архив**
5. **Запустите**:

```bash
cd SilentCalc-main
chmod +x deploy.sh
./deploy.sh staging
```

### **Способ 3: Ручная установка**

#### Шаг 1: Создание проекта
```bash
mkdir SilentCalc
cd SilentCalc
python3 -m venv venv
source venv/bin/activate
pip install Django==5.0.1 djangorestframework==3.14.0 django-cors-headers==4.3.1
```

#### Шаг 2: Создание Django проекта
```bash
django-admin startproject SilentCalc .
python manage.py startapp hello
```

#### Шаг 3: Настройка (скопируйте код из файлов)
- `SilentCalc/settings.py` - настройки Django
- `hello/views.py` - API endpoints
- `hello/urls.py` - URL маршруты
- `SilentCalc/urls.py` - главные URLs

#### Шаг 4: Запуск
```bash
python manage.py migrate
python manage.py runserver 8000
```

## 🌐 Тестирование

После установки:

### **HTML тестер (самый простой)**
Откройте файл `test_api.html` в браузере

### **curl тест**
```bash
curl -X POST http://localhost:8000/api/hello/ \
  -H "Content-Type: application/json" \
  -H "X-API-Key: silentcalc_api_key_2024" \
  -d '{"name": "Тест", "message": "Привет!"}'
```

### **Проверка состояния**
```bash
curl http://localhost:8000/api/health/
```

## 📊 Excel клиент

Для работы с Excel:

1. **Скопируйте код** из файла `Simple_VBA_Test.vba`
2. **Откройте Excel** → Alt+F11
3. **Вставка** → **Модуль**
4. **Вставьте код**
5. **Запустите** `CreateSimpleButton`

> **Примечание**: На Mac Excel может не поддерживать HTTP объекты. Используйте HTML тестер.

## 🔧 Настройка

### **Основные настройки в settings.py:**
```python
SECRET_KEY = "django-insecure-change-this-in-production"
DEBUG = True
ALLOWED_HOSTS = ['localhost', '127.0.0.1']
API_KEY = "silentcalc_api_key_2024"
```

### **Для продакшена:**
```python
DEBUG = False
ALLOWED_HOSTS = ['your-domain.com']
SECRET_KEY = "your-super-secret-key"
API_KEY = "your-production-api-key"
```

## 📁 Структура проекта

```
SilentCalc/
├── 📄 manage.py              # Django управляющий скрипт
├── 📄 test_api.html          # HTML тестер
├── 📄 quick_install.sh       # Скрипт быстрой установки
├── 📁 SilentCalc/            # Django проект
│   ├── ⚙️ settings.py        # Настройки
│   ├── 🛣️ urls.py            # URL маршруты
│   └── ...
├── 📁 hello/                 # Django приложение
│   ├── 🎯 views.py           # API представления
│   ├── 🛣️ urls.py            # URL маршруты приложения
│   └── ...
└── 📁 venv/                  # Виртуальное окружение
```

## 🆘 Решение проблем

### **Ошибка "ModuleNotFoundError"**
```bash
source venv/bin/activate
pip install -r requirements.txt
```

### **Ошибка "Port already in use"**
```bash
lsof -i :8000
kill -9 PID
```

### **Ошибка VBA на Mac**
Используйте HTML тестер (`test_api.html`)

### **Проблемы с правами**
```bash
chmod +x quick_install.sh
chmod +x start_server.sh
```

## 🎯 Быстрый старт

### **5 минут до работающего API:**

1. **Скачайте** `quick_install.sh`
2. **Запустите**: `./quick_install.sh`
3. **Запустите сервер**: `./start_server.sh`
4. **Откройте** `test_api.html` в браузере
5. **Протестируйте** API

### **Готово!** 🚀

## 📞 Поддержка

- **Документация**: `README.md`
- **Развертывание**: `DEPLOYMENT_GUIDE.md`
- **Excel клиент**: `Simple_Excel_Guide.md`
- **Проблемы Mac**: `Mac_Error_Guide.md`

---

**SilentCalc готов к использованию без GitHub!** 🎉
