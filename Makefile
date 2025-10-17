# Makefile para PoC RabbitMQ
.PHONY: help start stop build clean test-latency

# Variables
DOCKER_COMPOSE = docker compose
DOTNET = dotnet

help: ## Mostrar ayuda
	@echo "Comandos disponibles:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

start: ## Iniciar la PoC completa
	@echo "🐰 Iniciando PoC de RabbitMQ..."
	$(DOCKER_COMPOSE) up -d
	@echo "Esperando a que RabbitMQ esté listo..."
	@sleep 10
	@echo "✓ RabbitMQ iniciado"
	@echo "Ahora ejecuta en terminales separadas:"
	@echo "  make gateway    # Terminal 1"
	@echo "  make client     # Terminal 2"
	@echo "  make producer   # Terminal 3"

start-all: ## Iniciar PoC completa en terminales separadas
	@echo "🚀 Iniciando PoC completa en terminales separadas..."
	@chmod +x start-all-linux.sh
	@./start-all-linux.sh

stop: ## Detener la PoC
	@echo "🛑 Deteniendo PoC..."
	$(DOCKER_COMPOSE) down
	@echo "✓ PoC detenida"

stop-all: ## Detener PoC completa (incluye terminales)
	@echo "🛑 Deteniendo PoC completa..."
	@chmod +x stop-all-linux.sh
	@./stop-all-linux.sh

build: ## Compilar todos los proyectos
	@echo "🔨 Compilando proyectos..."
	$(DOTNET) build
	@echo "✓ Compilación completada"

clean: ## Limpiar archivos de compilación
	@echo "🧹 Limpiando archivos de compilación..."
	$(DOTNET) clean
	@echo "✓ Limpieza completada"

gateway: ## Ejecutar MessageGateway
	@echo "🚀 Iniciando MessageGateway..."
	cd MessageGateway && $(DOTNET) run

client: ## Ejecutar WebClient
	@echo "🌐 Iniciando WebClient..."
	cd WebClient && $(DOTNET) run

producer: ## Ejecutar MessageProducer
	@echo "📤 Iniciando MessageProducer..."
	cd MessageProducer && $(DOTNET) run

test-latency: ## Ejecutar prueba de latencia
	@echo "🧪 Iniciando prueba de latencia..."
	@chmod +x test-latency.sh
	@./test-latency.sh

logs: ## Mostrar logs de Docker
	$(DOCKER_COMPOSE) logs -f

status: ## Mostrar estado de los servicios
	@echo "Estado de Docker:"
	@docker ps --filter "name=rabbitmq-poc"
	@echo ""
	@echo "Puertos en uso:"
	@netstat -tulpn 2>/dev/null | grep -E ':(5672|15672|5000|5001)' || echo "No se encontraron puertos en uso"

install-deps: ## Instalar dependencias del sistema (Ubuntu/Debian)
	@echo "📦 Instalando dependencias..."
	sudo apt-get update
	sudo apt-get install -y curl wget gnupg2 software-properties-common
	@echo "✓ Dependencias instaladas"

install-dotnet: ## Instalar .NET 8.0 (Ubuntu/Debian)
	@echo "🔧 Instalando .NET 8.0..."
	wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb -O packages-microsoft-prod.deb
	sudo dpkg -i packages-microsoft-prod.deb
	sudo apt-get update
	sudo apt-get install -y dotnet-sdk-8.0
	@echo "✓ .NET 8.0 instalado"

install-docker: ## Instalar Docker (Ubuntu/Debian)
	@echo "🐳 Instalando Docker..."
	sudo apt-get update
	sudo apt-get install -y docker.io docker-compose
	sudo systemctl start docker
	sudo systemctl enable docker
	sudo usermod -aG docker $$USER
	@echo "✓ Docker instalado"
	@echo "⚠️  Reinicia la sesión para aplicar los cambios de grupo"

