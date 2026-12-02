using System.ComponentModel.DataAnnotations;

namespace AlertaVecinal.API.DTOs
{
    public class CrearReporteDto
    {
        [Required(ErrorMessage = "La categoría es obligatoria")]
        [Range(1, int.MaxValue)]
        public int CategoriaId { get; set; }

        [Required(ErrorMessage = "El título es obligatorio")]
        [StringLength(150)]
        public string Titulo { get; set; } = string.Empty;

        [Required(ErrorMessage = "La descripción es obligatoria")]
        [StringLength(2000)]
        public string Descripcion { get; set; } = string.Empty;

        [Required(ErrorMessage = "La dirección es obligatoria")]
        [StringLength(250)]
        public string Direccion { get; set; } = string.Empty;

        [Range(-90, 90, ErrorMessage = "Latitud inválida")]
        public decimal? Latitud { get; set; }

        [Range(-180, 180, ErrorMessage = "Longitud inválida")]
        public decimal? Longitud { get; set; }
    }
}
