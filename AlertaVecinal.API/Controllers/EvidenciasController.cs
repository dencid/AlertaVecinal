using System.IdentityModel.Tokens.Jwt;
using AlertaVecinal.API.DTOs;
using AlertaVecinal.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AlertaVecinal.API.Data;

namespace AlertaVecinal.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class EvidenciasController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly IWebHostEnvironment _environment;

        public EvidenciasController(
            ApplicationDbContext context,
            IWebHostEnvironment environment)
        {
            _context = context;
            _environment = environment;
        }

        // GET: api/Evidencias/reporte/1
        [HttpGet("reporte/{reporteId:int}")]
        public async Task<IActionResult> ObtenerPorReporte(int reporteId)
        {
            var existeReporte = await _context.Reportes
                .AnyAsync(r => r.Id == reporteId);

            if (!existeReporte)
            {
                return NotFound(new
                {
                    mensaje = "El reporte no existe"
                });
            }

            var evidencias = await _context.Evidencias
                .AsNoTracking()
                .Where(e => e.ReporteId == reporteId)
                .OrderByDescending(e => e.FechaRegistro)
                .Select(e => new
                {
                    e.Id,
                    e.ReporteId,
                    e.UsuarioId,
                    e.RutaImagen,
                    e.TipoEvidencia,
                    e.Descripcion,
                    e.FechaRegistro
                })
                .ToListAsync();

            return Ok(evidencias);
        }

        [HttpPost("subir")]
        [Consumes("multipart/form-data")]
        [ProducesResponseType(StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> SubirEvidencia(
            [FromForm] SubirEvidenciaDto dto)
        {
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int usuarioId))
                return Unauthorized();

            var reporte = await _context.Reportes
                .FirstOrDefaultAsync(r => r.Id == dto.ReporteId);

            if (reporte == null)
                return NotFound(new { mensaje = "El reporte no existe" });

            var tipo = dto.TipoEvidencia?.Trim();

            if (tipo != "Antes" && tipo != "Despues")
                return BadRequest(new
                {
                    mensaje = "TipoEvidencia debe ser Antes o Despues"
                });

            // Verificar permisos según el tipo de evidencia
            if (tipo == "Antes")
            {
                var esPropietario = reporte.UsuarioId == usuarioId;
                var esVecino = User.IsInRole("Vecino");

                if (!esVecino || !esPropietario)
                    return Forbid();

                // Solo aceptar fotos iniciales mientras el reporte
                // todavía está recibido o en revisión
                var estado = await _context.Estados
                    .Where(e => e.Id == reporte.EstadoId)
                    .Select(e => e.Nombre)
                    .FirstOrDefaultAsync();

                if (estado != "Recibido" && estado != "En revisión")
                    return BadRequest(new
                    {
                        mensaje = "Ya no se pueden agregar evidencias iniciales"
                    });
            }
            else
            {
                if (!User.IsInRole("Responsable"))
                    return Forbid();

                var tieneAsignacion = await _context.Asignaciones
                    .AnyAsync(a => a.ReporteId == reporte.Id &&
                                   a.ResponsableId == usuarioId &&
                                   a.FechaFinalizacion == null);

                if (!tieneAsignacion)
                    return Forbid();

                var enProceso = await _context.Estados
                    .AnyAsync(e => e.Id == reporte.EstadoId &&
                                   e.Nombre == "En proceso");

                if (!enProceso)
                    return BadRequest(new
                    {
                        mensaje = "El reporte debe estar En proceso"
                    });
            }

            if (dto.Archivo == null || dto.Archivo.Length == 0)
                return BadRequest(new { mensaje = "Seleccionar una imagen" });

            const long maxBytes = 5 * 1024 * 1024;

            if (dto.Archivo.Length > maxBytes)
                return BadRequest(new
                {
                    mensaje = "La imagen no puede superar los 5 MB"
                });

            var extension = Path.GetExtension(
                dto.Archivo.FileName).ToLowerInvariant();

            if (extension != ".jpg" &&
                extension != ".jpeg" &&
                extension != ".png")
                return BadRequest(new
                {
                    mensaje = "Solo se permiten imágenes JPG o PNG"
                });

            // Comprobar la firma real del archivo
            byte[] cabecera = new byte[8];
            await using (var lectura = dto.Archivo.OpenReadStream())
            {
                var leidos = await lectura.ReadAsync(cabecera);
                if (leidos < 8)
                    return BadRequest(new
                    {
                        mensaje = "Archivo de imagen inválido"
                    });
            }

            bool esJpeg = cabecera[0] == 0xFF &&
                          cabecera[1] == 0xD8 &&
                          cabecera[2] == 0xFF;

            bool esPng = cabecera[0] == 0x89 &&
                         cabecera[1] == 0x50 &&
                         cabecera[2] == 0x4E &&
                         cabecera[3] == 0x47 &&
                         cabecera[4] == 0x0D &&
                         cabecera[5] == 0x0A &&
                         cabecera[6] == 0x1A &&
                         cabecera[7] == 0x0A;

            if ((extension == ".png" && !esPng) ||
                (extension != ".png" && !esJpeg))
                return BadRequest(new
                {
                    mensaje = "El contenido no corresponde a una imagen válida"
                });

            var carpeta = Path.Combine(
                _environment.ContentRootPath,
                "wwwroot", "evidencias");

            Directory.CreateDirectory(carpeta);

            var nombreArchivo = Guid.NewGuid().ToString("N") + extension;
            var rutaFisica = Path.Combine(carpeta, nombreArchivo);
            var rutaPublica = "/evidencias/" + nombreArchivo;

            try
            {
                await using (var stream = new FileStream(
                    rutaFisica, FileMode.CreateNew))
                {
                    await dto.Archivo.CopyToAsync(stream);
                }

                var evidencia = new Evidencia
                {
                    ReporteId = reporte.Id,
                    UsuarioId = usuarioId,
                    RutaImagen = rutaPublica,
                    TipoEvidencia = tipo,
                    Descripcion = dto.Descripcion,
                    FechaRegistro = DateTime.Now
                };

                _context.Evidencias.Add(evidencia);
                await _context.SaveChangesAsync();

                return StatusCode(201, new
                {
                    mensaje = "Evidencia subida correctamente",
                    evidenciaId = evidencia.Id,
                    reporteId = reporte.Id,
                    tipoEvidencia = tipo,
                    rutaImagen = rutaPublica
                });
            }
            catch
            {
                if (System.IO.File.Exists(rutaFisica))
                    System.IO.File.Delete(rutaFisica);

                throw;
            }
        }

    }
}
