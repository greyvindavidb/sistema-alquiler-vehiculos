using System.Collections.Concurrent;
using System.Data;
using System.Data.Common;
using System.Security.Claims;
using AlquilerVehiculos.Data;
using Microsoft.AspNetCore.Components.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.EntityFrameworkCore.Storage;

namespace AlquilerVehiculos.Services;

public sealed class UsuarioSessionContextInterceptor : SaveChangesInterceptor
{
    private const string AuthenticationStateScopeError =
        "Do not call GetAuthenticationStateAsync outside of the DI scope for a Razor component.";

    private readonly AuthenticationStateProvider _authenticationStateProvider;
    private readonly IHttpContextAccessor _httpContextAccessor;
    private readonly ConcurrentDictionary<AlquilerDbContext, byte> _openedConnections = new();

    public UsuarioSessionContextInterceptor(
        AuthenticationStateProvider authenticationStateProvider,
        IHttpContextAccessor? httpContextAccessor = null)
    {
        _authenticationStateProvider = authenticationStateProvider;
        _httpContextAccessor = httpContextAccessor ?? new HttpContextAccessor();
    }

    public override InterceptionResult<int> SavingChanges(
        DbContextEventData eventData,
        InterceptionResult<int> result)
    {
        if (eventData.Context is AlquilerDbContext context)
        {
            var usuarioId = GetUsuarioIdAsync().GetAwaiter().GetResult();
            SetSessionContext(context, usuarioId);
        }

        return base.SavingChanges(eventData, result);
    }

    public override async ValueTask<InterceptionResult<int>> SavingChangesAsync(
        DbContextEventData eventData,
        InterceptionResult<int> result,
        CancellationToken cancellationToken = default)
    {
        if (eventData.Context is AlquilerDbContext context)
        {
            var usuarioId = await GetUsuarioIdAsync();
            await SetSessionContextAsync(context, usuarioId, cancellationToken);
        }

        return await base.SavingChangesAsync(eventData, result, cancellationToken);
    }

    public override int SavedChanges(SaveChangesCompletedEventData eventData, int result)
    {
        CloseConnectionIfOpened(eventData.Context);
        return base.SavedChanges(eventData, result);
    }

    public override ValueTask<int> SavedChangesAsync(
        SaveChangesCompletedEventData eventData,
        int result,
        CancellationToken cancellationToken = default)
    {
        CloseConnectionIfOpened(eventData.Context);
        return base.SavedChangesAsync(eventData, result, cancellationToken);
    }

    public override void SaveChangesFailed(DbContextErrorEventData eventData)
    {
        CloseConnectionIfOpened(eventData.Context);
        base.SaveChangesFailed(eventData);
    }

    public override Task SaveChangesFailedAsync(
        DbContextErrorEventData eventData,
        CancellationToken cancellationToken = default)
    {
        CloseConnectionIfOpened(eventData.Context);
        return base.SaveChangesFailedAsync(eventData, cancellationToken);
    }

    public override void SaveChangesCanceled(DbContextEventData eventData)
    {
        CloseConnectionIfOpened(eventData.Context);
        base.SaveChangesCanceled(eventData);
    }

    public override Task SaveChangesCanceledAsync(
        DbContextEventData eventData,
        CancellationToken cancellationToken = default)
    {
        CloseConnectionIfOpened(eventData.Context);
        return base.SaveChangesCanceledAsync(eventData, cancellationToken);
    }

    private async Task<int?> GetUsuarioIdAsync()
    {
        var httpUser = _httpContextAccessor.HttpContext?.User;
        if (httpUser is not null)
        {
            return GetUsuarioId(httpUser);
        }

        ClaimsPrincipal user;
        try
        {
            user = (await _authenticationStateProvider.GetAuthenticationStateAsync()).User;
        }
        catch (InvalidOperationException exception) when (
            exception.Message.StartsWith(AuthenticationStateScopeError, StringComparison.Ordinal))
        {
            return null;
        }

        return GetUsuarioId(user);
    }

