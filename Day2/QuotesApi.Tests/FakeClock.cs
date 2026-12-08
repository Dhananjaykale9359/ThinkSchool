using QuotesApi.Services;

namespace QuotesApi.Tests;

public sealed class FakeClock : IClock
{
    public DateTimeOffset UtcNow { get; }

    public FakeClock(DateTimeOffset utcNow)
    {
        UtcNow = utcNow;
    }
}