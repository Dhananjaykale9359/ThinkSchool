using Microsoft.Data.Sqlite;
using System.Text;

var projectDirectory = FindProjectDirectory();
var databasePath = Path.Combine(projectDirectory, "day7.db");
var schemaPath = Path.Combine(projectDirectory, "Schema.sql");
var queriesPath = Path.Combine(projectDirectory, "Queries.sql");
var resultsPath = Path.Combine(projectDirectory, "Results.txt");

var initializeDatabase = args.Contains("--init", StringComparer.OrdinalIgnoreCase);

var connectionString = new SqliteConnectionStringBuilder
{
    DataSource = databasePath
}.ToString();

using var connection = new SqliteConnection(connectionString);
connection.Open();

if (initializeDatabase)
{
    var schema = File.ReadAllText(schemaPath);

    using var schemaCommand = connection.CreateCommand();
    schemaCommand.CommandText = schema;
    schemaCommand.ExecuteNonQuery();

    Console.WriteLine("Database initialized successfully.");
    Console.WriteLine($"Database: {databasePath}");
    return;
}

if (!File.Exists(databasePath))
{
    throw new FileNotFoundException(
        "Database not found. Run the application with --init first.",
        databasePath);
}

var sqlScript = File.ReadAllText(queriesPath);
var statements = SplitSqlStatements(sqlScript);
var exerciseTitles = sqlScript
    .Split(new[] { "\r\n", "\n" }, StringSplitOptions.None)
    .Where(line => line.TrimStart().StartsWith(
        "-- Exercise ",
        StringComparison.OrdinalIgnoreCase))
    .Select(line => line.Trim().Substring(2).Trim())
    .ToList();

if (exerciseTitles.Count != statements.Count)
{
    throw new InvalidOperationException(
        "The number of exercise headings does not match the SQL statements.");
}

var output = new StringBuilder();

for (var i = 0; i < statements.Count; i++)
{
    var statement = statements[i];

    output.AppendLine(exerciseTitles[i]);
    output.AppendLine(new string('-', 60));

    using var command = connection.CreateCommand();
    command.CommandText = statement;

    using var reader = command.ExecuteReader();

    var columnCount = reader.FieldCount;
    var columnNames = Enumerable.Range(0, columnCount)
        .Select(reader.GetName)
        .ToArray();

    output.AppendLine(string.Join(" | ", columnNames));
    output.AppendLine(new string('-', 60));

    var rowCount = 0;

    while (reader.Read())
    {
        var values = Enumerable.Range(0, columnCount)
            .Select(index =>
                reader.IsDBNull(index)
                    ? "NULL"
                    : reader.GetValue(index).ToString() ?? "")
            .ToArray();

        output.AppendLine(string.Join(" | ", values));
        rowCount++;
    }

    output.AppendLine($"Rows returned: {rowCount}");
    output.AppendLine();
}

File.WriteAllText(resultsPath, output.ToString());

Console.WriteLine(output);
Console.WriteLine($"Results saved to: {resultsPath}");

static string FindProjectDirectory()
{
    var directory = new DirectoryInfo(AppContext.BaseDirectory);

    while (directory is not null)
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

static List<string> SplitSqlStatements(string script)
{
    var statements = new List<string>();
    var current = new StringBuilder();

    var inSingleQuote = false;
    var inDoubleQuote = false;
    var inLineComment = false;

    for (var i = 0; i < script.Length; i++)
    {
        var character = script[i];
        var next = i + 1 < script.Length ? script[i + 1] : '\0';

        if (inLineComment)
        {
            if (character == '\n')
            {
                inLineComment = false;
                current.Append(character);
            }

            continue;
        }

        if (!inSingleQuote && !inDoubleQuote &&
            character == '-' && next == '-')
        {
            inLineComment = true;
            i++;
            continue;
        }

        if (!inDoubleQuote && character == '\'')
        {
            current.Append(character);

            if (inSingleQuote && next == '\'')
            {
                current.Append(next);
                i++;
                continue;
            }

            inSingleQuote = !inSingleQuote;
            continue;
        }

        if (!inSingleQuote && character == '"')
        {
            inDoubleQuote = !inDoubleQuote;
        }

        if (character == ';' && !inSingleQuote && !inDoubleQuote)
        {
            var statement = current.ToString().Trim();

            if (!string.IsNullOrWhiteSpace(statement))
            {
                statements.Add(statement);
            }

            current.Clear();
            continue;
        }

        current.Append(character);
    }

    var finalStatement = current.ToString().Trim();

    if (!string.IsNullOrWhiteSpace(finalStatement))
    {
        statements.Add(finalStatement);
    }

    return statements;
}
