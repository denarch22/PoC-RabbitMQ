using MessageGateway.Services;
using System.Net.WebSockets;

var builder = WebApplication.CreateBuilder(args);

// Agregar servicios
builder.Services.AddSingleton<MessageGateway.Services.WebSocketManager>();
builder.Services.AddHostedService<RabbitMQConsumer>();

var app = builder.Build();

// Configurar WebSocket
app.UseWebSockets();

// Middleware para manejar WebSocket
app.Use(async (context, next) =>
{
    if (context.Request.Path == "/ws")
    {
        if (context.WebSockets.IsWebSocketRequest)
        {
            var webSocket = await context.WebSockets.AcceptWebSocketAsync();
            var webSocketManager = context.RequestServices.GetRequiredService<MessageGateway.Services.WebSocketManager>();
            
            webSocketManager.AddConnection(webSocket);
            
            // Mantener la conexión abierta
            var buffer = new byte[1024 * 4];
            while (webSocket.State == WebSocketState.Open)
            {
                try
                {
                    var result = await webSocket.ReceiveAsync(new ArraySegment<byte>(buffer), CancellationToken.None);
                    if (result.MessageType == WebSocketMessageType.Close)
                    {
                        await webSocket.CloseAsync(WebSocketCloseStatus.NormalClosure, "", CancellationToken.None);
                        break;
                    }
                }
                catch (WebSocketException)
                {
                    break;
                }
            }
            
            webSocketManager.RemoveConnection(webSocket);
        }
        else
        {
            context.Response.StatusCode = 400;
        }
    }
    else
    {
        await next();
    }
});

// Servir archivos estáticos
app.UseDefaultFiles();
app.UseStaticFiles();

app.Run();
