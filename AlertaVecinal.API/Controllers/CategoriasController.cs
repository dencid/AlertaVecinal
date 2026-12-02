using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AlertaVecinal.API.Data;

namespace AlertaVecinal.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CategoriasController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public CategoriasController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: api/Categorias
        [HttpGet]
        public async Task<IActionResult> ObtenerCategorias()
        {
            var categorias = await _context.Categorias
                .AsNoTracking()
                .Where(c => c.Activo)
                .Select(c => new
                {
                    c.Id,
                    c.Nombre,
                    c.Descripcion
                })
                .ToListAsync();

            return Ok(categorias);
        }
    }
}
