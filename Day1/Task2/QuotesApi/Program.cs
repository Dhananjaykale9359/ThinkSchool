using QuotesApi.Endpoints;
using QuotesApi.Extensions;

var builder = WebApplication.CreateBuilder(args);
builder.Services.AddInfrastructure(builder.Configuration);

var app = builder.Build();
app.UseExceptionHandler();
await app.ApplyMigrationsAsync();
app.MapQuoteEndpoints();
app.MapGet("/boom", IResult () => throw new Exception("test"));
app.Run();