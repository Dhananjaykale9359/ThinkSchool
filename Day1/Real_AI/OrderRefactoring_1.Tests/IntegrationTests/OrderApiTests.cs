
using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using OrderRefactoring_1.DTOs;

namespace OrderRefactoring_1.Tests.IntegrationTests;

public class OrderApiTests : IClassFixture<OrderApiFactory>
{
    private readonly HttpClient _client;

    public OrderApiTests(OrderApiFactory factory)
    {
        _client = factory.CreateClient();
    }

    [Fact]
    public async Task PostOrder_ValidRequest_ReturnsSuccess()
    {
        var request = new CreateOrderRequest
        {
            CustomerId = 1,
            ShippingAddress = "Pune, Maharashtra",
            Items = new List<CreateOrderLine>
            {
                new() { ProductId = 1, Quantity = 2 }
            }
        };

        var response = await _client.PostAsJsonAsync(
            "/api/orders", request);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);

        var result = await response.Content
            .ReadFromJsonAsync<CreateOrderResponse>();

        Assert.NotNull(result);
        Assert.True(result.Success);
        Assert.Equal(1, result.CustomerId);
        Assert.Equal(2, result.ItemCount);
    }
}

public class OrderApiFactory : WebApplicationFactory<Program>
{
    private readonly string _databasePath = Path.Combine(
        Path.GetTempPath(),
        $"OrderTests_{Guid.NewGuid():N}.db");

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Development");

        builder.ConfigureAppConfiguration((context, configuration) =>
        {
            configuration.AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["ConnectionStrings:DefaultConnection"] =
                        $"Data Source={_databasePath}"
                });
        });
    }
}
