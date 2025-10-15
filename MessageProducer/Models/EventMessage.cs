using System.Text.Json.Serialization;

namespace MessageProducer.Models;

public class EventMessage
{
    [JsonPropertyName("id")]
    public string Id { get; set; } = string.Empty;

    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; set; }

    [JsonPropertyName("eventType")]
    public string EventType { get; set; } = string.Empty;

    [JsonPropertyName("data")]
    public object Data { get; set; } = new();

    [JsonPropertyName("source")]
    public string Source { get; set; } = "MessageProducer";
}
