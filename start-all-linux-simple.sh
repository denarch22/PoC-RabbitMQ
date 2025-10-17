#!/bin/bash

echo "🚀 Iniciando PoC de RabbitMQ (versión simple)..."

# Verificar Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker no está instalado"
    exit 1
fi

if ! docker info &> /dev/null; then
    echo "❌ Docker no está ejecutándose"
    exit 1
fi

echo "✅ Docker encontrado"

# Iniciar RabbitMQ
echo "🐰 Iniciando RabbitMQ..."
docker compose up -d

echo "Esperando a que RabbitMQ esté listo..."
sleep 10

# Verificar que RabbitMQ esté funcionando
echo "Verificando RabbitMQ..."
for i in {1..5}; do
    if curl -s http://localhost:15672 > /dev/null 2>&1; then
        echo "✅ RabbitMQ está funcionando"
        break
    else
        echo "Esperando más tiempo... (intento $i/5)"
        sleep 5
    fi
done

# Compilar proyectos
echo "🔨 Compilando proyectos..."
if ! dotnet build >/dev/null 2>&1; then
    echo "❌ Error en la compilación"
    exit 1
fi

echo "✅ Compilación exitosa"

echo ""
echo "🎯 PoC lista para usar!"
echo ""
echo "📋 Instrucciones para ejecutar los servicios:"
echo ""
echo "1️⃣ Abre una terminal y ejecuta:"
echo "   dotnet run --project MessageGateway"
echo ""
echo "2️⃣ Abre otra terminal y ejecuta:"
echo "   dotnet run --project WebClient"
echo ""
echo "3️⃣ Abre una tercera terminal y ejecuta:"
echo "   dotnet run --project MessageProducer"
echo ""
echo "🌐 Servicios disponibles:"
echo "• Consola RabbitMQ: http://localhost:15672 (admin/admin123)"
echo "• Gateway WebSocket: http://localhost:5000"
echo "• Cliente Web: http://localhost:5001"
echo ""
echo "🛑 Para parar todo: ./stop-all-linux.sh"
echo ""
