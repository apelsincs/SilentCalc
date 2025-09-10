#!/usr/bin/env python3
"""
SilentCalc API Test Client
Простой клиент для тестирования API без Excel
Использует только стандартную библиотеку Python
"""

import urllib.request
import urllib.parse
import urllib.error
import json
import time
from datetime import datetime

class SilentCalcAPIClient:
    def __init__(self, base_url="http://localhost:8000/api", api_key="silentcalc_api_key_2024"):
        self.base_url = base_url
        self.api_key = api_key
        self.headers = {
            'Content-Type': 'application/json',
            'X-API-Key': self.api_key
        }
    
    def test_hello_api(self, name="Тестовый пользователь", message="Привет от Python клиента!"):
        """Тестирование Hello World API"""
        url = f"{self.base_url}/hello/"
        data = {
            "name": name,
            "message": message
        }
        
        try:
            print(f"🚀 Отправка запроса к {url}")
            print(f"📝 Данные: {json.dumps(data, ensure_ascii=False, indent=2)}")
            
            # Подготавливаем данные для отправки
            json_data = json.dumps(data).encode('utf-8')
            
            # Создаем запрос
            req = urllib.request.Request(url, data=json_data, headers=self.headers, method='POST')
            
            # Отправляем запрос
            with urllib.request.urlopen(req) as response:
                status_code = response.getcode()
                response_data = response.read().decode('utf-8')
                
                print(f"📊 Статус ответа: {status_code}")
                
                if status_code == 200:
                    result = json.loads(response_data)
                    print("✅ Успешно!")
                    print(f"📄 Ответ сервера: {json.dumps(result, ensure_ascii=False, indent=2)}")
                    return True, result
                else:
                    print(f"❌ Ошибка {status_code}")
                    print(f"📄 Ответ: {response_data}")
                    return False, response_data
                    
        except urllib.error.URLError as e:
            print(f"❌ Ошибка соединения: {str(e)}")
            print("💡 Убедитесь, что Django сервер запущен на localhost:8000")
            return False, "Connection Error"
        except Exception as e:
            print(f"❌ Неожиданная ошибка: {str(e)}")
            return False, str(e)
    
    def check_health(self):
        """Проверка состояния сервера"""
        url = f"{self.base_url}/health/"
        
        try:
            print(f"❤️ Проверка состояния сервера: {url}")
            
            # Создаем GET запрос
            req = urllib.request.Request(url, method='GET')
            
            # Отправляем запрос
            with urllib.request.urlopen(req) as response:
                status_code = response.getcode()
                response_data = response.read().decode('utf-8')
                
                if status_code == 200:
                    result = json.loads(response_data)
                    print("✅ Сервер работает корректно!")
                    print(f"📄 Статус: {json.dumps(result, ensure_ascii=False, indent=2)}")
                    return True, result
                else:
                    print(f"❌ Сервер недоступен: {status_code}")
                    return False, response_data
                    
        except urllib.error.URLError as e:
            print(f"❌ Сервер недоступен: {str(e)}")
            return False, "Server Unavailable"
        except Exception as e:
            print(f"❌ Ошибка: {str(e)}")
            return False, str(e)
    
    def test_with_sample_data(self):
        """Тестирование с различными типами данных"""
        test_cases = [
            {"name": "Иван Петров", "message": "Обычный тест"},
            {"name": "Мария Сидорова", "message": "Тест кириллицы: привет мир!"},
            {"name": "Alex", "message": "English test message"},
            {"name": "Тест", "message": "Очень длинное сообщение для проверки обработки больших объемов данных в системе SilentCalc API"},
            {"name": "123", "message": "Числовые символы в имени"},
            {"name": "Special!@#$%", "message": "Специальные символы"}
        ]
        
        print("🧪 Запуск автоматического тестирования с различными данными...")
        print("=" * 60)
        
        results = []
        
        for i, test_case in enumerate(test_cases, 1):
            print(f"\n📋 Тест {i}/{len(test_cases)}")
            print(f"👤 Имя: {test_case['name']}")
            print(f"💬 Сообщение: {test_case['message']}")
            
            success, result = self.test_hello_api(test_case['name'], test_case['message'])
            results.append({
                'test_case': test_case,
                'success': success,
                'result': result
            })
            
            if i < len(test_cases):
                print("⏳ Пауза 1 секунда...")
                time.sleep(1)
            
            print("-" * 40)
        
        # Статистика
        successful_tests = sum(1 for r in results if r['success'])
        print(f"\n📊 Результаты тестирования:")
        print(f"✅ Успешных тестов: {successful_tests}/{len(test_cases)}")
        print(f"❌ Неудачных тестов: {len(test_cases) - successful_tests}/{len(test_cases)}")
        
        return results

def main():
    """Основная функция"""
    print("🔧 SilentCalc API Test Client")
    print("=" * 40)
    print(f"🕐 Время запуска: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print()
    
    # Создаем клиент
    client = SilentCalcAPIClient()
    
    # Проверяем состояние сервера
    print("1️⃣ Проверка состояния сервера...")
    health_success, health_result = client.check_health()
    print()
    
    if not health_success:
        print("❌ Сервер недоступен. Завершение работы.")
        return
    
    # Тестируем Hello API
    print("2️⃣ Тестирование Hello World API...")
    success, result = client.test_hello_api()
    print()
    
    if success:
        # Запускаем автоматическое тестирование
        print("3️⃣ Автоматическое тестирование с различными данными...")
        test_results = client.test_with_sample_data()
        
        print("\n🎉 Тестирование завершено!")
        print("💡 Теперь можно тестировать через Excel клиент")
    else:
        print("❌ Базовый тест не прошел. Проверьте настройки сервера.")

if __name__ == "__main__":
    main()
