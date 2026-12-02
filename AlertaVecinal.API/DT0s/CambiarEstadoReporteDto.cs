using System.ComponentModel.DataAnnotations;

namespace AlertaVecinal.API.DTOs
{
    public class CambiarEstadoReporteDto
    {
        [Required(ErrorMessage = "El estado es obligatorio")]
        [Range(1, int.MaxValue)]
        public int EstadoId { get; set; }

        [StringLength(500)]
        public string? Observacion { get; set; }
    }
}
