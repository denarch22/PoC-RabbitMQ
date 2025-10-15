using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using MessageProducer.Services;
using MessageProducer.Models;

var host = Host.CreateDefaultBuilder(args)
    .ConfigureServices(services =>
    {
        services.AddSingleton<MessagePublisher>();
    })
    .Build();

var logger = host.Services.GetRequiredService<ILogger<Program>>();
var publisher = host.Services.GetRequiredService<MessagePublisher>();

logger.LogInformation("Iniciando productor de mensajes...");
logger.LogInformation("Presiona cualquier tecla para enviar un mensaje, 'q' para salir");

var random = new Random();
var eventTypes = new[] { "user.login", "user.logout", "order.created", "order.updated", "system.alert" };

while (true)
{
    var key = Console.ReadKey(true);
    
    if (key.KeyChar == 'q')
        break;

    var message = new EventMessage
    {
        Id = Guid.NewGuid().ToString(),
        Timestamp = DateTime.UtcNow,
        EventType = eventTypes[random.Next(eventTypes.Length)],
        Data = new
        {
            userId = random.Next(1, 1000),
            sessionId = Guid.NewGuid().ToString(),
            additionalInfo = $"Mensaje generado a las {DateTime.UtcNow:HH:mm:ss.fff}"
        }
    };

    try
    {
        publisher.PublishMessage(message);
        Console.WriteLine($"✓ Mensaje enviado: {message.EventType} (ID: {message.Id})");
    }
    catch (Exception ex)
    {
        Console.WriteLine($"✗ Error enviando mensaje: {ex.Message}");
    }
}

logger.LogInformation("Cerrando productor...");
publisher.Dispose();
