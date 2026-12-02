
using Microsoft.AspNetCore.Authorization;
using System.Security.Claims;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using AlertaVecinal.API.Data;
using AlertaVecinal.API.DTOs;
using AlertaVecinal.API.Models;
using System.IdentityModel.Tokens.Jwt;
using Microsoft.IdentityModel.Tokens;
using System.Text;

namespace AlertaVecinal.API.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UsuariosController : ControllerBase
    {
        private readonly ApplicationDbContext _context;
        private readonly IConfiguration _configuration;
        private readonly PasswordHasher<Usuario> _passwordHasher = new();

        public UsuariosController(
            ApplicationDbContext context,
            IConfiguration configuration)
        {
            _context = context;
            _configuration = configuration;
        }

        // POST: api/Usuarios/registro
        [HttpPost("registro")]
        public async Task<IActionResult> Registrar(
            [FromBody] RegistroUsuarioDto dto)
        {
            var correo = dto.Correo.Trim().ToLowerInvariant();

            // Comprobar que el correo no esté registrado
            var existe = await _context.Usuarios
                .AnyAsync(u => u.Correo == correo);

            if (existe)
            {
                return Conflict(new
                {
                    mensaje = "El correo ya está registrado"
                });
            }

            // Buscar el rol Vecino en SQL Server
            var rolVecino = await _context.Roles
                .FirstOrDefaultAsync(r => r.Nombre == "Vecino");

            if (rolVecino == null)
            {
                return StatusCode(500, new
                {
                    mensaje = "No se encontró el rol Vecino"
                });
            }

            // Crear el usuario
            var usuario = new Usuario
            {
                Nombre = dto.Nombre.Trim(),
                Correo = correo,
                Telefono = dto.Telefono?.Trim(),
                RolId = rolVecino.Id,
                Activo = true,
                FechaRegistro = DateTime.Now
            };

            // Proteger la contraseña antes de guardarla
            usuario.PasswordHash =
                _passwordHasher.HashPassword(usuario, dto.Password);

            _context.Usuarios.Add(usuario);
            await _context.SaveChangesAsync();

            return StatusCode(201, new
            {
                mensaje = "Usuario registrado correctamente",
                id = usuario.Id,
                nombre = usuario.Nombre,
                correo = usuario.Correo,
                rol = rolVecino.Nombre
            });
        }


        // POST: api/Usuarios/login
        [HttpPost("login")]
        public async Task<IActionResult> Login(
            [FromBody] LoginUsuarioDto dto)
        {
            var correo = dto.Correo.Trim().ToLowerInvariant();

            // Buscar usuario y su rol
            var usuario = await _context.Usuarios
                .Include(u => u.Rol)
                .FirstOrDefaultAsync(u => u.Correo == correo);

            // Evitar revelar si el correo existe
            if (usuario == null || !usuario.Activo)
            {
                return Unauthorized(new
                {
                    mensaje = "Credenciales incorrectas"
                });
            }

            // Verificar contraseña protegida
            var resultado = _passwordHasher.VerifyHashedPassword(
                usuario,
                usuario.PasswordHash,
                dto.Password
            );

            if (resultado == PasswordVerificationResult.Failed)
            {
                return Unauthorized(new
                {
                    mensaje = "Credenciales incorrectas"
                });
            }

            // Leer parámetros JWT
            var jwtKey = _configuration["Jwt:Key"]!;
            var jwtIssuer = _configuration["Jwt:Issuer"]!;
            var jwtAudience = _configuration["Jwt:Audience"]!;

            // Crear los datos de identidad del usuario
            var claims = new List<Claim>
    {
        new Claim(JwtRegisteredClaimNames.Sub,
            usuario.Id.ToString()),

        new Claim(JwtRegisteredClaimNames.Email,
            usuario.Correo),

        new Claim(ClaimTypes.Role,
            usuario.Rol.Nombre)
    };

            // Firmar el token
            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(jwtKey)
            );

            var credentials = new SigningCredentials(
                key,
                SecurityAlgorithms.HmacSha256
            );

            var expiracion = DateTime.UtcNow.AddHours(2);

            var token = new JwtSecurityToken(
                issuer: jwtIssuer,
                audience: jwtAudience,
                claims: claims,
                expires: expiracion,
                signingCredentials: credentials
            );

            var tokenString = new JwtSecurityTokenHandler()
                .WriteToken(token);

            return Ok(new
            {
                mensaje = "Inicio de sesión exitoso",
                token = tokenString,
                expiracion,
                usuario = new
                {
                    usuario.Id,
                    usuario.Nombre,
                    usuario.Correo,
                    rol = usuario.Rol.Nombre
                }
            });
        }

        // GET: api/Usuarios/perfil
        [Authorize]
        [HttpGet("perfil")]
        public IActionResult ObtenerPerfil()
        {
            var id = User.FindFirstValue(
                JwtRegisteredClaimNames.Sub
            );

            var correo = User.FindFirstValue(
                JwtRegisteredClaimNames.Email
            );

            var rol = User.FindFirstValue(
                ClaimTypes.Role
            );

            return Ok(new
            {
                mensaje = "Acceso autorizado",
                id,
                correo,
                rol
            });
        }

        // GET: api/Usuarios/solo-administrador
        [Authorize(Roles = "Administrador")]
        [HttpGet("solo-administrador")]
        public IActionResult SoloAdministrador()
        {
            return Ok(new
            {
                mensaje = "Bienvenido, administrador",
                acceso = "Autorizado"
            });
     
        }

        // GET: api/Usuarios/responsables
        [HttpGet("responsables")]
        [Authorize(Roles = "Administrador")]
        public async Task<IActionResult> ObtenerResponsables()
        {
            var responsables = await _context.Usuarios
                .AsNoTracking()
                .Where(u =>
                    u.Activo &&
                    u.Rol.Nombre == "Responsable")
                .OrderBy(u => u.Nombre)
                .Select(u => new
                {
                    u.Id,
                    u.Nombre,
                    u.Correo
                })
                .ToListAsync();

            return Ok(responsables);
        }
    }
}
