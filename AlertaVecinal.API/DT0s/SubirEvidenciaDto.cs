using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Http;

namespace AlertaVecinal.API.DTOs
{
    public class SubirEvidenciaDto
    {
        [Required]
        [Range(1, int.MaxValue)]
        public int ReporteId { get; set; }

        [Required]
        public IFormFile Archivo { get; set; } = null!;

        [Required]
        public string TipoEvidencia { get; set; } = string.Empty;

        public string? Descripcion { get; set; }
    }
}
