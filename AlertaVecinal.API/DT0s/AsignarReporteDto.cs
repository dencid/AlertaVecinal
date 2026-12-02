using System.ComponentModel.DataAnnotations;

namespace AlertaVecinal.API.DTOs
{
    public class AsignarReporteDto
    {
        [Required(ErrorMessage = "El responsable es obligatorio")]
        [Range(1, int.MaxValue)]
        public int ResponsableId { get; set; }

        [StringLength(500)]
        public string? Observacion { get; set; }
    }
}
