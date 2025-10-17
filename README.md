# 🐰 RabbitMQ PoC - Mensajería en Tiempo Real

Esta es una prueba de concepto para evaluar RabbitMQ como mecanismo de mensajería del servidor hacia el cliente en tiempo real, utilizando WebSockets para la entrega final.

## 📋 Descripción

El objetivo es publicar eventos desde un servicio backend y entregarlos a un cliente web mediante WebSocket, evaluando:

- **Latencia** entre publicar y recibir el mensaje
- **Confiabilidad** en escenarios de caídas
- **Facilidad de configuración** y monitoreo
- **Comparación** con alternativas como Kafka o WebSocket directo

## 🏗️ Arquitectura

```text
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   MessageProducer│───▶│   RabbitMQ      │───▶│  MessageGateway │
│   (.NET Console) │    │   (Docker)      │    │  (.NET WebAPI)  │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                                       │
                                                       ▼
                                               ┌─────────────────┐
                                               │   WebClient     │
                                               │   (HTML/JS)     │
                                               └─────────────────┘
```

### Componentes

1. **MessageProducer**: Aplicación de consola que publica mensajes JSON a RabbitMQ
2. **RabbitMQ**: Broker de mensajes ejecutándose en Docker
3. **MessageGateway**: Servicio web que consume de RabbitMQ y reenvía via WebSocket
4. **WebClient**: Cliente web que se conecta por WebSocket y muestra los mensajes

## 🚀 Instalación y Ejecución

### Prerrequisitos

- .NET 8.0 SDK
- Docker y Docker Compose
- CMD (Windows) o Bash (Linux)

### Comandos Rápidos

#### 🖥️ Windows (CMD)

```cmd
# ✅ RECOMENDADO: Inicio automático en terminales separadas
.\start-all-windows.bat

# ✅ RECOMENDADO: Parada automática completa
.\stop-all-windows.bat

# Inicio manual paso a paso
.\start-poc.bat
```

#### 🐧 Linux (Bash)

```bash
# ✅ RECOMENDADO: Inicio automático en terminales separadas
./start-all-linux.sh

# ✅ ALTERNATIVA: Inicio simple (sin abrir terminales automáticamente)
./start-all-linux-simple.sh

# ✅ RECOMENDADO: Parada automática completa
./stop-all-linux.sh

# Alternativa con Makefile
make start-all
make stop-all

# Inicio manual paso a paso
./start-poc.sh
```

## 📋 Guía de Uso Paso a Paso

### 1. Iniciar la PoC

#### Opción A: Automático (Recomendado)

```cmd
# Windows
.\start-all-windows.bat

# Linux
./start-all-linux.sh
```

#### Opción B: Manual

```cmd
# 1. Iniciar RabbitMQ
docker-compose up -d

# 2. Compilar proyectos
dotnet build

# 3. Ejecutar en terminales separadas:
# Terminal 1: MessageGateway
dotnet run --project MessageGateway

# Terminal 2: WebClient  
dotnet run --project WebClient

# Terminal 3: MessageProducer
dotnet run --project MessageProducer
```

### 2. Verificar que todo esté funcionando

**✅ Verificar servicios:**

- **RabbitMQ**: <http://localhost:15672> (admin/admin123)
- **Gateway WebSocket**: <http://localhost:5000>
- **Cliente Web**: <http://localhost:5001>

**✅ Verificar logs:**

- MessageGateway debe mostrar: `"Now listening on: http://localhost:5000"`
- WebClient debe mostrar: `"Now listening on: http://localhost:5001"`
- MessageProducer debe mostrar: `"Presiona Enter para enviar un mensaje..."`

### 3. Conectar el Cliente Web

1. **Abrir navegador** en <http://localhost:5001>
2. **Hacer clic en "Conectar"** (botón azul)
3. **Verificar conexión**: Debe aparecer "✅ Conectado" en verde
4. **Verificar estadísticas**: Debe mostrar "0 mensajes recibidos"

**📱 Interfaz del Cliente Web:**

```text
┌─────────────────────────────────────────┐
│ 🐰 PoC RabbitMQ - Cliente WebSocket     │
├─────────────────────────────────────────┤
│ Estado: ❌ Desconectado                 │
│ [🔵 Conectar] [🔴 Desconectar]          │
├─────────────────────────────────────────┤
│ 📊 Estadísticas:                        │
│ • Mensajes recibidos: 0                 │
│ • Latencia promedio: 0ms                │
│ • Último mensaje: -                     │
├─────────────────────────────────────────┤
│ 📝 Mensajes:                            │
│ (Lista vacía)                           │
└─────────────────────────────────────────┘
```

