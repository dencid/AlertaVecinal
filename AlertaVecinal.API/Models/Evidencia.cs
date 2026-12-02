using System;
using System.Collections.Generic;

namespace AlertaVecinal.API.Models;

public partial class Evidencia
{
    public int Id { get; set; }

    public int ReporteId { get; set; }

    public int UsuarioId { get; set; }

    public string RutaImagen { get; set; } = null!;

    public string TipoEvidencia { get; set; } = null!;

    public string? Descripcion { get; set; }

    public DateTime FechaRegistro { get; set; }

    public virtual Reporte Reporte { get; set; } = null!;

    public virtual Usuario Usuario { get; set; } = null!;
}
