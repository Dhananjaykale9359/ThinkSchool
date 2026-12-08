using QuotesApi.Contracts;
using QuotesApi.Models;
using QuotesApi.Repositories;

namespace QuotesApi.Endpoints;

public static class QuoteEndpoints
{
    public static IEndpointRouteBuilder MapQuoteEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/quotes");

        group.MapGet("/", async (IQuoteRepository repo, CancellationToken ct, int page = 1, int size = 10) =>
        {
            var errors = new Dictionary<string, string[]>();
            if (page < 1) errors["page"] = ["page must be >= 1"];
            if (size is < 1 or > 100) errors["size"] = ["size must be between 1 and 100"];
            if (errors.Count > 0) return Results.ValidationProblem(errors);

            var (items, total) = await repo.GetPageAsync(page, size, ct);
            return Results.Ok(new PagedResponse<QuoteResponse>(
                items.Select(QuoteResponse.From).ToList(), page, size, total));
        });

        group.MapPost("/", async (CreateQuoteRequest req, IQuoteRepository repo, CancellationToken ct) =>
        {
            var errors = new Dictionary<string, string[]>();
            if (string.IsNullOrWhiteSpace(req.Author)) errors["author"] = ["author is required"];
            else if (req.Author.Length > 100) errors["author"] = ["author max length is 100"];
            if (string.IsNullOrWhiteSpace(req.Text)) errors["text"] = ["text is required"];
            else if (req.Text.Length > 1000) errors["text"] = ["text max length is 1000"];
            if (errors.Count > 0) return Results.ValidationProblem(errors);

            var created = await repo.AddAsync(
                new Quote { Author = req.Author!.Trim(), Text = req.Text!.Trim() }, ct);
            return Results.Created($"/api/quotes/{created.Id}", QuoteResponse.From(created));
        });

        group.MapGet("/{id:int}", async (int id, IQuoteRepository repo, CancellationToken ct) =>
            await repo.GetByIdAsync(id, ct) is { } q
                ? Results.Ok(QuoteResponse.From(q))
                : Results.Problem(statusCode: 404, title: "Quote not found", detail: $"No quote with id {id}."));

        group.MapDelete("/{id:int}", async (int id, IQuoteRepository repo, CancellationToken ct) =>
            await repo.DeleteAsync(id, ct)
                ? Results.NoContent()
                : Results.Problem(statusCode: 404, title: "Quote not found", detail: $"No quote with id {id}."));

        return app;
    }
}