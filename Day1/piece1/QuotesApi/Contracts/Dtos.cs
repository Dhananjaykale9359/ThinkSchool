// using Microsoft.EntityFrameworkCore;
// using QuotesApi.Models;

// namespace QuotesApi.Data;

// public class QuoteDbContext(DbContextOptions<QuoteDbContext> options) : DbContext(options)
// {
//     public DbSet<Quote> Quotes => Set<Quote>();

//     protected override void OnModelCreating(ModelBuilder modelBuilder)
//     {
//         modelBuilder.Entity<Quote>(e =>
//         {
//             e.Property(q => q.Author).IsRequired().HasMaxLength(100);
//             e.Property(q => q.Text).IsRequired().HasMaxLength(1000);
//         });
//     }
// }


using QuotesApi.Models;

namespace QuotesApi.Contracts;

public record CreateQuoteRequest(string? Author, string? Text);

public record QuoteResponse(int Id, string Author, string Text, DateTime CreatedAtUtc)
{
    public static QuoteResponse From(Quote q) => new(q.Id, q.Author, q.Text, q.CreatedAtUtc);
}

public record PagedResponse<T>(IReadOnlyList<T> Items, int Page, int Size, int Total);