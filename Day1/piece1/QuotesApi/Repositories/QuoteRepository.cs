using Microsoft.EntityFrameworkCore;
using QuotesApi.Data;
using QuotesApi.Models;

namespace QuotesApi.Repositories;

public class QuoteRepository(QuoteDbContext db, ILogger<QuoteRepository> logger) : IQuoteRepository
{
    public async Task<(IReadOnlyList<Quote>, int)> GetPageAsync(int page, int size, CancellationToken ct)
    {
        var total = await db.Quotes.CountAsync(ct);
        var items = await db.Quotes.AsNoTracking()
            .OrderBy(q => q.Id)
            .Skip((page - 1) * size).Take(size)
            .ToListAsync(ct);
        logger.LogInformation("Fetched {Count} quotes (page {Page}, size {Size})", items.Count, page, size);
        return (items, total);
    }

    public Task<Quote?> GetByIdAsync(int id, CancellationToken ct) =>
        db.Quotes.AsNoTracking().FirstOrDefaultAsync(q => q.Id == id, ct);

    public async Task<Quote> AddAsync(Quote quote, CancellationToken ct)
    {
        db.Quotes.Add(quote);
        await db.SaveChangesAsync(ct);
        logger.LogInformation("Created quote {QuoteId} by {Author}", quote.Id, quote.Author);
        return quote;
    }

    public async Task<bool> DeleteAsync(int id, CancellationToken ct)
    {
        var rows = await db.Quotes.Where(q => q.Id == id).ExecuteDeleteAsync(ct);
        logger.LogInformation("Delete quote {QuoteId}: {Deleted}", id, rows > 0);
        return rows > 0;
    }
}