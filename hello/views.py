from django.shortcuts import render
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_http_methods
from django.conf import settings
import json
import logging

# Настройка логирования для отслеживания запросов
logger = logging.getLogger(__name__)

@csrf_exempt
@require_http_methods(["POST"])
def hello_world(request):
    """
    Простой API endpoint для тестирования связи с Excel клиентом.
    Принимает POST запрос с JSON данными и возвращает "Hello World" ответ.
    """
    try:
        # Логируем входящий запрос
        logger.info(f"Получен запрос от IP: {request.META.get('REMOTE_ADDR')}")
        logger.info(f"Заголовки: {dict(request.headers)}")
        
        # Проверяем API ключ (базовая аутентификация)
        api_key = request.headers.get('X-API-Key')
        if api_key != settings.API_KEY:
            logger.warning(f"Неверный API ключ: {api_key}")
            return JsonResponse({
                'error': 'Неверный API ключ',
                'status': 'error'
            }, status=401)
        
        # Парсим JSON данные
        try:
            data = json.loads(request.body)
            logger.info(f"Получены данные: {data}")
        except json.JSONDecodeError:
            logger.error("Ошибка парсинга JSON")
            return JsonResponse({
                'error': 'Неверный формат JSON',
                'status': 'error'
            }, status=400)
        
        # Возвращаем успешный ответ
        response_data = {
            'message': 'Hello World!',
            'status': 'success',
            'received_data': data,
            'timestamp': str(request.timestamp) if hasattr(request, 'timestamp') else 'N/A'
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
    """
    Endpoint для проверки состояния сервера
    """
    return JsonResponse({
        'status': 'healthy',
        'message': 'SilentCalc API работает корректно',
        'version': '1.0.0'
    })
