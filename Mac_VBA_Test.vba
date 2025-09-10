' =====================================================
' SilentCalc API - Версия для Mac и проблемных систем
' Версия: 1.0.0
' Дата: 10.09.2025
' =====================================================

' Простая функция для тестирования API с альтернативным HTTP объектом
Sub TestAPIMac()
    ' Тестирование связи с SilentCalc API (версия для Mac)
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
    name = "Excel Тестер (Mac)"
    message = "Привет от Excel клиента на Mac!"
    
    ' Формируем JSON данные
    jsonData = "{""name"": """ & name & """, ""message"": """ & message & """}"
    
    ' Пробуем разные HTTP объекты
    On Error Resume Next
    
    ' Попытка 1: MSXML2.XMLHTTP
    Set http = CreateObject("MSXML2.XMLHTTP")
    If Err.Number <> 0 Then
        Err.Clear
        ' Попытка 2: MSXML2.XMLHTTP.6.0
        Set http = CreateObject("MSXML2.XMLHTTP.6.0")
        If Err.Number <> 0 Then
            Err.Clear
            ' Попытка 3: WinHttp.WinHttpRequest
            Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
            If Err.Number <> 0 Then
                Err.Clear
                ' Попытка 4: WinHttp.WinHttpRequest.5.1
                Set http = CreateObject("WinHttp.WinHttpRequest")
                If Err.Number <> 0 Then
                    MsgBox "❌ Не удалось создать HTTP объект. Возможные решения:" & vbCrLf & vbCrLf & _
                           "1. Установите Microsoft XML Core Services" & vbCrLf & _
                           "2. Используйте HTML тестер (test_api.html)" & vbCrLf & _
                           "3. Используйте Python тестер (test_api_client.py)", vbCritical, "SilentCalc API Error"
                    Exit Sub
                End If
            End If
        End If
    End If
    
    On Error GoTo ErrorHandler
    
    ' Настраиваем запрос
    http.Open "POST", url, False
    http.setRequestHeader "Content-Type", "application/json"
    http.setRequestHeader "X-API-Key", apiKey
    
    ' Отправляем запрос
    http.send jsonData
    
    ' Проверяем статус ответа
    If http.Status = 200 Then
        response = http.responseText
        ' Парсим JSON ответ (упрощенно)
        If InStr(response, "Hello World") > 0 Then
            result = "✅ Успешно! Сервер ответил: " & response
            MsgBox result, vbInformation, "SilentCalc API Test (Mac)"
        Else
            result = "❌ Ошибка в ответе сервера: " & response
            MsgBox result, vbExclamation, "SilentCalc API Test (Mac)"
        End If
    Else
        result = "❌ Ошибка HTTP " & http.Status & ": " & http.responseText
        MsgBox result, vbExclamation, "SilentCalc API Test (Mac)"
    End If
    
    Exit Sub
    
ErrorHandler:
    result = "❌ Ошибка соединения: " & Err.Description
    MsgBox result, vbCritical, "SilentCalc API Test (Mac)"
End Sub

' Функция для проверки доступных HTTP объектов
Sub CheckHTTPObjects()
    Dim objList As String
    Dim testObj As Object
    
    objList = "Проверка доступных HTTP объектов:" & vbCrLf & vbCrLf
    
    ' Тест 1: MSXML2.XMLHTTP
    On Error Resume Next
    Set testObj = CreateObject("MSXML2.XMLHTTP")
    If Err.Number = 0 Then
        objList = objList & "✅ MSXML2.XMLHTTP - Доступен" & vbCrLf
        Set testObj = Nothing
    Else
        objList = objList & "❌ MSXML2.XMLHTTP - Недоступен" & vbCrLf
        Err.Clear
    End If
    
    ' Тест 2: MSXML2.XMLHTTP.6.0
    Set testObj = CreateObject("MSXML2.XMLHTTP.6.0")
    If Err.Number = 0 Then
        objList = objList & "✅ MSXML2.XMLHTTP.6.0 - Доступен" & vbCrLf
        Set testObj = Nothing
    Else
        objList = objList & "❌ MSXML2.XMLHTTP.6.0 - Недоступен" & vbCrLf
        Err.Clear
    End If
    
    ' Тест 3: WinHttp.WinHttpRequest.5.1
    Set testObj = CreateObject("WinHttp.WinHttpRequest.5.1")
    If Err.Number = 0 Then
        objList = objList & "✅ WinHttp.WinHttpRequest.5.1 - Доступен" & vbCrLf
        Set testObj = Nothing
    Else
        objList = objList & "❌ WinHttp.WinHttpRequest.5.1 - Недоступен" & vbCrLf
        Err.Clear
    End If
    
    ' Тест 4: WinHttp.WinHttpRequest
    Set testObj = CreateObject("WinHttp.WinHttpRequest")
    If Err.Number = 0 Then
        objList = objList & "✅ WinHttp.WinHttpRequest - Доступен" & vbCrLf
        Set testObj = Nothing
    Else
        objList = objList & "❌ WinHttp.WinHttpRequest - Недоступен" & vbCrLf
        Err.Clear
    End If
    
    On Error GoTo 0
    
    objList = objList & vbCrLf & "Рекомендации:" & vbCrLf
    objList = objList & "• Если все объекты недоступны, используйте HTML тестер" & vbCrLf
    objList = objList & "• Или установите Microsoft XML Core Services"
    
    MsgBox objList, vbInformation, "SilentCalc HTTP Objects Check"
End Sub

' Функция для создания кнопок на Mac
Sub CreateMacButtons()
    Dim btn1 As Button
    Dim btn2 As Button
    Dim btn3 As Button
    
    ' Удаляем существующие кнопки (если есть)
    On Error Resume Next
    ActiveSheet.Buttons.Delete
    On Error GoTo 0
    
    ' Создаем кнопку тестирования API
    Set btn1 = ActiveSheet.Buttons.Add(100, 50, 200, 40)
    btn1.Caption = "🚀 Тест API (Mac)"
    btn1.OnAction = "TestAPIMac"
    
    ' Создаем кнопку проверки HTTP объектов
    Set btn2 = ActiveSheet.Buttons.Add(320, 50, 200, 40)
    btn2.Caption = "🔍 Проверка HTTP"
    btn2.OnAction = "CheckHTTPObjects"
    
    ' Создаем кнопку проверки сервера
    Set btn3 = ActiveSheet.Buttons.Add(540, 50, 200, 40)
    btn3.Caption = "❤️ Проверка сервера"
    btn3.OnAction = "CheckServerHealthMac"
    
    ' Настраиваем внешний вид кнопок
    btn1.Font.Size = 12
    btn1.Font.Bold = True
    btn2.Font.Size = 12
    btn2.Font.Bold = True
    btn3.Font.Size = 12
    btn3.Font.Bold = True
    
    ' Добавляем заголовок
    Range("A1").Value = "🍎 SilentCalc API - Версия для Mac"
    Range("A1").Font.Size = 16
    Range("A1").Font.Bold = True
    Range("A1").Font.Color = RGB(0, 100, 200)
    
    ' Добавляем инструкции
    Range("A3").Value = "📋 Инструкции:"
    Range("A3").Font.Bold = True
    Range("A4").Value = "1. Убедитесь, что Django сервер запущен на localhost:8000"
    Range("A5").Value = "2. Нажмите '🔍 Проверка HTTP' для диагностики"
    Range("A6").Value = "3. Нажмите '🚀 Тест API (Mac)' для тестирования"
    Range("A7").Value = "4. При ошибках используйте HTML тестер (test_api.html)"
    
    ' Добавляем информацию о настройках
    Range("A9").Value = "⚙️ Настройки API:"
    Range("A9").Font.Bold = True
    Range("A10").Value = "URL: http://localhost:8000/api/hello/"
    Range("A11").Value = "API Key: silentcalc_api_key_2024"
    
    ' Добавляем информацию о проблемах
    Range("A13").Value = "⚠️ Решение проблем:"
    Range("A13").Font.Bold = True
    Range("A14").Value = "• Ошибка 429: Используйте HTML тестер"
    Range("A15").Value = "• Ошибка соединения: Проверьте сервер"
    Range("A16").Value = "• Альтернатива: test_api_client.py"
    
    ' Настройка ширины колонок
    Columns("A:A").ColumnWidth = 50
    
    MsgBox "Кнопки для Mac созданы! Сначала нажмите '🔍 Проверка HTTP' для диагностики.", vbInformation, "SilentCalc API (Mac)"
End Sub

' Функция для проверки состояния сервера (версия для Mac)
Sub CheckServerHealthMac()
    Dim http As Object
    Dim url As String
    Dim response As String
    Dim result As String
    
    ' Настройки API
    url = "http://localhost:8000/api/health/"
    
    ' Пробуем создать HTTP объект
    On Error Resume Next
    Set http = CreateObject("MSXML2.XMLHTTP")
    If Err.Number <> 0 Then
        Err.Clear
        Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
        If Err.Number <> 0 Then
            MsgBox "❌ Не удалось создать HTTP объект для проверки сервера.", vbCritical, "SilentCalc Server Health"
            Exit Sub
        End If
    End If
    
    On Error GoTo HealthErrorHandler
    
    ' Настраиваем запрос
    http.Open "GET", url, False
    
    ' Отправляем запрос
    http.send
    
    ' Проверяем статус ответа
    If http.Status = 200 Then
        response = http.responseText
        If InStr(response, "healthy") > 0 Then
            result = "✅ Сервер работает корректно: " & response
            MsgBox result, vbInformation, "SilentCalc Server Health (Mac)"
        Else
            result = "⚠️ Сервер отвечает, но статус неопределен: " & response
            MsgBox result, vbExclamation, "SilentCalc Server Health (Mac)"
        End If
    Else
        result = "❌ Сервер недоступен. HTTP " & http.Status & ": " & http.responseText
        MsgBox result, vbExclamation, "SilentCalc Server Health (Mac)"
    End If
    
    Exit Sub
    
HealthErrorHandler:
    result = "❌ Ошибка соединения с сервером: " & Err.Description
    MsgBox result, vbCritical, "SilentCalc Server Health (Mac)"
End Sub
