using System.Data;
using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using WangJengCarcare.Infrastructure.Models;

namespace WangJengCarcare.Infrastructure.Services;

public interface IDocumentNumberGenerator
{
    string Next(string sequenceName);
}

internal sealed class DocumentNumberGenerator : IDocumentNumberGenerator
{
    private readonly WangJengCarcareDBContext _context;

    public DocumentNumberGenerator(WangJengCarcareDBContext context)
    {
        _context = context;
    }

    public string Next(string sequenceName)
    {
        var connection = _context.Database.GetDbConnection();
        var closeConnection = connection.State != ConnectionState.Open;
        if (closeConnection)
        {
            _context.Database.OpenConnection();
        }

        try
        {
            using var command = connection.CreateCommand();
            command.CommandText = """
                UPDATE dbo.DocumentSequences WITH (UPDLOCK, ROWLOCK)
                SET NextNumber = NextNumber + 1,
                    UpdatedAt = SYSUTCDATETIME()
                OUTPUT inserted.Prefix, deleted.NextNumber, inserted.PaddingLength
                WHERE DocumentType = @DocumentType;
                """;
            command.Transaction = _context.Database.CurrentTransaction?.GetDbTransaction();
            var parameter = command.CreateParameter();
            parameter.ParameterName = "@DocumentType";
            parameter.DbType = DbType.String;
            parameter.Size = 50;
            parameter.Value = sequenceName;
            command.Parameters.Add(parameter);

            using var reader = command.ExecuteReader();
            if (!reader.Read())
            {
                throw new InvalidOperationException(
                    $"Document sequence '{sequenceName}' was not found. Run 03_MigrateDocumentSequences.sql.");
            }

            var prefix = reader.GetString(0);
            var number = reader.GetInt64(1);
            var paddingLength = reader.GetInt32(2);
            return prefix + number.ToString($"D{paddingLength}", CultureInfo.InvariantCulture);
        }
        finally
        {
            if (closeConnection)
            {
                _context.Database.CloseConnection();
            }
        }
    }
}
