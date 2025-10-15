using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Newtonsoft.Json;
using MessageGateway.Models;
using MessageGateway.Services;
using System.Text;

namespace MessageGateway.Services;

public class RabbitMQConsumer : BackgroundService
{
    private readonly IConnection _connection;
    private readonly IModel _channel;
    private readonly WebSocketManager _webSocketManager;
    private readonly ILogger<RabbitMQConsumer> _logger;
    private readonly string _exchangeName = "events.exchange";
    private readonly string _queueName = "events.queue";

    public RabbitMQConsumer(WebSocketManager webSocketManager, ILogger<RabbitMQConsumer> logger)
    {
        _webSocketManager = webSocketManager;
        _logger = logger;

        var factory = new ConnectionFactory
        {
            HostName = "localhost",
            Port = 5672,
            UserName = "admin",
            Password = "admin123",
            VirtualHost = "/"
        };

        _connection = factory.CreateConnection();
        _channel = _connection.CreateModel();

        // Declarar exchange y queue
        _channel.ExchangeDeclare(
            exchange: _exchangeName,
            type: ExchangeType.Topic,
            durable: true,
            autoDelete: false);

        _channel.QueueDeclare(
            queue: _queueName,
            durable: true,
            exclusive: false,
            autoDelete: false);

        _channel.QueueBind(
            queue: _queueName,
            exchange: _exchangeName,
            routingKey: "events.*");

        // Configurar QoS para procesar un mensaje a la vez
        _channel.BasicQos(prefetchSize: 0, prefetchCount: 1, global: false);

        _logger.LogInformation("Consumidor RabbitMQ configurado exitosamente");
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var consumer = new EventingBasicConsumer(_channel);
        
        consumer.Received += async (model, ea) =>
        {
            try
            {
                var body = ea.Body.ToArray();
                var messageJson = Encoding.UTF8.GetString(body);
                
                _logger.LogInformation("Mensaje recibido de RabbitMQ: {MessageId}", ea.BasicProperties.MessageId);

                // Deserializar mensaje
                var originalMessage = JsonConvert.DeserializeObject<EventMessage>(messageJson);
                if (originalMessage == null)
                {
                    _logger.LogWarning("No se pudo deserializar el mensaje");
                    return;
                }

                // Calcular latencia
                var receivedAt = DateTime.UtcNow;
                var latency = (long)(receivedAt - originalMessage.Timestamp).TotalMilliseconds;

                // Crear mensaje enriquecido
                var enrichedMessage = new EventMessage
                {
                    Id = originalMessage.Id,
                    Timestamp = originalMessage.Timestamp,
                    EventType = originalMessage.EventType,
                    Data = originalMessage.Data,
                    Source = originalMessage.Source,
                    ReceivedAt = receivedAt,
                    LatencyMs = latency
                };

                // Enviar a todos los clientes WebSocket conectados
                await _webSocketManager.BroadcastMessageAsync(enrichedMessage);

                _logger.LogInformation("Mensaje procesado y enviado a {ConnectionCount} clientes. Latencia: {Latency}ms", 
                    _webSocketManager.GetConnectionCount(), latency);

                // Confirmar procesamiento del mensaje
                _channel.BasicAck(deliveryTag: ea.DeliveryTag, multiple: false);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error procesando mensaje de RabbitMQ");
                
                // Rechazar mensaje y no reintentarlo
                _channel.BasicNack(deliveryTag: ea.DeliveryTag, multiple: false, requeue: false);
            }
        };

        _channel.BasicConsume(
            queue: _queueName,
            autoAck: false,
            consumer: consumer);

        _logger.LogInformation("Consumidor RabbitMQ iniciado");

        // Mantener el servicio ejecutándose
        while (!stoppingToken.IsCancellationRequested)
        {
            await Task.Delay(1000, stoppingToken);
        }
    }

    public override void Dispose()
    {
        _channel?.Close();
        _connection?.Close();
        _channel?.Dispose();
        _connection?.Dispose();
        base.Dispose();
    }
}