    private static int? GetUsuarioId(ClaimsPrincipal user)
    {
        if (user.Identity?.IsAuthenticated != true)
        {
            return null;
        }

        var userIdText = user.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!int.TryParse(userIdText, out var userId) || userId <= 0)
        {
            throw new InvalidOperationException(
                "El usuario autenticado no tiene un identificador válido.");
        }

        return userId;
    }

    private void SetSessionContext(AlquilerDbContext context, int? usuarioId)
    {
        var openedHere = OpenConnectionIfNeeded(context);
        try
        {
            using var command = CreateSessionContextCommand(context, usuarioId);
            command.ExecuteNonQuery();
            TrackOpenedConnection(context, openedHere);
        }
        catch
        {
            CloseConnectionAfterFailure(context, openedHere);
            throw;
        }
    }

    private async Task SetSessionContextAsync(
        AlquilerDbContext context,
        int? usuarioId,
        CancellationToken cancellationToken)
    {
        var openedHere = await OpenConnectionIfNeededAsync(context, cancellationToken);
        try
        {
            await using var command = CreateSessionContextCommand(context, usuarioId);
            await command.ExecuteNonQueryAsync(cancellationToken);
            TrackOpenedConnection(context, openedHere);
        }
        catch
        {
            await CloseConnectionAfterFailureAsync(context, openedHere);
            throw;
        }
    }

    private static DbCommand CreateSessionContextCommand(AlquilerDbContext context, int? usuarioId)
    {
        var command = context.Database.GetDbConnection().CreateCommand();
        command.CommandText =
            "EXEC sys.sp_set_session_context @key = N'usuario', @value = @usuarioId;";
        command.Transaction = context.Database.CurrentTransaction?.GetDbTransaction();

        var parameter = command.CreateParameter();
        parameter.ParameterName = "@usuarioId";
        parameter.DbType = DbType.Int32;
        parameter.Value = usuarioId.HasValue ? usuarioId.Value : DBNull.Value;
        command.Parameters.Add(parameter);

        return command;
    }

    private static bool OpenConnectionIfNeeded(AlquilerDbContext context)
    {
        var connection = context.Database.GetDbConnection();
        if (connection.State == ConnectionState.Open)
        {
            return false;
        }

        if (connection.State != ConnectionState.Closed)
        {
            throw new InvalidOperationException(
                "No se puede establecer SESSION_CONTEXT mientras la conexión está ocupada.");
        }

        context.Database.OpenConnection();
        return true;
    }

    private static async Task<bool> OpenConnectionIfNeededAsync(
        AlquilerDbContext context,
        CancellationToken cancellationToken)
    {
        var connection = context.Database.GetDbConnection();
        if (connection.State == ConnectionState.Open)
        {
            return false;
        }

        if (connection.State != ConnectionState.Closed)
        {
            throw new InvalidOperationException(
                "No se puede establecer SESSION_CONTEXT mientras la conexión está ocupada.");
        }

        await context.Database.OpenConnectionAsync(cancellationToken);
        return true;
    }

    private void TrackOpenedConnection(AlquilerDbContext context, bool openedHere)
    {
        if (openedHere && !_openedConnections.TryAdd(context, 0))
        {
            throw new InvalidOperationException(
                "La conexión de AlquilerDbContext ya estaba siendo preparada para guardar.");
        }
    }

    private void CloseConnectionAfterFailure(AlquilerDbContext context, bool openedHere)
    {
        if (openedHere)
        {
            context.Database.CloseConnection();
        }
    }

    private async Task CloseConnectionAfterFailureAsync(
        AlquilerDbContext context,
        bool openedHere)
    {
        if (openedHere)
        {
            await context.Database.CloseConnectionAsync();
        }
    }

    private void CloseConnectionIfOpened(DbContext? context)
    {
        if (context is AlquilerDbContext dbContext &&
            _openedConnections.TryRemove(dbContext, out _))
        {
            dbContext.Database.CloseConnection();
        }
    }
}
