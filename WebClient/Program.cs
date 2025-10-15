var builder = WebApplication.CreateBuilder(args);

// Configurar puerto 5001
builder.WebHost.UseUrls("http://localhost:5001");

var app = builder.Build();

// Servir archivos estáticos
app.UseDefaultFiles();
app.UseStaticFiles();

app.Run();
