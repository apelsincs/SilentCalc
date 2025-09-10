' =====================================================
' SilentCalc API Client - VBA Module
' Версия: 1.0.0
' Дата: 10.09.2025
' =====================================================

' Основная функция для тестирования связи с API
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
        MsgBox "Пожалуйста, заполните все поля!", vbExclamation, "Ошибка ввода"
        Exit Sub
    End If

' Простая функция для тестирования с предустановленными данными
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
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(144, 238, 144) ' Светло-зеленый
            Call LogRequest("SUCCESS", name, message, response)
        Else
            result = "❌ Ошибка в ответе сервера: " & response
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
            Call LogRequest("ERROR", name, message, response)
        End If
    Else
        result = "❌ Ошибка HTTP " & http.Status & ": " & http.responseText
        Range("B7").Value = result
        Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
        Call LogRequest("HTTP_ERROR", name, message, "Status: " & http.Status)
    End If
    
    Exit Sub
    
ErrorHandler:
    result = "❌ Ошибка соединения: " & Err.Description
    Range("B7").Value = result
    Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
    Call LogRequest("CONNECTION_ERROR", name, message, Err.Description)
End Sub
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
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(144, 238, 144) ' Светло-зеленый
            Call LogRequest("SUCCESS", name, message, response)
        Else
            result = "❌ Ошибка в ответе сервера: " & response
            Range("B7").Value = result
            Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
            Call LogRequest("ERROR", name, message, response)
        End If
    Else
        result = "❌ Ошибка HTTP " & http.Status & ": " & http.responseText
        Range("B7").Value = result
        Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
        Call LogRequest("HTTP_ERROR", name, message, "Status: " & http.Status)
    End If
    
    Exit Sub
    
ErrorHandler:
    result = "❌ Ошибка соединения: " & Err.Description
    Range("B7").Value = result
    Range("B7").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
    Call LogRequest("CONNECTION_ERROR", name, message, Err.Description)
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
            Range("B9").Value = result
            Range("B9").Interior.Color = RGB(144, 238, 144) ' Светло-зеленый
        Else
            result = "⚠️ Сервер отвечает, но статус неопределен: " & response
            Range("B9").Value = result
            Range("B9").Interior.Color = RGB(255, 255, 224) ' Светло-желтый
        End If
    Else
        result = "❌ Сервер недоступен. HTTP " & http.Status & ": " & http.responseText
        Range("B9").Value = result
        Range("B9").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
    End If
    
    Exit Sub
    
HealthErrorHandler:
    result = "❌ Ошибка соединения с сервером: " & Err.Description
    Range("B9").Value = result
    Range("B9").Interior.Color = RGB(255, 182, 193) ' Светло-розовый
End Sub

' Функция для логирования запросов в Excel
Sub LogRequest(status As String, name As String, message As String, response As String)
    Dim lastRow As Long
    Dim logSheet As Worksheet
    
    ' Находим лист для логов или создаем его
    On Error Resume Next
    Set logSheet = Worksheets("Логи")
    On Error GoTo 0
    
    If logSheet Is Nothing Then
        Set logSheet = Worksheets.Add
        logSheet.Name = "Логи"
        ' Добавляем заголовки
        logSheet.Range("A1:E1").Value = Array("Время", "Статус", "Имя", "Сообщение", "Ответ")
        logSheet.Range("A1:E1").Font.Bold = True
        logSheet.Range("A1:E1").Interior.Color = RGB(200, 200, 200)
    End If
    
    ' Находим последнюю строку
    lastRow = logSheet.Cells(logSheet.Rows.Count, "A").End(xlUp).Row + 1
    
    ' Добавляем запись
    logSheet.Cells(lastRow, 1).Value = Now()
    logSheet.Cells(lastRow, 2).Value = status
    logSheet.Cells(lastRow, 3).Value = name
    logSheet.Cells(lastRow, 4).Value = message
    logSheet.Cells(lastRow, 5).Value = Left(response, 200) ' Ограничиваем длину ответа
    
    ' Автоподбор ширины колонок
    logSheet.Columns("A:E").AutoFit
End Sub

' Функция для очистки результатов
Sub ClearResults()
    Range("B7").Value = ""
    Range("B7").Interior.ColorIndex = xlNone
    Range("B9").Value = ""
    Range("B9").Interior.ColorIndex = xlNone
End Sub

