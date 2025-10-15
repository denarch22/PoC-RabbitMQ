@echo off
echo 🚀 Iniciando PoC completa en terminales separadas...

echo Iniciando RabbitMQ...
docker-compose up -d

echo Esperando a que RabbitMQ esté listo...
timeout /t 10 /nobreak >nul

echo Compilando proyectos...
dotnet build >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Error en la compilación
    pause
    exit /b 1
)

echo ✅ Compilación exitosa

echo Abriendo terminales para los servicios...

echo 📡 Abriendo MessageGateway (Terminal 1)...
start "MessageGateway" cmd /k "cd /d %~dp0 && dotnet run --project MessageGateway"

echo 🌐 Abriendo WebClient (Terminal 2)...
start "WebClient" cmd /k "cd /d %~dp0 && dotnet run --project WebClient"

echo 📤 Abriendo MessageProducer (Terminal 3)...
start "MessageProducer" cmd /k "cd /d %~dp0 && dotnet run --project MessageProducer"

echo.
echo ✅ PoC iniciada en terminales separadas!
echo.
echo Servicios disponibles:
echo • Consola RabbitMQ: http://localhost:15672 (admin/admin123)
echo • Gateway WebSocket: http://localhost:5000
echo • Cliente Web: http://localhost:5001
echo.
echo Para parar todo: .\stop-all-windows.bat
echo.
pause
