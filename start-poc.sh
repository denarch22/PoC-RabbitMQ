#!/bin/bash

# Script para iniciar la PoC de RabbitMQ en Linux
echo "🐰 Iniciando PoC de RabbitMQ..."

# Verificar si Docker está ejecutándose
echo "Verificando Docker..."
if ! command -v docker &> /dev/null; then
    echo "✗ Docker no está instalado"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo "✗ Docker no está ejecutándose"
    exit 1
fi

echo "✓ Docker encontrado"

# Iniciar RabbitMQ con Docker Compose
echo "Iniciando RabbitMQ..."
docker-compose up -d

# Esperar a que RabbitMQ esté listo
echo "Esperando a que RabbitMQ esté listo..."
sleep 10

# Verificar que RabbitMQ esté funcionando
echo "Verificando RabbitMQ..."
for i in {1..5}; do
    if curl -s http://localhost:15672 > /dev/null 2>&1; then
        echo "✓ RabbitMQ está funcionando"
        break
    else
        echo "Esperando más tiempo... (intento $i/5)"
        sleep 5
    fi
done

# Compilar proyectos
echo "Compilando proyectos..."
dotnet build

if [ $? -ne 0 ]; then
    echo "✗ Error compilando proyectos"
    exit 1
fi

echo "✓ Proyectos compilados exitosamente"

# Mostrar información de acceso
echo ""
echo "🚀 PoC iniciada exitosamente!"
echo ""
echo "Accesos disponibles:"
echo "• Consola RabbitMQ: http://localhost:15672 (admin/admin123)"
echo "• Gateway WebSocket: http://localhost:5000"
echo "• Cliente Web: http://localhost:5001"
echo ""
echo "Para ejecutar los servicios:"
echo "1. Terminal 1: dotnet run --project MessageGateway"
echo "2. Terminal 2: dotnet run --project WebClient"
echo "3. Terminal 3: dotnet run --project MessageProducer"
echo ""
echo "Presiona Enter para continuar..."
read
