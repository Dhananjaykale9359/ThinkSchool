
// using Microsoft.AspNetCore.Hosting;
// using Microsoft.AspNetCore.Mvc.Testing;
// using Microsoft.Data.Sqlite;
// using Microsoft.Extensions.Configuration;

// namespace QuotesApi.Tests;

// public sealed class CustomWebApplicationFactory
//     : WebApplicationFactory<global::Program>
// {
//     private readonly string _connectionString =
//         $"Data Source=QuotesTest-{Guid.NewGuid()};Mode=Memory;Cache=Shared";

//     private readonly SqliteConnection _keepAliveConnection;

//     public CustomWebApplicationFactory()
//     {
//         _keepAliveConnection = new SqliteConnection(_connectionString);
//         _keepAliveConnection.Open();
//     }

//     protected override void ConfigureWebHost(IWebHostBuilder builder)
//     {
//         builder.ConfigureAppConfiguration((context, configuration) =>
//         {
//             configuration.AddInMemoryCollection(
//                 new Dictionary<string, string?>
//                 {
//                     ["ConnectionStrings:Quotes"] = _connectionString
//                 });
//         });
//     }

//     protected override void Dispose(bool disposing)
//     {
//         base.Dispose(disposing);

//         if (disposing)
//         {
//             _keepAliveConnection.Dispose();
//         }
//     }
// }




using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using QuotesApi.Services;

namespace QuotesApi.Tests;

public sealed class CustomWebApplicationFactory
    : WebApplicationFactory<global::Program>
{
    private readonly string _connectionString =
        $"Data Source=QuotesTest-{Guid.NewGuid()};Mode=Memory;Cache=Shared";

    private readonly SqliteConnection _keepAliveConnection;

    public CustomWebApplicationFactory()
    {
        _keepAliveConnection = new SqliteConnection(_connectionString);
        _keepAliveConnection.Open();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureAppConfiguration((context, configuration) =>
        {
            configuration.AddInMemoryCollection(
                new Dictionary<string, string?>
                {
                    ["ConnectionStrings:Quotes"] = _connectionString
                });
        });

        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<IClock>();

            services.AddSingleton<IClock>(
                new FakeClock(
                    new DateTimeOffset(2026, 12, 8, 10, 30, 0, TimeSpan.Zero)));
        });
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);

        if (disposing)
        {
            _keepAliveConnection.Dispose();
        }
    }
}