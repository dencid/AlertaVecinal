using System;
using System.Collections.Generic;

namespace AlertaVecinal.API.Models;

public partial class Asignacione
{
    public int Id { get; set; }

    public int ReporteId { get; set; }

    public int ResponsableId { get; set; }

    public int AdministradorId { get; set; }

    public DateTime FechaAsignacion { get; set; }

    public DateTime? FechaFinalizacion { get; set; }

    public string? Observacion { get; set; }

    public virtual Usuario Administrador { get; set; } = null!;

    public virtual Reporte Reporte { get; set; } = null!;

    public virtual Usuario Responsable { get; set; } = null!;
}
