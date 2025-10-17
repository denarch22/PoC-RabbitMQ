#!/bin/bash

# Script para detener la PoC de RabbitMQ en Linux
echo "🛑 Deteniendo PoC de RabbitMQ..."

# Detener contenedores
echo "Deteniendo contenedores Docker..."
docker compose down

# Limpiar volúmenes (opcional)
read -p "¿Deseas eliminar los datos de RabbitMQ? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Eliminando volúmenes..."
    docker compose down -v
    docker volume prune -f
fi

echo "✓ PoC detenida exitosamente"

