#!/bin/bash

echo "🛑 Deteniendo PoC completa..."

# Detener servicios .NET
echo "Deteniendo servicios .NET..."
pkill -f "dotnet run --project MessageGateway" 2>/dev/null
pkill -f "dotnet run --project WebClient" 2>/dev/null
pkill -f "dotnet run --project MessageProducer" 2>/dev/null

# Detener RabbitMQ
echo "Deteniendo RabbitMQ..."
docker-compose down

echo "✅ PoC detenida completamente!"
