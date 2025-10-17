#!/bin/bash

echo "🚀 Iniciando PoC completa en terminales separadas..."

# Verificar si estamos en WSL
if grep -q Microsoft /proc/version 2>/dev/null; then
    echo "🔧 Detectado WSL - usando comandos de Windows para abrir terminales"
    
    # Iniciar RabbitMQ
    echo "Iniciando RabbitMQ..."
    docker compose up -d
    
    echo "Esperando a que RabbitMQ esté listo..."
    sleep 10
    
    # Compilar proyectos
    echo "Compilando proyectos..."
    if ! dotnet build >/dev/null 2>&1; then
        echo "❌ Error en la compilación"
        exit 1
    fi
    
    echo "✅ Compilación exitosa"
    
    # Abrir terminales usando cmd.exe desde WSL
    echo "📡 Abriendo MessageGateway (Terminal 1)..."
    cmd.exe /c "start \"MessageGateway\" cmd /k \"cd /d $(wslpath -w $(pwd)) && dotnet run --project MessageGateway\""
    
    echo "🌐 Abriendo WebClient (Terminal 2)..."
    cmd.exe /c "start \"WebClient\" cmd /k \"cd /d $(wslpath -w $(pwd)) && dotnet run --project WebClient\""
    
    echo "📤 Abriendo MessageProducer (Terminal 3)..."
    cmd.exe /c "start \"MessageProducer\" cmd /k \"cd /d $(wslpath -w $(pwd)) && dotnet run --project MessageProducer\""
    
else
    # Linux nativo
    echo "🐧 Detectado Linux nativo"
    
    # Verificar si tenemos terminales disponibles
    if command -v gnome-terminal >/dev/null 2>&1; then
        TERMINAL_CMD="gnome-terminal"
    elif command -v xterm >/dev/null 2>&1; then
        TERMINAL_CMD="xterm"
    elif command -v konsole >/dev/null 2>&1; then
        TERMINAL_CMD="konsole"
    else
        echo "❌ No se encontró terminal gráfico disponible"
        echo "Ejecuta manualmente en terminales separadas:"
        echo "Terminal 1: dotnet run --project MessageGateway"
        echo "Terminal 2: dotnet run --project WebClient"
        echo "Terminal 3: dotnet run --project MessageProducer"
        exit 1
    fi
    
    # Iniciar RabbitMQ
    echo "Iniciando RabbitMQ..."
    docker compose up -d
    
    echo "Esperando a que RabbitMQ esté listo..."
    sleep 10
    
    # Compilar proyectos
    echo "Compilando proyectos..."
    if ! dotnet build >/dev/null 2>&1; then
        echo "❌ Error en la compilación"
        exit 1
    fi
    
    echo "✅ Compilación exitosa"
    
    # Abrir terminales
    echo "📡 Abriendo MessageGateway (Terminal 1)..."
    $TERMINAL_CMD --title="MessageGateway" -- bash -c "cd $(pwd) && dotnet run --project MessageGateway; read -p 'Presiona Enter para cerrar...'"
    
    echo "🌐 Abriendo WebClient (Terminal 2)..."
    $TERMINAL_CMD --title="WebClient" -- bash -c "cd $(pwd) && dotnet run --project WebClient; read -p 'Presiona Enter para cerrar...'"
    
    echo "📤 Abriendo MessageProducer (Terminal 3)..."
    $TERMINAL_CMD --title="MessageProducer" -- bash -c "cd $(pwd) && dotnet run --project MessageProducer; read -p 'Presiona Enter para cerrar...'"
fi

echo ""
echo "✅ PoC iniciada en terminales separadas!"
echo ""
echo "Servicios disponibles:"
echo "• Consola RabbitMQ: http://localhost:15672 (admin/admin123)"
echo "• Gateway WebSocket: http://localhost:5000"
echo "• Cliente Web: http://localhost:5001"
echo ""
echo "Para parar todo: ./stop-all-linux.sh"
echo ""
