using System;
using System.Collections.Generic;

namespace AlertaVecinal.API.Models;

public partial class HistorialReporte
{
    public int Id { get; set; }

    public int ReporteId { get; set; }

    public int UsuarioId { get; set; }

    public int? EstadoAnteriorId { get; set; }

    public int EstadoNuevoId { get; set; }

    public string? Observacion { get; set; }

    public DateTime FechaCambio { get; set; }

    public virtual Estado? EstadoAnterior { get; set; }

    public virtual Estado EstadoNuevo { get; set; } = null!;

    public virtual Reporte Reporte { get; set; } = null!;

    public virtual Usuario Usuario { get; set; } = null!;
}
