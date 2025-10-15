@echo off
echo 🛑 Deteniendo PoC de RabbitMQ...

echo Deteniendo servicios .NET...
taskkill /f /im dotnet.exe >nul 2>&1

echo Deteniendo RabbitMQ...
docker-compose down

echo ✅ PoC detenida exitosamente!
pause
