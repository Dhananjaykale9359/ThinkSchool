// using Microsoft.EntityFrameworkCore;
// using QuotesApi.Models;

// // namespace QuotesApi.Data;
// namespace QuotesApi.Contracts;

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



using Microsoft.EntityFrameworkCore;
using QuotesApi.Models;

namespace QuotesApi.Data;

public class QuoteDbContext(DbContextOptions<QuoteDbContext> options) : DbContext(options)
{
    public DbSet<Quote> Quotes => Set<Quote>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Quote>(e =>
        {
            e.Property(q => q.Author).IsRequired().HasMaxLength(100);
            e.Property(q => q.Text).IsRequired().HasMaxLength(1000);
        });
    }
}