' Функция для настройки интерфейса
Sub SetupInterface()
    ' Настройка основного листа
    ActiveSheet.Name = "SilentCalc API Test"
    
    ' Очищаем лист
    Cells.Clear
    
    ' Добавляем заголовок
    Range("A1").Value = "🔧 SilentCalc API - Тест связи"
    Range("A1").Font.Size = 16
    Range("A1").Font.Bold = True
    Range("A1").Font.Color = RGB(0, 100, 200)
    
    ' Добавляем поля ввода
    Range("A3").Value = "📝 Введите тестовые данные:"
    Range("A3").Font.Bold = True
    
    Range("A4").Value = "Имя:"
    Range("A5").Value = "Сообщение:"
    
    ' Добавляем поля результатов
    Range("A7").Value = "📊 Результат теста API:"
    Range("A7").Font.Bold = True
    
    Range("A9").Value = "❤️ Состояние сервера:"
    Range("A9").Font.Bold = True
    
    ' Добавляем кнопки (программно)
    Dim btn1 As Button
    Dim btn2 As Button
    Dim btn3 As Button
    Dim btn4 As Button
    
    Set btn1 = ActiveSheet.Buttons.Add(200, 50, 120, 30)
    btn1.Caption = "🚀 Тест API"
    btn1.OnAction = "TestAPIConnection"
    
    Set btn2 = ActiveSheet.Buttons.Add(330, 50, 120, 30)
    btn2.Caption = "❤️ Проверка сервера"
    btn2.OnAction = "CheckServerHealth"
    
    Set btn3 = ActiveSheet.Buttons.Add(460, 50, 120, 30)
    btn3.Caption = "🧹 Очистить"
    btn3.OnAction = "ClearResults"
    
    Set btn4 = ActiveSheet.Buttons.Add(590, 50, 120, 30)
    btn4.Caption = "⚙️ Настройка"
    btn4.OnAction = "SetupInterface"
    
    ' Настройка ширины колонок
    Columns("A:A").ColumnWidth = 25
    Columns("B:B").ColumnWidth = 50
    
    ' Добавляем примеры данных
    Range("B4").Value = "Тестовый пользователь"
    Range("B5").Value = "Привет от Excel клиента!"
    
    ' Добавляем инструкции
    Range("A11").Value = "📋 Инструкции:"
    Range("A11").Font.Bold = True
    Range("A12").Value = "1. Заполните поля 'Имя' и 'Сообщение'"
    Range("A13").Value = "2. Нажмите 'Тест API' для проверки связи"
    Range("A14").Value = "3. Нажмите 'Проверка сервера' для диагностики"
    Range("A15").Value = "4. Все запросы логируются на листе 'Логи'"
    
    ' Добавляем информацию о настройках
    Range("A17").Value = "⚙️ Настройки API:"
    Range("A17").Font.Bold = True
    Range("A18").Value = "URL: http://localhost:8000/api/hello/"
    Range("A19").Value = "API Key: silentcalc_api_key_2024"
    
    MsgBox "Интерфейс настроен! Убедитесь, что Django сервер запущен на localhost:8000", vbInformation, "SilentCalc API"
End Sub

' Функция для тестирования с разными данными
Sub TestWithSampleData()
    ' Тест 1: Обычные данные
    Range("B4").Value = "Иван Петров"
    Range("B5").Value = "Тест обычных данных"
    Call TestAPIConnection
    
    ' Небольшая пауза
    Application.Wait (Now + TimeValue("0:00:01"))
    
    ' Тест 2: Данные с кириллицей
    Range("B4").Value = "Мария Сидорова"
    Range("B5").Value = "Тест кириллических символов: привет мир!"
    Call TestAPIConnection
    
    ' Небольшая пауза
    Application.Wait (Now + TimeValue("0:00:01"))
    
    ' Тест 3: Длинное сообщение
    Range("B4").Value = "Алексей"
    Range("B5").Value = "Это очень длинное сообщение для тестирования обработки больших объемов данных в API системы SilentCalc"
    Call TestAPIConnection
    
    MsgBox "Выполнены тесты с различными типами данных. Проверьте результаты и логи.", vbInformation, "Тестирование завершено"
End Sub

' Функция для экспорта логов
Sub ExportLogs()
    Dim logSheet As Worksheet
    Dim fileName As String
    
    On Error Resume Next
    Set logSheet = Worksheets("Логи")
    On Error GoTo 0
    
    If logSheet Is Nothing Then
        MsgBox "Логи не найдены. Сначала выполните тест API.", vbExclamation, "Ошибка"
        Exit Sub
    End If
    
    ' Создаем имя файла с текущей датой и временем
    fileName = "SilentCalc_Logs_" & Format(Now(), "yyyy-mm-dd_hh-mm-ss") & ".csv"
    
    ' Экспортируем логи
    logSheet.Copy
    ActiveSheet.SaveAs fileName, xlCSV
    
    MsgBox "Логи экспортированы в файл: " & fileName, vbInformation, "Экспорт завершен"
End Sub
