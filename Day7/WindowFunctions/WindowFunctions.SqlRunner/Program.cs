
using Microsoft.Data.Sqlite;

var baseDirectory = FindExerciseDirectory();

var schemaPath = Path.Combine(baseDirectory, "Schema.sql");
var queriesPath = Path.Combine(baseDirectory, "Queries.sql");
var databasePath = Path.Combine(baseDirectory, "window-functions.db");

if (!File.Exists(schemaPath) || !File.Exists(queriesPath))
{
    Console.WriteLine("Required SQL files were not found.");
    return;
}

try
{
    using var connection = new SqliteConnection(
        $"Data Source={databasePath}");

    connection.Open();

    var schema = await File.ReadAllTextAsync(schemaPath);

    using (var schemaCommand = connection.CreateCommand())
    {
        schemaCommand.CommandText = schema;
        await schemaCommand.ExecuteNonQueryAsync();
    }

    Console.WriteLine();
    Console.WriteLine("==============================================================");
    Console.WriteLine("             DAY 7 - SQL WINDOW FUNCTIONS");
    Console.WriteLine("==============================================================");

    var queries = await File.ReadAllTextAsync(queriesPath);

    var exercises = queries.Split(
        "-- Exercise ",
        StringSplitOptions.RemoveEmptyEntries);

    var exerciseNumber = 0;

    foreach (var exercise in exercises)
    {
        var lines = exercise.Split(
            Environment.NewLine,
            StringSplitOptions.None);

        var title = lines[0].Trim().TrimStart(':').Trim();

        var sql = string.Join(
            Environment.NewLine,
            lines.Skip(1)).Trim();

        if (string.IsNullOrWhiteSpace(sql))
            continue;

        exerciseNumber++;

        Console.WriteLine();

        Console.WriteLine($"EXERCISE {exerciseNumber}: {title}");
        Console.WriteLine(new string('=', 100));

        using var command = connection.CreateCommand();
        command.CommandText = sql;

        using var reader = await command.ExecuteReaderAsync();

        var headers = Enumerable.Range(0, reader.FieldCount)
            .Select(reader.GetName)
            .ToArray();

        var rows = new List<string[]>();

        while (await reader.ReadAsync())
        {
            var values = Enumerable.Range(0, reader.FieldCount)
                .Select(i => reader.IsDBNull(i)
                    ? "NULL"
                    : reader.GetValue(i).ToString() ?? "")
                .ToArray();

            rows.Add(values);
        }

        var widths = Enumerable.Range(0, headers.Length)
            .Select(i => Math.Min(
                35,
                Math.Max(
                    headers[i].Length,
                    rows.Count == 0
                        ? 0
                        : rows.Max(row => Math.Min(row[i].Length, 35)))))
            .ToArray();

        PrintBorder(widths);
        PrintRow(headers, widths);
        PrintBorder(widths);

        foreach (var row in rows)
        {
            var displayValues = row
                .Select(value => value.Length > 35
                    ? value[..32] + "..."
                    : value)
                .ToArray();

            PrintRow(displayValues, widths);
        }

        PrintBorder(widths);

        Console.WriteLine($"  Rows returned : {rows.Count}");
        Console.WriteLine("  Status        : SUCCESS");
    }

    Console.WriteLine();
    Console.WriteLine("==============================================================");
    Console.WriteLine($"  COMPLETED: {exerciseNumber} EXERCISES");
    Console.WriteLine("  STATUS   : ALL QUERIES EXECUTED SUCCESSFULLY");
    Console.WriteLine("==============================================================");
}
catch (Exception ex)
{
    Console.WriteLine();
    Console.WriteLine($"ERROR: {ex.Message}");
    Environment.ExitCode = 1;
}

static string FindExerciseDirectory()
{
    var directory = new DirectoryInfo(AppContext.BaseDirectory);

    while (directory != null)
    {
        if (File.Exists(Path.Combine(directory.FullName, "Schema.sql")) &&
            File.Exists(Path.Combine(directory.FullName, "Queries.sql")))
        {
            return directory.FullName;
        }

        directory = directory.Parent;
    }

    throw new DirectoryNotFoundException(
        "Could not locate Schema.sql and Queries.sql.");
}

static void PrintBorder(int[] widths)
{
    Console.Write("+");

    foreach (var width in widths)
    {
        Console.Write(new string('-', width + 2));
        Console.Write("+");
    }

    Console.WriteLine();
}

static void PrintRow(string[] values, int[] widths)
{
    Console.Write("|");

    for (var i = 0; i < values.Length; i++)
    {
        var value = values[i].Length > widths[i]
            ? values[i][..widths[i]]
            : values[i];

        Console.Write($" {value.PadRight(widths[i])} |");
    }

    Console.WriteLine();
}
