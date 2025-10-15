@echo off
echo 🛑 Deteniendo PoC completa...

echo Cerrando terminales de servicios...
taskkill /f /im cmd.exe /fi "WINDOWTITLE eq MessageGateway*" >nul 2>&1
taskkill /f /im cmd.exe /fi "WINDOWTITLE eq WebClient*" >nul 2>&1
taskkill /f /im cmd.exe /fi "WINDOWTITLE eq MessageProducer*" >nul 2>&1

echo Deteniendo servicios .NET...
taskkill /f /im dotnet.exe >nul 2>&1

echo Deteniendo RabbitMQ...
docker-compose down

echo ✅ PoC detenida completamente!
pause