### 4. Enviar Mensajes JSON

1. **Abrir MessageProducer** (Terminal 3)
2. **Presionar Enter** para enviar un mensaje
3. **Verificar en el navegador**:
   - Aparece el mensaje en la lista
   - Se actualiza el contador de mensajes
   - Se muestra la latencia (típicamente 30-50ms)

**💻 Terminal MessageProducer:**

```cmd
C:\PoC-RabbitMQ> dotnet run --project MessageProducer
info: Microsoft.Hosting.Lifetime[0]
      Application started. Press Ctrl+C to shut down.

🐰 Productor de Mensajes RabbitMQ
Presiona Enter para enviar un mensaje...
> [Enter]

✅ Mensaje enviado: 123e4567-e89b-12d3-a456-426614174000
Presiona Enter para enviar un mensaje...
> [Enter]

✅ Mensaje enviado: 987fcdeb-51a2-43d1-b789-123456789abc
Presiona Enter para enviar un mensaje...
```

**📱 Cliente Web después de enviar mensajes:**

```text
┌─────────────────────────────────────────┐
│ 🐰 PoC RabbitMQ - Cliente WebSocket     │
├─────────────────────────────────────────┤
│ Estado: ✅ Conectado                    │
│ [🔵 Conectar] [🔴 Desconectar]          │
├─────────────────────────────────────────┤
│ 📊 Estadísticas:                        │
│ • Mensajes recibidos: 2                 │
│ • Latencia promedio: 42ms               │
│ • Último mensaje: hace 1s               │
├─────────────────────────────────────────┤
│ 📝 Mensajes:                            │
│ [1] 123e4567... - Latencia: 45ms        │
│ [2] 987fcdeb... - Latencia: 39ms        │
└─────────────────────────────────────────┘
```

### 5. Probar Funcionalidades

**🔄 Reconexión automática:**

- Desconectar el WebSocket (botón "Desconectar")
- Reconectar (botón "Conectar")
- Los mensajes siguen llegando

**📊 Estadísticas en tiempo real:**

- Contador de mensajes
- Latencia promedio
- Último mensaje recibido

**🎯 Envío continuo:**

- Presionar Enter repetidamente en MessageProducer
- Observar latencia y entrega confiable

### 6. Parar la PoC

```cmd
# Opción A: Automático
.\stop-all-windows.bat    # Windows
./stop-all-linux.sh       # Linux

# Opción B: Manual
# Ctrl+C en cada terminal
docker-compose down
```

### 7. Solución de Problemas Comunes

**❌ "Connection refused" en el cliente web:**

- Verificar que MessageGateway esté corriendo en puerto 5000
- Revisar logs: `"Now listening on: http://localhost:5000"`

**❌ No llegan mensajes al cliente:**

- Verificar que MessageProducer esté enviando mensajes
- Verificar que RabbitMQ esté corriendo: <http://localhost:15672>
- Revisar logs de MessageGateway para errores

**❌ Error de puerto en uso:**

- Parar todos los servicios: `.\stop-all-windows.bat`
- Esperar 5 segundos y volver a iniciar

**❌ Cliente web no carga:**

- Verificar que WebClient esté corriendo en puerto 5001
- Revisar logs: `"Now listening on: http://localhost:5001"`

**✅ Verificar que todo esté funcionando:**

```cmd
# Verificar puertos en uso
netstat -an | findstr "5000 5001 15672"

# Verificar contenedores Docker
docker ps

# Verificar procesos .NET
tasklist | findstr dotnet
```

## 🧪 Pruebas y Evaluación

### Prueba de Latencia

1. Abrir el cliente web en <http://localhost:5001>
2. Conectar el WebSocket
3. Ejecutar el productor y enviar mensajes
4. Observar la latencia reportada en la interfaz

**Métricas esperadas:**

- Latencia típica: 10-50ms
- Latencia máxima aceptable: <200ms

### Prueba de Confiabilidad

#### Escenario 1: Caída del Consumidor

1. Detener el MessageGateway
2. Enviar mensajes desde el productor
3. Reiniciar el MessageGateway
4. **Resultado esperado:** Los mensajes se pierden (RabbitMQ no tiene persistencia configurada)

#### Escenario 2: Caída del Cliente Web

1. Conectar cliente web
2. Cerrar el navegador
3. Enviar mensajes
4. Reabrir cliente web
5. **Resultado esperado:** Los mensajes se pierden (no hay reconexión automática)

#### Escenario 3: Caída de RabbitMQ

