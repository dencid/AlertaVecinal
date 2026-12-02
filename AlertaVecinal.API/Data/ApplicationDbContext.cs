using System;
using System.Collections.Generic;
using AlertaVecinal.API.Models;
using Microsoft.EntityFrameworkCore;

namespace AlertaVecinal.API.Data;

public partial class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Asignacione> Asignaciones { get; set; }

    public virtual DbSet<Categoria> Categorias { get; set; }

    public virtual DbSet<Estado> Estados { get; set; }

    public virtual DbSet<Evidencia> Evidencias { get; set; }

    public virtual DbSet<HistorialReporte> HistorialReportes { get; set; }

    public virtual DbSet<Reporte> Reportes { get; set; }

    public virtual DbSet<Role> Roles { get; set; }

    public virtual DbSet<Usuario> Usuarios { get; set; }

    public virtual DbSet<Voto> Votos { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Asignacione>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Asignaci__3214EC078A823E27");

            entity.Property(e => e.FechaAsignacion).HasDefaultValueSql("(sysdatetime())");
            entity.Property(e => e.Observacion).HasMaxLength(500);

            entity.HasOne(d => d.Administrador).WithMany(p => p.AsignacioneAdministradors)
                .HasForeignKey(d => d.AdministradorId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Asignaciones_Administrador");

            entity.HasOne(d => d.Reporte).WithMany(p => p.Asignaciones)
                .HasForeignKey(d => d.ReporteId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Asignaciones_Reportes");

            entity.HasOne(d => d.Responsable).WithMany(p => p.AsignacioneResponsables)
                .HasForeignKey(d => d.ResponsableId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Asignaciones_Responsable");
        });

        modelBuilder.Entity<Categoria>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Categori__3214EC07B4E60627");

            entity.HasIndex(e => e.Nombre, "UQ__Categori__75E3EFCFA28E003E").IsUnique();

            entity.Property(e => e.Activo).HasDefaultValue(true);
            entity.Property(e => e.Descripcion).HasMaxLength(250);
            entity.Property(e => e.Nombre).HasMaxLength(100);
        });

        modelBuilder.Entity<Estado>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Estados__3214EC0777A4CDF7");

            entity.HasIndex(e => e.Nombre, "UQ__Estados__75E3EFCF0AB53B4E").IsUnique();

            entity.Property(e => e.Descripcion).HasMaxLength(200);
            entity.Property(e => e.Nombre).HasMaxLength(50);
        });

        modelBuilder.Entity<Evidencia>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Evidenci__3214EC07508D20F9");

            entity.Property(e => e.Descripcion).HasMaxLength(250);
            entity.Property(e => e.FechaRegistro).HasDefaultValueSql("(sysdatetime())");
            entity.Property(e => e.RutaImagen).HasMaxLength(500);
            entity.Property(e => e.TipoEvidencia).HasMaxLength(20);

            entity.HasOne(d => d.Reporte).WithMany(p => p.Evidencia)
                .HasForeignKey(d => d.ReporteId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Evidencias_Reportes");

            entity.HasOne(d => d.Usuario).WithMany(p => p.Evidencia)
                .HasForeignKey(d => d.UsuarioId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Evidencias_Usuarios");
        });

        modelBuilder.Entity<HistorialReporte>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Historia__3214EC07CC84EF11");

            entity.Property(e => e.FechaCambio).HasDefaultValueSql("(sysdatetime())");
            entity.Property(e => e.Observacion).HasMaxLength(500);

            entity.HasOne(d => d.EstadoAnterior).WithMany(p => p.HistorialReporteEstadoAnteriors)
                .HasForeignKey(d => d.EstadoAnteriorId)
                .HasConstraintName("FK_Historial_EstadoAnterior");

            entity.HasOne(d => d.EstadoNuevo).WithMany(p => p.HistorialReporteEstadoNuevos)
                .HasForeignKey(d => d.EstadoNuevoId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Historial_EstadoNuevo");

            entity.HasOne(d => d.Reporte).WithMany(p => p.HistorialReportes)
                .HasForeignKey(d => d.ReporteId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Historial_Reportes");

            entity.HasOne(d => d.Usuario).WithMany(p => p.HistorialReportes)
                .HasForeignKey(d => d.UsuarioId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Historial_Usuarios");
        });

        modelBuilder.Entity<Reporte>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Reportes__3214EC0788ED241F");

            entity.Property(e => e.Direccion).HasMaxLength(250);
            entity.Property(e => e.EstadoId).HasDefaultValue(1);
            entity.Property(e => e.FechaCreacion).HasDefaultValueSql("(sysdatetime())");
            entity.Property(e => e.Latitud).HasColumnType("decimal(10, 7)");
            entity.Property(e => e.Longitud).HasColumnType("decimal(10, 7)");
            entity.Property(e => e.Titulo).HasMaxLength(150);

            entity.HasOne(d => d.Categoria).WithMany(p => p.Reportes)
                .HasForeignKey(d => d.CategoriaId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Reportes_Categorias");

            entity.HasOne(d => d.Estado).WithMany(p => p.Reportes)
                .HasForeignKey(d => d.EstadoId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Reportes_Estados");

            entity.HasOne(d => d.Usuario).WithMany(p => p.Reportes)
                .HasForeignKey(d => d.UsuarioId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Reportes_Usuarios");
        });

        modelBuilder.Entity<Role>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Roles__3214EC07CF1FEA93");

            entity.HasIndex(e => e.Nombre, "UQ__Roles__75E3EFCF3CCDFA92").IsUnique();

            entity.Property(e => e.Descripcion).HasMaxLength(200);
            entity.Property(e => e.Nombre).HasMaxLength(50);
        });

        modelBuilder.Entity<Usuario>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Usuarios__3214EC074E3D8106");

            entity.HasIndex(e => e.Correo, "UQ__Usuarios__60695A19D09AD3C7").IsUnique();

            entity.Property(e => e.Activo).HasDefaultValue(true);
            entity.Property(e => e.Correo).HasMaxLength(150);
            entity.Property(e => e.FechaRegistro).HasDefaultValueSql("(sysdatetime())");
            entity.Property(e => e.Nombre).HasMaxLength(100);
            entity.Property(e => e.PasswordHash).HasMaxLength(255);
            entity.Property(e => e.Telefono).HasMaxLength(20);

            entity.HasOne(d => d.Rol).WithMany(p => p.Usuarios)
                .HasForeignKey(d => d.RolId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Usuarios_Roles");
        });

        modelBuilder.Entity<Voto>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK__Votos__3214EC07F7441AF0");

            entity.HasIndex(e => new { e.ReporteId, e.UsuarioId }, "UQ_Votos_Reporte_Usuario").IsUnique();

            entity.Property(e => e.FechaVoto).HasDefaultValueSql("(sysdatetime())");

            entity.HasOne(d => d.Reporte).WithMany(p => p.Votos)
                .HasForeignKey(d => d.ReporteId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Votos_Reportes");

            entity.HasOne(d => d.Usuario).WithMany(p => p.Votos)
                .HasForeignKey(d => d.UsuarioId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Votos_Usuarios");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
