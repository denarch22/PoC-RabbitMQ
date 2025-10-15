#!/bin/bash

# Script para probar latencia en Linux
echo "🧪 Iniciando prueba de latencia..."

# Verificar que los servicios estén ejecutándose
echo "Verificando servicios..."

# Verificar RabbitMQ
if ! curl -s http://localhost:15672 > /dev/null 2>&1; then
    echo "✗ RabbitMQ no está ejecutándose"
    echo "Ejecuta: docker-compose up -d"
    exit 1
fi

# Verificar Gateway
if ! curl -s http://localhost:5000 > /dev/null 2>&1; then
    echo "✗ MessageGateway no está ejecutándose"
    echo "Ejecuta: dotnet run --project MessageGateway"
    exit 1
fi

echo "✓ Servicios verificados"

# Crear archivo de resultados
RESULTS_FILE="latency-test-$(date +%Y%m%d-%H%M%S).txt"
echo "Resultados de prueba de latencia - $(date)" > $RESULTS_FILE
echo "================================================" >> $RESULTS_FILE

echo ""
echo "📊 Prueba de latencia iniciada"
echo "Los resultados se guardarán en: $RESULTS_FILE"
echo ""
echo "Instrucciones:"
echo "1. Abre http://localhost:5001 en tu navegador"
echo "2. Conecta el WebSocket"
echo "3. En otra terminal ejecuta: dotnet run --project MessageProducer"
echo "4. Envía varios mensajes y observa las latencias"
echo "5. Presiona Ctrl+C cuando termines"
echo ""

# Función para capturar latencias del log del gateway
monitor_latency() {
    echo "Monitoreando latencias del MessageGateway..."
    echo "Latencias detectadas:" >> $RESULTS_FILE
    
    # Buscar logs de latencia en el output del gateway
    # Esto es una aproximación - en producción usarías un sistema de logging más robusto
    tail -f /dev/null | while read line; do
        if echo "$line" | grep -q "Latencia:"; then
            echo "$(date): $line" >> $RESULTS_FILE
            echo "Latencia detectada: $line"
        fi
    done
}

# Iniciar monitoreo en background
monitor_latency &
MONITOR_PID=$!

# Esperar hasta que el usuario presione Ctrl+C
trap "kill $MONITOR_PID 2>/dev/null; echo ''; echo 'Prueba finalizada. Resultados en:' $RESULTS_FILE; exit 0" INT

# Mantener el script ejecutándose
while true; do
    sleep 1
done