1. Detener RabbitMQ: `docker-compose down`
2. Intentar enviar mensajes
3. **Resultado esperado:** El productor falla, el gateway se desconecta

### Prueba de Monitoreo

1. Acceder a <http://localhost:15672>
2. Usuario: `admin`, Contraseña: `admin123`
3. Navegar a "Queues" para ver estadísticas
4. Navegar a "Exchanges" para ver el tráfico

## 📊 Resultados de Evaluación

### ✅ Ventajas de RabbitMQ

1. **Facilidad de configuración**: Setup simple con Docker
2. **Consola de gestión**: Interfaz web intuitiva para monitoreo
3. **Bajo overhead**: Latencia mínima para mensajes pequeños
4. **Flexibilidad**: Múltiples patrones de mensajería (pub/sub, work queues, etc.)
5. **Reconocimiento de mensajes**: Control fino sobre la entrega

### ❌ Desventajas de RabbitMQ

1. **Pérdida de mensajes**: Sin persistencia por defecto
2. **Escalabilidad limitada**: No está optimizado para alto throughput
3. **Dependencia externa**: Requiere infraestructura adicional
4. **Complejidad**: Más complejo que WebSocket directo para casos simples

### 🔄 Comparación con Alternativas

#### RabbitMQ vs Kafka

| Aspecto | RabbitMQ | Kafka |
|---------|----------|-------|
| **Latencia** | Muy baja (ms) | Media (10-100ms) |
| **Throughput** | Medio | Muy alto |
| **Persistencia** | Opcional | Por defecto |
| **Complejidad** | Media | Alta |
| **Uso recomendado** | Mensajería en tiempo real | Procesamiento de streams |

#### RabbitMQ vs WebSocket Directo

| Aspecto | RabbitMQ | WebSocket Directo |
|---------|----------|-------------------|
| **Latencia** | +5-10ms | Mínima |
| **Escalabilidad** | Mejor | Limitada |
| **Confiabilidad** | Mejor | Básica |
| **Complejidad** | Mayor | Mínima |
| **Uso recomendado** | Sistemas distribuidos | Aplicaciones simples |

## 🎯 Recomendación Preliminar

### ✅ RabbitMQ es Viable Para

- **Aplicaciones empresariales** que requieren confiabilidad
- **Sistemas distribuidos** con múltiples productores/consumidores
- **Casos de uso** donde la pérdida ocasional de mensajes es aceptable
- **Entornos** donde ya existe infraestructura de mensajería

### ❌ RabbitMQ NO es Recomendado Para

- **Aplicaciones simples** con un solo productor y consumidor
- **Casos críticos** donde no se puede perder ningún mensaje
- **Aplicaciones de muy alta frecuencia** (>10,000 msg/seg)
- **Prototipos rápidos** donde la simplicidad es prioritaria

### 🔧 Mejoras Sugeridas

1. **Configurar persistencia** para evitar pérdida de mensajes
2. **Implementar reconexión automática** en el cliente
3. **Agregar autenticación** para producción
4. **Configurar clustering** para alta disponibilidad
5. **Implementar dead letter queues** para mensajes fallidos

## 📁 Archivos por Plataforma

### 🖥️ Scripts de Windows

- `start-poc.bat` - Inicio manual paso a paso
- `start-all-windows.bat` - **Recomendado**: Inicio automático en terminales separadas
- `stop-poc.bat` - Parada manual
- `stop-all-windows.bat` - **Recomendado**: Parada automática completa

### 🐧 Scripts de Linux

- `start-poc.sh` - Inicio manual paso a paso
- `start-all-linux.sh` - **Recomendado**: Inicio automático en terminales separadas
- `start-all-linux-simple.sh` - **Alternativa**: Inicio simple (sin abrir terminales automáticamente)
- `stop-poc.sh` - Parada manual
- `stop-all-linux.sh` - **Recomendado**: Parada automática completa
- `test-latency.sh` - Prueba de latencia
- `Makefile` - Comandos automatizados (make start-all, make stop-all)

### 📊 Comparación de Scripts

| Función | Windows | Linux | Recomendado |
|---------|---------|-------|-------------|
| **Inicio automático** | `start-all-windows.bat` | `start-all-linux.sh` | ✅ Ambos |
| **Inicio simple** | ❌ No disponible | `start-all-linux-simple.sh` | 🐧 Para problemas con terminales |
| **Parada automática** | `stop-all-windows.bat` | `stop-all-linux.sh` | ✅ Ambos |
| **Inicio manual** | `start-poc.bat` | `start-poc.sh` | ⚠️ Solo si necesitas control |
| **Parada manual** | `stop-poc.bat` | `stop-poc.sh` | ⚠️ Solo si necesitas control |
| **Prueba de latencia** | ❌ No disponible | `test-latency.sh` | 🐧 Solo Linux |
| **Makefile** | ❌ No disponible | `make start-all` | 🐧 Solo Linux |

