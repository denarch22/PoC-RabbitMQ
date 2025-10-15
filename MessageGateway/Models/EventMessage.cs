using Newtonsoft.Json;

namespace MessageGateway.Models;

public class EventMessage
{
    [JsonProperty("id")]
    public string Id { get; set; } = string.Empty;

    [JsonProperty("timestamp")]
    public DateTime Timestamp { get; set; }

    [JsonProperty("eventType")]
    public string EventType { get; set; } = string.Empty;

    [JsonProperty("data")]
    public object Data { get; set; } = new();

    [JsonProperty("source")]
    public string Source { get; set; } = string.Empty;

    [JsonProperty("receivedAt")]
    public DateTime ReceivedAt { get; set; }

    [JsonProperty("latencyMs")]
    public long LatencyMs { get; set; }
}
