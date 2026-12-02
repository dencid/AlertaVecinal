using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AlertaVecinal.API.Data;

namespace AlertaVecinal.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class EstadosController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public EstadosController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Estados
        [HttpGet]
        public async Task<IActionResult> ObtenerEstados()
        {
            var estados = await _context.Estados
                .AsNoTracking()
                .OrderBy(e => e.Id)
                .Select(e => new
                {
                    e.Id,
                    e.Nombre,
                    e.Descripcion
                })
                .ToListAsync();

            return Ok(estados);
        }
    }
}