## 📁 Estructura del Proyecto

```text
PoC-RabbitMQ/
├── docker-compose.yml          # Configuración de RabbitMQ
├── MessageProducer/            # Productor de mensajes
│   ├── Models/EventMessage.cs
│   ├── Services/MessagePublisher.cs
│   └── Program.cs
├── MessageGateway/             # Gateway WebSocket
│   ├── Models/EventMessage.cs
│   ├── Services/WebSocketManager.cs
│   ├── Services/RabbitMQConsumer.cs
│   └── Program.cs
├── WebClient/                  # Cliente web
│   ├── wwwroot/index.html
│   └── Program.cs
├── 📁 Scripts Windows/
│   ├── start-poc.bat              # Inicio manual
│   ├── start-all-windows.bat      # Inicio automático (terminales separadas)
│   ├── stop-poc.bat               # Parada manual
│   └── stop-all-windows.bat       # Parada automática
├── 📁 Scripts Linux/
│   ├── start-poc.sh               # Inicio manual
│   ├── start-all-linux.sh         # Inicio automático (terminales separadas)
│   ├── stop-poc.sh                # Parada manual
│   ├── stop-all-linux.sh          # Parada automática
│   ├── test-latency.sh            # Prueba de latencia
│   └── Makefile                   # Comandos automatizados
└── README.md
```

## 🐛 Solución de Problemas

### Error: "Connection refused"

- Verificar que RabbitMQ esté ejecutándose: `docker ps`
- Verificar puertos: 5672 (AMQP), 15672 (Management)
- En Linux: verificar permisos de Docker: `sudo usermod -aG docker $USER`

### Error: "WebSocket connection failed"

- Verificar que MessageGateway esté ejecutándose en puerto 5000
- Verificar firewall/antivirus
- En Linux: verificar iptables: `sudo ufw status`

### Mensajes no llegan al cliente

- Verificar conexión WebSocket en el navegador (F12 → Network)
- Verificar logs del MessageGateway
- Verificar queue en la consola de RabbitMQ

### Problemas específicos de Linux

#### Docker Compose vs Docker Compose

```bash
# Versiones antiguas de Docker
docker-compose up -d

# Versiones nuevas de Docker (recomendado)
docker compose up -d
```

#### Error de permisos de Docker

```bash
sudo usermod -aG docker $USER
# Cerrar sesión y volver a iniciar
```

#### Error de puertos ocupados

```bash
# Verificar qué proceso usa el puerto
sudo netstat -tulpn | grep :5672
sudo netstat -tulpn | grep :15672

# Matar proceso si es necesario
sudo kill -9 <PID>
```

#### Error de .NET no encontrado

```bash
# Verificar instalación
dotnet --version

# Si no está instalado, seguir instrucciones de instalación arriba
```

#### Problemas con terminales automáticas

```bash
# Si el script automático falla, usa la versión simple
./start-all-linux-simple.sh

# Luego ejecuta manualmente en terminales separadas:
# Terminal 1: dotnet run --project MessageGateway
# Terminal 2: dotnet run --project WebClient  
# Terminal 3: dotnet run --project MessageProducer
```

## 🛠️ Comandos Útiles (Linux)

### Usando Makefile

```bash
make help           # Mostrar todos los comandos disponibles
make start          # Iniciar RabbitMQ
make stop           # Detener RabbitMQ
make build          # Compilar todos los proyectos
make clean          # Limpiar archivos de compilación
make gateway        # Ejecutar MessageGateway
make client         # Ejecutar WebClient
make producer       # Ejecutar MessageProducer
make test-latency   # Ejecutar prueba de latencia
make logs           # Ver logs de Docker
make status         # Ver estado de servicios
```

### Instalación automática

```bash
make install-deps   # Instalar dependencias del sistema
make install-dotnet # Instalar .NET 8.0
make install-docker # Instalar Docker
```

## 📝 Notas Adicionales

- Los mensajes se enrutan usando el patrón `events.*`
- La latencia se mide desde la publicación hasta la recepción en el cliente
- El cliente mantiene solo los últimos 50 mensajes en memoria
- Se incluye reconexión automática en el cliente web
- Compatible con Windows (CMD) y Linux (Bash)

---

**Desarrollado con .NET 8, RabbitMQ y WebSockets** 🚀
