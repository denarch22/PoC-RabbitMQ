@echo off
echo 🐰 Iniciando PoC de RabbitMQ...

echo Verificando Docker...
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ✗ Docker no está instalado o no está ejecutándose
    pause
    exit /b 1
)
echo ✓ Docker encontrado

echo Iniciando RabbitMQ...
docker-compose up -d

echo Esperando a que RabbitMQ esté listo...
timeout /t 10 /nobreak >nul

echo Compilando proyectos...
dotnet build
if %errorlevel% neq 0 (
    echo ✗ Error compilando proyectos
    pause
    exit /b 1
)
echo ✓ Proyectos compilados exitosamente

echo.
echo 🚀 PoC iniciada exitosamente!
echo.
echo Accesos disponibles:
echo • Consola RabbitMQ: http://localhost:15672 (admin/admin123)
echo • Gateway WebSocket: http://localhost:5000
echo • Cliente Web: http://localhost:5001
echo.
echo Para ejecutar los servicios:
echo 1. Terminal 1: dotnet run --project MessageGateway
echo 2. Terminal 2: dotnet run --project WebClient
echo 3. Terminal 3: dotnet run --project MessageProducer
echo.
pause
