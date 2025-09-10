# Инструкции по созданию Excel клиента для SilentCalc

## Описание
Этот документ содержит инструкции по созданию Excel файла с VBA кодом для тестирования связи с Django сервером SilentCalc.

## Шаги создания Excel файла

### 1. Создание нового Excel файла
1. Откройте Microsoft Excel
2. Создайте новый файл
3. Сохраните его как `SilentCalc_Client.xlsm` (с поддержкой макросов)

### 2. Настройка листа
1. Переименуйте лист в "Тест API"
2. Создайте следующие элементы:
   - Ячейка A1: "Тест связи с SilentCalc API"
   - Ячейка A3: "Введите тестовые данные:"
   - Ячейка A4: "Имя:"
   - Ячейка B4: (пустая ячейка для ввода)
   - Ячейка A5: "Сообщение:"
   - Ячейка B5: (пустая ячейка для ввода)
   - Ячейка A7: "Результат:"
   - Ячейка B7: (пустая ячейка для отображения результата)

### 3. Добавление кнопки
1. Перейдите на вкладку "Разработчик" (Developer)
2. Если вкладка не видна, включите её в настройках Excel
3. Нажмите "Вставить" (Insert) → "Элементы управления формы" (Form Controls)
4. Выберите "Кнопка" (Button)
5. Нарисуйте кнопку на листе
6. В появившемся диалоге макроса введите имя: `TestAPIConnection`

### 4. VBA код
Откройте редактор VBA (Alt+F11) и добавьте следующий код в модуль:

```vba
Sub TestAPIConnection()
    ' Тестирование связи с SilentCalc API
    Dim http As Object
    Dim url As String
    Dim jsonData As String
    Dim response As String
    Dim result As String
    
    ' Настройки API
    url = "http://localhost:8000/api/hello/"
    apiKey = "silentcalc_api_key_2024"
    
    ' Получаем данные из ячеек
    Dim name As String
    Dim message As String
    name = Range("B4").Value
    message = Range("B5").Value
    
    ' Проверяем, что данные введены
    If name = "" Or message = "" Then
        MsgBox "Пожалуйста, заполните все поля!", vbExclamation
        Exit Sub
    End If
    
    ' Формируем JSON данные
    jsonData = "{""name"": """ & name & """, ""message"": """ & message & """}"
    
    ' Создаем HTTP объект
    Set http = CreateObject("MSXML2.XMLHTTP")
    
    ' Настраиваем запрос
    http.Open "POST", url, False
    http.setRequestHeader "Content-Type", "application/json"
    http.setRequestHeader "X-API-Key", apiKey
    
    ' Отправляем запрос
    On Error GoTo ErrorHandler
    http.send jsonData
    
    ' Проверяем статус ответа
    If http.Status = 200 Then
        response = http.responseText
        ' Парсим JSON ответ (упрощенно)
        If InStr(response, "Hello World") > 0 Then
            result = "Успешно! Сервер ответил: " & response
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(144, 238, 144) ' Светло-зеленый
        Else
            result = "Ошибка в ответе сервера: " & response
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
        End If
    Else
        result = "Ошибка HTTP " & http.Status & ": " & http.responseText
        Range("B7").Value = result
        Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
    End If
    
    Exit Sub
    
ErrorHandler:
    result = "Ошибка соединения: " & Err.Description
    Range("B7").Value = result
    Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
End Sub
```

### 5. Защита VBA кода
1. В редакторе VBA выберите "Tools" → "VBAProject Properties"
2. Перейдите на вкладку "Protection"
3. Отметьте "Lock project for viewing"
4. Введите пароль (например: `SilentCalc2024`)
5. Нажмите OK

### 6. Тестирование
1. Убедитесь, что Django сервер запущен на localhost:8000
2. Заполните поля "Имя" и "Сообщение" в Excel
3. Нажмите кнопку "Тест API"
4. Проверьте результат в ячейке B7

## Возможные ошибки и решения

### Ошибка "MSXML2.XMLHTTP не найден"
- Установите Microsoft XML Core Services
- Или используйте альтернативный код с WinHttp.WinHttpRequest

### Ошибка "Ошибка соединения"
- Проверьте, что Django сервер запущен
- Убедитесь, что URL правильный (http://localhost:8000/api/hello/)
- Проверьте настройки брандмауэра

### Ошибка "Неверный API ключ"
- Убедитесь, что API ключ в VBA коде совпадает с настройками Django

## Дополнительные возможности

### Логирование запросов
Все запросы к API логируются в файл `logs/silentcalc.log` на сервере.

### Проверка состояния сервера
Можно добавить дополнительную кнопку для проверки состояния сервера:
- URL: `http://localhost:8000/api/health/`
- Метод: GET
- Не требует API ключа

## Безопасность

1. **Защита VBA кода**: Обязательно установите пароль на VBA проект
2. **API ключ**: В продакшене используйте более сложный API ключ
3. **HTTPS**: В продакшене используйте HTTPS вместо HTTP
4. **Ограничение доступа**: Настройте брандмауэр для ограничения доступа к API

## Следующие шаги

После успешного тестирования "Hello World" можно переходить к:
1. Созданию полноценного API для расчетов коммерческих предложений
2. Реализации аутентификации пользователей
3. Созданию базы данных для хранения товаров и цен
4. Разработке сложной бизнес-логики расчетов
