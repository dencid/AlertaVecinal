using System;
using System.Collections.Generic;

namespace AlertaVecinal.API.Models;

public partial class Voto
{
    public int Id { get; set; }

    public int ReporteId { get; set; }

    public int UsuarioId { get; set; }

    public DateTime FechaVoto { get; set; }

    public virtual Reporte Reporte { get; set; } = null!;

    public virtual Usuario Usuario { get; set; } = null!;
}
