using System;
using System.Collections.Generic;

namespace AlertaVecinal.API.Models;

public partial class Estado
{
    public int Id { get; set; }

    public string Nombre { get; set; } = null!;

    public string? Descripcion { get; set; }

    public virtual ICollection<HistorialReporte> HistorialReporteEstadoAnteriors { get; set; } = new List<HistorialReporte>();

    public virtual ICollection<HistorialReporte> HistorialReporteEstadoNuevos { get; set; } = new List<HistorialReporte>();

    public virtual ICollection<Reporte> Reportes { get; set; } = new List<Reporte>();
}
