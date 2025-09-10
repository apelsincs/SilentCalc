' =====================================================
' SilentCalc API - Простой тест без проверки пользователя
' Версия: 1.0.0
' Дата: 10.09.2025
' =====================================================

' Простая функция для тестирования API с предустановленными данными
Sub TestAPISimple()
    ' Тестирование связи с SilentCalc API (без проверки пользователя)
    Dim http As Object
    Dim url As String
    Dim jsonData As String
    Dim response As String
    Dim result As String
    
    ' Настройки API
    url = "http://localhost:8000/api/hello/"
    apiKey = "silentcalc_api_key_2024"
    
    ' Предустановленные данные для тестирования
    Dim name As String
    Dim message As String
    name = "Excel Тестер"
    message = "Привет от Excel клиента!"
    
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
            result = "✅ Успешно! Сервер ответил: " & response
            MsgBox result, vbInformation, "SilentCalc API Test"
        Else
            result = "❌ Ошибка в ответе сервера: " & response
            MsgBox result, vbExclamation, "SilentCalc API Test"
        End If
    Else
        result = "❌ Ошибка HTTP " & http.Status & ": " & http.responseText
        MsgBox result, vbExclamation, "SilentCalc API Test"
    End If
    
    Exit Sub
    
ErrorHandler:
    result = "❌ Ошибка соединения: " & Err.Description
    MsgBox result, vbCritical, "SilentCalc API Test"
End Sub

' Функция для создания простой кнопки на листе
Sub CreateSimpleButton()
    Dim btn As Button
    
    ' Удаляем существующие кнопки (если есть)
    On Error Resume Next
    ActiveSheet.Buttons.Delete
    On Error GoTo 0
    
    ' Создаем новую кнопку
    Set btn = ActiveSheet.Buttons.Add(100, 50, 200, 40)
    btn.Caption = "🚀 Тест SilentCalc API"
    btn.OnAction = "TestAPISimple"
    
    ' Настраиваем внешний вид кнопки
    btn.Font.Size = 12
    btn.Font.Bold = True
    
    ' Добавляем заголовок
    Range("A1").Value = "🔧 SilentCalc API - Простой тест"
    Range("A1").Font.Size = 16
    Range("A1").Font.Bold = True
    Range("A1").Font.Color = RGB(0, 100, 200)
    
    ' Добавляем инструкции
    Range("A3").Value = "📋 Инструкции:"
    Range("A3").Font.Bold = True
    Range("A4").Value = "1. Убедитесь, что Django сервер запущен на localhost:8000"
    Range("A5").Value = "2. Нажмите кнопку '🚀 Тест SilentCalc API' выше"
    Range("A6").Value = "3. Результат отобразится в диалоговом окне"
    
    ' Добавляем информацию о настройках
    Range("A8").Value = "⚙️ Настройки API:"
    Range("A8").Font.Bold = True
    Range("A9").Value = "URL: http://localhost:8000/api/hello/"
    Range("A10").Value = "API Key: silentcalc_api_key_2024"
    
    ' Настройка ширины колонок
    Columns("A:A").ColumnWidth = 50
    
    MsgBox "Кнопка создана! Нажмите '🚀 Тест SilentCalc API' для тестирования.", vbInformation, "SilentCalc API"
End Sub

' Функция для проверки состояния сервера
Sub CheckServerHealth()
    Dim http As Object
    Dim url As String
    Dim response As String
    Dim result As String
    
    ' Настройки API
    url = "http://localhost:8000/api/health/"
    
    ' Создаем HTTP объект
    Set http = CreateObject("MSXML2.XMLHTTP")
    
    ' Настраиваем запрос
    http.Open "GET", url, False
    
    ' Отправляем запрос
    On Error GoTo HealthErrorHandler
    http.send
    
    ' Проверяем статус ответа
    If http.Status = 200 Then
        response = http.responseText
        If InStr(response, "healthy") > 0 Then
            result = "✅ Сервер работает корректно: " & response
            MsgBox result, vbInformation, "SilentCalc Server Health"
        Else
            result = "⚠️ Сервер отвечает, но статус неопределен: " & response
            MsgBox result, vbExclamation, "SilentCalc Server Health"
        End If
    Else
        result = "❌ Сервер недоступен. HTTP " & http.Status & ": " & http.responseText
        MsgBox result, vbExclamation, "SilentCalc Server Health"
    End If
    
    Exit Sub
    
HealthErrorHandler:
    result = "❌ Ошибка соединения с сервером: " & Err.Description
    MsgBox result, vbCritical, "SilentCalc Server Health"
End Sub

' Функция для создания кнопки проверки сервера
Sub CreateHealthButton()
    Dim btn As Button
    
    ' Создаем кнопку проверки сервера
    Set btn = ActiveSheet.Buttons.Add(320, 50, 200, 40)
    btn.Caption = "❤️ Проверка сервера"
    btn.OnAction = "CheckServerHealth"
    
    ' Настраиваем внешний вид кнопки
    btn.Font.Size = 12
    btn.Font.Bold = True
    
    MsgBox "Кнопка проверки сервера создана!", vbInformation, "SilentCalc API"
End Sub
