using AlquilerVehiculos.Data;
using AlquilerVehiculos.Models;
using Microsoft.EntityFrameworkCore;

namespace AlquilerVehiculos.Services;

public static class DisponibilidadVehiculosService
{
    public static async Task<List<Vehiculo>> ObtenerDisponiblesAsync(
        AlquilerDbContext db,
        int idCategoria,
        DateTime? inicio,
        DateTime? fin,
        int idReservaExcluir = 0,
        int? idVehiculoPreferido = null)
    {
        if (idCategoria <= 0 || !inicio.HasValue || !fin.HasValue || fin.Value <= inicio.Value)
            return new List<Vehiculo>();

        var vehiculos = await db.Vehiculo
            .AsNoTracking()
            .Where(v => v.IdCategoria == idCategoria && v.Estado == "activo")
            .ToListAsync();

        var ids = vehiculos.Select(v => v.IdVehiculo).ToList();
        if (ids.Count == 0)
            return vehiculos;

        var reservas = await db.Reserva
            .AsNoTracking()
            .Where(r => r.IdCategoria == idCategoria
                     && r.Estado == "confirmada"
                     && r.IdReserva != idReservaExcluir
                     && r.FechaInicio < fin.Value
                     && r.FechaFin > inicio.Value
                     && r.Contrato == null)
            .Select(r => r.IdVehiculo)
            .ToListAsync();

        var contratos = await db.Contrato
            .AsNoTracking()
            .Where(c => c.Estado == "abierto"
                     && ids.Contains(c.IdVehiculo)
                     && c.FechaInicio < fin.Value
                     && c.FechaFinPactada > inicio.Value)
            .Select(c => c.IdVehiculo)
            .ToListAsync();

        var fechaInicio = DateOnly.FromDateTime(inicio.Value);
        var mantenimientos = await db.Mantenimiento
            .AsNoTracking()
            .Where(m => m.Estado == "en_curso" && ids.Contains(m.IdVehiculo))
            .Select(m => new { m.IdVehiculo, m.FechaInicio, m.FechaFin })
            .ToListAsync();

        var idsMantenimiento = mantenimientos
            .Where(m =>
                m.FechaInicio.ToDateTime(TimeOnly.MinValue) < fin.Value
                && (!m.FechaFin.HasValue || m.FechaFin.Value >= fechaInicio))
            .Select(m => m.IdVehiculo);

        var idsOcupados = reservas
            .Where(id => id.HasValue)
            .Select(id => id!.Value)
            .Concat(contratos)
            .Concat(idsMantenimiento)
            .ToHashSet();

        var libres = vehiculos
            .Where(v => !idsOcupados.Contains(v.IdVehiculo))
            .ToList();

        var reservasSinVehiculo = await db.Reserva
            .AsNoTracking()
            .CountAsync(r => r.IdCategoria == idCategoria
                          && r.Estado == "confirmada"
                          && r.IdVehiculo == null
                          && r.IdReserva != idReservaExcluir
                          && r.Contrato == null
                          && r.FechaInicio < fin.Value
                          && r.FechaFin > inicio.Value);

        var cantidadDisponible = Math.Max(0, libres.Count - reservasSinVehiculo);

        return libres
            .OrderBy(v => v.IdVehiculo == idVehiculoPreferido ? 0 : 1)
            .ThenBy(v => v.Marca)
            .ThenBy(v => v.Modelo)
            .Take(cantidadDisponible)
            .ToList();
    }
}
