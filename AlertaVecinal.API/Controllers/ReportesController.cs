using System.IdentityModel.Tokens.Jwt;
using AlertaVecinal.API.DTOs;
using AlertaVecinal.API.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AlertaVecinal.API.Data;
using System.Security.Claims;

namespace AlertaVecinal.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class ReportesController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public ReportesController(ApplicationDbContext context)
        {
            _context = context;
        }


        // GET: api/Reportes/estadisticas
        [HttpGet("estadisticas")]
        [Authorize(Roles = "Administrador")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        public async Task<IActionResult> ObtenerEstadisticas()
        {
            // Total de reportes registrados
            var totalReportes = await _context.Reportes
                .AsNoTracking()
                .CountAsync();

            // Cantidad de reportes agrupados por estado
            var reportesPorEstado = await _context.Reportes
                .AsNoTracking()
                .GroupBy(r => r.Estado.Nombre)
                .Select(g => new
                {
                    Estado = g.Key,
                    Cantidad = g.Count()
                })
                .OrderBy(x => x.Estado)
                .ToListAsync();

            // Cantidad de reportes agrupados por categoría
            var reportesPorCategoria = await _context.Reportes
                .AsNoTracking()
                .GroupBy(r => r.Categoria.Nombre)
                .Select(g => new
                {
                    Categoria = g.Key,
                    Cantidad = g.Count()
                })
                .OrderByDescending(x => x.Cantidad)
                .ToListAsync();

            // Total de reportes resueltos
            var totalResueltos = await _context.Reportes
                .AsNoTracking()
                .CountAsync(r => r.Estado.Nombre == "Resuelto");

            // Total de reportes en proceso
            var totalEnProceso = await _context.Reportes
                .AsNoTracking()
                .CountAsync(r => r.Estado.Nombre == "En proceso");

            // Pendientes: todos los que aún no están resueltos
            // ni rechazados
            var totalPendientes = await _context.Reportes
                .AsNoTracking()
                .CountAsync(r =>
                    r.Estado.Nombre != "Resuelto" &&
                    r.Estado.Nombre != "Rechazado");

            return Ok(new
            {
                TotalReportes = totalReportes,
                TotalResueltos = totalResueltos,
                TotalEnProceso = totalEnProceso,
                TotalPendientes = totalPendientes,
                ReportesPorEstado = reportesPorEstado,
                ReportesPorCategoria = reportesPorCategoria
            });
        }


        // GET: api/Reportes
        [HttpGet]
        public async Task<IActionResult> ObtenerReportes()
        {
            var reportes = await _context.Reportes
                .AsNoTracking()
                .OrderByDescending(r => r.FechaCreacion)
                .Select(r => new
                {
                    r.Id,
                    r.Titulo,
                    r.Descripcion,
                    r.Direccion,
                    r.Latitud,
                    r.Longitud,
                    r.FechaCreacion,
                    Categoria = r.Categoria.Nombre,
                    Estado = r.Estado.Nombre
                })
                .ToListAsync();

            return Ok(reportes);
        }

        // POST: api/Reportes

        [HttpPost]
        [Authorize(Roles = "Vecino")]
        [ProducesResponseType(StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        public async Task<IActionResult> CrearReporte(
            [FromBody] CrearReporteDto dto)
        {
            // Obtener el ID del vecino desde el JWT
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int usuarioId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al usuario"
                });
            }

            // Verificar que la categoría exista y esté activa
            var categoria = await _context.Categorias
                .FirstOrDefaultAsync(c =>
                    c.Id == dto.CategoriaId && c.Activo);

            if (categoria == null)
            {
                return BadRequest(new
                {
                    mensaje = "La categoría seleccionada no es válida"
                });
            }

            // Obtener el estado inicial: Recibido
            var estado = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "Recibido");

            if (estado == null)
            {
                return StatusCode(500, new
                {
                    mensaje = "No se encontró el estado inicial"
                });
            }

            // Crear el reporte
            var reporte = new Reporte
            {
                UsuarioId = usuarioId,
                CategoriaId = categoria.Id,
                EstadoId = estado.Id,
                Titulo = dto.Titulo.Trim(),
                Descripcion = dto.Descripcion.Trim(),
                Direccion = dto.Direccion.Trim(),
                Latitud = dto.Latitud,
                Longitud = dto.Longitud,
                FechaCreacion = DateTime.Now
            };

            _context.Reportes.Add(reporte);
            await _context.SaveChangesAsync();

            return StatusCode(201, new
            {
                mensaje = "Reporte registrado correctamente",
                id = reporte.Id,
                titulo = reporte.Titulo,
                categoria = categoria.Nombre,
                estado = estado.Nombre,
                usuarioId = reporte.UsuarioId
            });
        }
        // GET: api/Reportes/1
        [HttpGet("{id:int}")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ObtenerReportePorId(int id)
        {
            var reporte = await _context.Reportes
                .AsNoTracking()
                .Where(r => r.Id == id)
                .Select(r => new
                {
                    r.Id,
                    r.Titulo,
                    r.Descripcion,
                    r.Direccion,
                    r.Latitud,
                    r.Longitud,
                    r.FechaCreacion,
                    Categoria = r.Categoria.Nombre,
                    Estado = r.Estado.Nombre,
                    Vecino = r.Usuario.Nombre
                })
                .FirstOrDefaultAsync();

            if (reporte == null)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            return Ok(reporte);
        }


        // PUT: api/Reportes/1/estado
        [HttpPut("{id:int}/estado")]
        [Authorize(Roles = "Administrador")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> CambiarEstado(
            int id,
            [FromBody] CambiarEstadoReporteDto dto)
        {
            // Identificar al administrador mediante su token JWT
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int administradorId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al usuario"
                });
            }

            // Buscar el reporte
            var reporte = await _context.Reportes
                .FirstOrDefaultAsync(r => r.Id == id);

            if (reporte == null)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            // Validar el nuevo estado
            var nuevoEstado = await _context.Estados
                .FirstOrDefaultAsync(e => e.Id == dto.EstadoId);

            if (nuevoEstado == null)
            {
                return BadRequest(new
                {
                    mensaje = "El estado seleccionado no existe"
                });
            }

            if (reporte.EstadoId == nuevoEstado.Id)
            {
                return BadRequest(new
                {
                    mensaje = "El reporte ya tiene ese estado"
                });
            }

            // Conservar el estado anterior para el historial
            int estadoAnteriorId = reporte.EstadoId;

            // Actualizar el reporte
            reporte.EstadoId = nuevoEstado.Id;
            reporte.FechaActualizacion = DateTime.Now;

            // Registrar el movimiento en el historial
            var historial = new HistorialReporte
            {
                ReporteId = reporte.Id,
                UsuarioId = administradorId,
                EstadoAnteriorId = estadoAnteriorId,
                EstadoNuevoId = nuevoEstado.Id,
                Observacion = dto.Observacion?.Trim(),
                FechaCambio = DateTime.Now
            };

            _context.HistorialReportes.Add(historial);

            // Guardar ambos cambios en SQL Server
            await _context.SaveChangesAsync();

            return Ok(new
            {
                mensaje = "Estado actualizado correctamente",
                reporteId = reporte.Id,
                estadoAnteriorId,
                estadoNuevo = nuevoEstado.Nombre,
                observacion = historial.Observacion
            });
        }


        // GET: api/Reportes/1/historial
        [HttpGet("{id:int}/historial")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ObtenerHistorial(int id)
        {
            // Verificar que el reporte exista
            var existeReporte = await _context.Reportes
                .AnyAsync(r => r.Id == id);

            if (!existeReporte)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            // Consultar el historial de cambios
            var historial = await _context.HistorialReportes
                .AsNoTracking()
                .Where(h => h.ReporteId == id)
                .OrderByDescending(h => h.FechaCambio)
                .Select(h => new
                {
                    h.Id,
                    h.ReporteId,
                    EstadoAnterior = h.EstadoAnterior != null
                        ? h.EstadoAnterior.Nombre
                        : null,
                    EstadoNuevo = h.EstadoNuevo.Nombre,
                    UsuarioResponsable = h.Usuario.Nombre,
                    h.Observacion,
                    h.FechaCambio
                })
                .ToListAsync();

            return Ok(historial);
        }

        // POST: api/Reportes/1/asignar
        [HttpPost("{id:int}/asignar")]
        [Authorize(Roles = "Administrador")]
        [ProducesResponseType(StatusCodes.Status201Created)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> AsignarReporte(
            int id,
            [FromBody] AsignarReporteDto dto)
        {
            // Obtener el administrador autenticado
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int administradorId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al administrador"
                });
            }

            // Buscar el reporte
            var reporte = await _context.Reportes
                .FirstOrDefaultAsync(r => r.Id == id);

            if (reporte == null)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            // Verificar que el usuario sea un responsable activo
            var responsable = await _context.Usuarios
                .Include(u => u.Rol)
                .FirstOrDefaultAsync(u =>
                    u.Id == dto.ResponsableId &&
                    u.Activo &&
                    u.Rol.Nombre == "Responsable");

            if (responsable == null)
            {
                return BadRequest(new
                {
                    mensaje = "El responsable no existe o no está activo"
                });
            }

            // Evitar asignaciones duplicadas que sigan abiertas
            var asignacionExistente = await _context.Asignaciones
                .AnyAsync(a =>
                    a.ReporteId == id &&
                    a.FechaFinalizacion == null);

            if (asignacionExistente)
            {
                return Conflict(new
                {
                    mensaje = "El reporte ya tiene una asignación activa"
                });
            }

            // Buscar el estado Asignado
            var estadoAsignado = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "Asignado");

            if (estadoAsignado == null)
            {
                return StatusCode(500, new
                {
                    mensaje = "No se encontró el estado Asignado"
                });
            }

            // Guardar el estado anterior
            int estadoAnteriorId = reporte.EstadoId;

            // Registrar la asignación
            var asignacion = new Asignacione
            {
                ReporteId = reporte.Id,
                ResponsableId = responsable.Id,
                AdministradorId = administradorId,
                FechaAsignacion = DateTime.Now,
                Observacion = dto.Observacion?.Trim()
            };

            _context.Asignaciones.Add(asignacion);

            // Actualizar el reporte
            reporte.EstadoId = estadoAsignado.Id;
            reporte.FechaActualizacion = DateTime.Now;

            // Registrar el cambio en el historial
            var historial = new HistorialReporte
            {
                ReporteId = reporte.Id,
                UsuarioId = administradorId,
                EstadoAnteriorId = estadoAnteriorId,
                EstadoNuevoId = estadoAsignado.Id,
                Observacion = dto.Observacion?.Trim(),
                FechaCambio = DateTime.Now
            };

            _context.HistorialReportes.Add(historial);

            // Guardar todos los cambios
            await _context.SaveChangesAsync();

            return StatusCode(201, new
            {
                mensaje = "Reporte asignado correctamente",
                reporteId = reporte.Id,
                responsable = responsable.Nombre,
                estado = estadoAsignado.Nombre
            });
        }

        // GET: api/Reportes/mis-asignados
        [HttpGet("mis-asignados")]
        [Authorize(Roles = "Responsable")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]


        public async Task<IActionResult> ObtenerMisAsignados(
    [FromQuery] bool finalizados = false)
        {
            // Identificar al responsable autenticado
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int responsableId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al responsable"
                });
            }

            // Consultar las asignaciones del responsable autenticado
            var consulta = _context.Asignaciones
                .AsNoTracking()
                .Where(a => a.ResponsableId == responsableId);

            // Filtrar pendientes o finalizados
            if (finalizados)
            {
                consulta = consulta.Where(
                    a => a.FechaFinalizacion != null);
            }
            else
            {
                consulta = consulta.Where(
                    a => a.FechaFinalizacion == null);
            }

            var reportes = await consulta
                .OrderByDescending(a => a.FechaAsignacion)
                .Select(a => new
                {
                    AsignacionId = a.Id,
                    ReporteId = a.ReporteId,
                    a.Reporte.Titulo,
                    a.Reporte.Descripcion,
                    a.Reporte.Direccion,
                    Categoria = a.Reporte.Categoria.Nombre,
                    Estado = a.Reporte.Estado.Nombre,
                    a.FechaAsignacion,
                    a.FechaFinalizacion,
                    a.Observacion
                })
                .ToListAsync();

            return Ok(reportes);
        }


        // PUT: api/Reportes/1/iniciar-atencion
        [HttpPut("{id:int}/iniciar-atencion")]
        [Authorize(Roles = "Responsable")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> IniciarAtencion(int id)
        {
            // Identificar al responsable autenticado
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int responsableId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al responsable"
                });
            }

            // Verificar que el reporte esté asignado a este responsable
            var asignacion = await _context.Asignaciones
                .FirstOrDefaultAsync(a =>
                    a.ReporteId == id &&
                    a.ResponsableId == responsableId &&
                    a.FechaFinalizacion == null);

            if (asignacion == null)
            {
                return Forbid();
            }

            // Buscar el reporte
            var reporte = await _context.Reportes
                .FirstOrDefaultAsync(r => r.Id == id);

            if (reporte == null)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            // Verificar que esté en estado Asignado
            var estadoAsignado = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "Asignado");

            var estadoEnProceso = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "En proceso");

            if (estadoAsignado == null || estadoEnProceso == null)
            {
                return StatusCode(500, new
                {
                    mensaje = "No se encontraron los estados necesarios"
                });
            }

            if (reporte.EstadoId != estadoAsignado.Id)
            {
                return BadRequest(new
                {
                    mensaje = "El reporte no está en estado Asignado"
                });
            }

            // Actualizar estado
            reporte.EstadoId = estadoEnProceso.Id;
            reporte.FechaActualizacion = DateTime.Now;

            // Registrar historial
            var historial = new HistorialReporte
            {
                ReporteId = reporte.Id,
                UsuarioId = responsableId,
                EstadoAnteriorId = estadoAsignado.Id,
                EstadoNuevoId = estadoEnProceso.Id,
                Observacion = "El responsable inició la atención del reporte",
                FechaCambio = DateTime.Now
            };

            _context.HistorialReportes.Add(historial);

            await _context.SaveChangesAsync();

            return Ok(new
            {
                mensaje = "Atención iniciada correctamente",
                reporteId = reporte.Id,
                estado = estadoEnProceso.Nombre,
                responsableId
            });
        }

        // PUT: api/Reportes/1/resolver
        [HttpPut("{id:int}/resolver")]
        [Authorize(Roles = "Responsable")]
        [ProducesResponseType(StatusCodes.Status200OK)]
        [ProducesResponseType(StatusCodes.Status400BadRequest)]
        [ProducesResponseType(StatusCodes.Status401Unauthorized)]
        [ProducesResponseType(StatusCodes.Status403Forbidden)]
        [ProducesResponseType(StatusCodes.Status404NotFound)]
        public async Task<IActionResult> ResolverReporte(int id)
        {
            var idToken = User.FindFirst(
                JwtRegisteredClaimNames.Sub)?.Value;

            if (!int.TryParse(idToken, out int responsableId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al responsable"
                });
            }

            // Verificar asignación activa
            var asignacion = await _context.Asignaciones
                .FirstOrDefaultAsync(a =>
                    a.ReporteId == id &&
                    a.ResponsableId == responsableId &&
                    a.FechaFinalizacion == null);

            if (asignacion == null)
            {
                return Forbid();
            }

            // Buscar reporte
            var reporte = await _context.Reportes
                .FirstOrDefaultAsync(r => r.Id == id);

            if (reporte == null)
            {
                return NotFound(new
                {
                    mensaje = "Reporte no encontrado"
                });
            }

            // Buscar estados
            var estadoEnProceso = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "En proceso");

            var estadoResuelto = await _context.Estados
                .FirstOrDefaultAsync(e => e.Nombre == "Resuelto");

            if (estadoEnProceso == null || estadoResuelto == null)
            {
                return StatusCode(500, new
                {
                    mensaje = "No se encontraron los estados necesarios"
                });
            }

            if (reporte.EstadoId != estadoEnProceso.Id)
            {
                return BadRequest(new
                {
                    mensaje = "El reporte debe estar En proceso para resolverlo"
                });
            }

            // Actualizar reporte
            reporte.EstadoId = estadoResuelto.Id;
            reporte.FechaActualizacion = DateTime.Now;

            // Finalizar asignación
            asignacion.FechaFinalizacion = DateTime.Now;

            // Registrar historial
            var historial = new HistorialReporte
            {
                ReporteId = reporte.Id,
                UsuarioId = responsableId,
                EstadoAnteriorId = estadoEnProceso.Id,
                EstadoNuevoId = estadoResuelto.Id,
                Observacion = "El responsable finalizó la atención del reporte",
                FechaCambio = DateTime.Now
            };

            _context.HistorialReportes.Add(historial);

            await _context.SaveChangesAsync();

            return Ok(new
            {
                mensaje = "Reporte resuelto correctamente",
                reporteId = reporte.Id,
                estado = estadoResuelto.Nombre,
                responsableId,
                fechaFinalizacion = asignacion.FechaFinalizacion
            });
        }

        [HttpGet("mis-reportes")]
        [Authorize(Roles = "Vecino")]
        public async Task<IActionResult> ObtenerMisReportes()
        {
            var usuarioIdTexto = User.FindFirstValue(
                ClaimTypes.NameIdentifier
            ) ?? User.FindFirstValue("sub");

            if (!int.TryParse(usuarioIdTexto, out int usuarioId))
            {
                return Unauthorized(new
                {
                    mensaje = "No se pudo identificar al usuario."
                });
            }

            var reportes = await _context.Reportes
                .AsNoTracking()
                .Where(r => r.UsuarioId == usuarioId)
                .OrderByDescending(r => r.FechaCreacion)
                .Select(r => new
                {
                    r.Id,
                    r.Titulo,
                    r.Descripcion,
                    r.Direccion,
                    r.FechaCreacion,
                    categoria = r.Categoria.Nombre,
                    estado = r.Estado.Nombre
                })
                .ToListAsync();

            return Ok(reportes);
        }

    }

}
