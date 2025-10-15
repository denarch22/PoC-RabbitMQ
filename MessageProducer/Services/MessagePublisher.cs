using RabbitMQ.Client;
using Microsoft.Extensions.Logging;
using Newtonsoft.Json;
using MessageProducer.Models;

namespace MessageProducer.Services;

public class MessagePublisher : IDisposable
{
    private readonly IConnection _connection;
    private readonly IModel _channel;
    private readonly ILogger<MessagePublisher> _logger;
    private readonly string _exchangeName = "events.exchange";
    private readonly string _routingKey = "events.realtime";

    public MessagePublisher(ILogger<MessagePublisher> logger)
    {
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

        // Declarar exchange
        _channel.ExchangeDeclare(
            exchange: _exchangeName,
            type: ExchangeType.Topic,
            durable: true,
            autoDelete: false);

        _logger.LogInformation("Conectado a RabbitMQ exitosamente");
    }

    public void PublishMessage(EventMessage message)
    {
        try
        {
            var messageJson = JsonConvert.SerializeObject(message);
            var body = System.Text.Encoding.UTF8.GetBytes(messageJson);

            var properties = _channel.CreateBasicProperties();
            properties.Persistent = true;
            properties.MessageId = message.Id;
            properties.Timestamp = new AmqpTimestamp(((DateTimeOffset)message.Timestamp).ToUnixTimeSeconds());
            properties.Type = message.EventType;

            _channel.BasicPublish(
                exchange: _exchangeName,
                routingKey: _routingKey,
                basicProperties: properties,
                body: body);

            _logger.LogInformation("Mensaje publicado: {MessageId} - {EventType}", message.Id, message.EventType);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error al publicar mensaje: {MessageId}", message.Id);
            throw;
        }
    }

    public void Dispose()
    {
        _channel?.Close();
        _connection?.Close();
        _channel?.Dispose();
        _connection?.Dispose();
    }
}
