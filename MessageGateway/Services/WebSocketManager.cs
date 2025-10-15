using System.Net.WebSockets;
using System.Text;
using Newtonsoft.Json;
using MessageGateway.Models;

namespace MessageGateway.Services;

public class WebSocketManager
{
    private readonly List<WebSocket> _connections = new();
    private readonly object _lock = new();
    private readonly ILogger<WebSocketManager> _logger;

    public WebSocketManager(ILogger<WebSocketManager> logger)
    {
        _logger = logger;
    }

    public void AddConnection(WebSocket webSocket)
    {
        lock (_lock)
        {
            _connections.Add(webSocket);
            _logger.LogInformation("Nueva conexión WebSocket agregada. Total: {Count}", _connections.Count);
        }
    }

    public void RemoveConnection(WebSocket webSocket)
    {
        lock (_lock)
        {
            _connections.Remove(webSocket);
            _logger.LogInformation("Conexión WebSocket removida. Total: {Count}", _connections.Count);
        }
    }

    public async Task BroadcastMessageAsync(EventMessage message)
    {
        var messageJson = JsonConvert.SerializeObject(message);
        var messageBytes = Encoding.UTF8.GetBytes(messageJson);

        var tasks = new List<Task>();
        
        lock (_lock)
        {
            var connectionsToRemove = new List<WebSocket>();
            
            foreach (var connection in _connections.ToList())
            {
                if (connection.State == WebSocketState.Open)
                {
                    tasks.Add(SendMessageAsync(connection, messageBytes));
                }
                else
                {
                    connectionsToRemove.Add(connection);
                }
            }

            // Remover conexiones cerradas
            foreach (var connection in connectionsToRemove)
            {
                _connections.Remove(connection);
            }
        }

        await Task.WhenAll(tasks);
    }

    private async Task SendMessageAsync(WebSocket webSocket, byte[] messageBytes)
    {
        try
        {
            await webSocket.SendAsync(
                new ArraySegment<byte>(messageBytes),
                WebSocketMessageType.Text,
                true,
                CancellationToken.None);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error enviando mensaje por WebSocket");
        }
    }

    public int GetConnectionCount()
    {
        lock (_lock)
        {
            return _connections.Count;
        }
    }
}
