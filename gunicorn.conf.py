# Gunicorn конфигурация для SilentCalc
# Настройки для продакшена

# Биндинг
bind = "127.0.0.1:8000"

# Количество воркеров (рекомендуется: CPU cores * 2 + 1)
workers = 3

# Класс воркера
worker_class = "sync"

# Максимальное количество соединений
worker_connections = 1000

# Максимальное количество запросов на воркера
max_requests = 1000
max_requests_jitter = 100

# Таймауты
timeout = 30
keepalive = 2

# Предзагрузка приложения
preload_app = True

# Логирование
accesslog = "/var/log/silentcalc/gunicorn_access.log"
errorlog = "/var/log/silentcalc/gunicorn_error.log"
loglevel = "info"

# PID файл
pidfile = "/var/run/silentcalc/gunicorn.pid"

# Пользователь и группа
user = "silentcalc"
group = "silentcalc"

# Переменные окружения
raw_env = [
    'DJANGO_SETTINGS_MODULE=SilentCalc.settings_production',
]

# Безопасность
limit_request_line = 4094
limit_request_fields = 100
limit_request_field_size = 8190
