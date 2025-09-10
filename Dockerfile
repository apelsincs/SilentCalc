# Dockerfile для SilentCalc
FROM python:3.11-slim

# Установка системных зависимостей
RUN apt-get update && apt-get install -y \
    postgresql-client \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Создание рабочей директории
WORKDIR /app

# Создание пользователя для безопасности
RUN adduser --disabled-password --gecos '' appuser

# Копирование requirements и установка зависимостей
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Копирование приложения
COPY . .

# Создание директорий для логов и статики
RUN mkdir -p /var/log/silentcalc /app/staticfiles /app/media

# Сбор статических файлов
RUN python manage.py collectstatic --noinput

# Изменение владельца файлов
RUN chown -R appuser:appuser /app /var/log/silentcalc

# Переключение на пользователя приложения
USER appuser

# Экспорт порта
EXPOSE 8000

# Команда запуска
CMD ["gunicorn", "--config", "gunicorn.conf.py", "SilentCalc.wsgi:application"]
