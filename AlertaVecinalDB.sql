-- AlertaVecinal - Script de creacion de base de datos
-- Proyecto academico

USE [master];
GO

CREATE DATABASE [AlertaVecinalDB];
GO

USE [AlertaVecinalDB]
GO
/****** Objeto: Table [dbo].[Asignaciones] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Asignaciones](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReporteId] [int] NOT NULL,
	[ResponsableId] [int] NOT NULL,
	[AdministradorId] [int] NOT NULL,
	[FechaAsignacion] [datetime2](7) NOT NULL,
	[FechaFinalizacion] [datetime2](7) NULL,
	[Observacion] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Categorias] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Categorias](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](100) NOT NULL,
	[Descripcion] [nvarchar](250) NULL,
	[Activo] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Estados] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Estados](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](50) NOT NULL,
	[Descripcion] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Evidencias] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Evidencias](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReporteId] [int] NOT NULL,
	[UsuarioId] [int] NOT NULL,
	[RutaImagen] [nvarchar](500) NOT NULL,
	[TipoEvidencia] [nvarchar](20) NOT NULL,
	[Descripcion] [nvarchar](250) NULL,
	[FechaRegistro] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[HistorialReportes] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HistorialReportes](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReporteId] [int] NOT NULL,
	[UsuarioId] [int] NOT NULL,
	[EstadoAnteriorId] [int] NULL,
	[EstadoNuevoId] [int] NOT NULL,
	[Observacion] [nvarchar](500) NULL,
	[FechaCambio] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Reportes] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Reportes](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UsuarioId] [int] NOT NULL,
	[CategoriaId] [int] NOT NULL,
	[EstadoId] [int] NOT NULL,
	[Titulo] [nvarchar](150) NOT NULL,
	[Descripcion] [nvarchar](max) NOT NULL,
	[Direccion] [nvarchar](250) NULL,
	[Latitud] [decimal](10, 7) NULL,
	[Longitud] [decimal](10, 7) NULL,
	[FechaCreacion] [datetime2](7) NOT NULL,
	[FechaActualizacion] [datetime2](7) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Roles] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](50) NOT NULL,
	[Descripcion] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Nombre] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Usuarios] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Usuarios](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [nvarchar](100) NOT NULL,
	[Correo] [nvarchar](150) NOT NULL,
	[PasswordHash] [nvarchar](255) NOT NULL,
	[Telefono] [nvarchar](20) NULL,
	[RolId] [int] NOT NULL,
	[Activo] [bit] NOT NULL,
	[FechaRegistro] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Correo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Votos] Fecha de script: 2/12/2026 08:35:34 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Votos](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ReporteId] [int] NOT NULL,
	[UsuarioId] [int] NOT NULL,
	[FechaVoto] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Votos_Reporte_Usuario] UNIQUE NONCLUSTERED 
(
	[ReporteId] ASC,
	[UsuarioId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Asignaciones] ADD  DEFAULT (sysdatetime()) FOR [FechaAsignacion]
GO
ALTER TABLE [dbo].[Categorias] ADD  DEFAULT ((1)) FOR [Activo]
GO
ALTER TABLE [dbo].[Evidencias] ADD  DEFAULT (sysdatetime()) FOR [FechaRegistro]
GO
ALTER TABLE [dbo].[HistorialReportes] ADD  DEFAULT (sysdatetime()) FOR [FechaCambio]
GO
ALTER TABLE [dbo].[Reportes] ADD  DEFAULT ((1)) FOR [EstadoId]
GO
ALTER TABLE [dbo].[Reportes] ADD  DEFAULT (sysdatetime()) FOR [FechaCreacion]
GO
ALTER TABLE [dbo].[Usuarios] ADD  DEFAULT ((1)) FOR [Activo]
GO
ALTER TABLE [dbo].[Usuarios] ADD  DEFAULT (sysdatetime()) FOR [FechaRegistro]
GO
ALTER TABLE [dbo].[Votos] ADD  DEFAULT (sysdatetime()) FOR [FechaVoto]
GO
ALTER TABLE [dbo].[Asignaciones]  WITH CHECK ADD  CONSTRAINT [FK_Asignaciones_Administrador] FOREIGN KEY([AdministradorId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[Asignaciones] CHECK CONSTRAINT [FK_Asignaciones_Administrador]
GO
ALTER TABLE [dbo].[Asignaciones]  WITH CHECK ADD  CONSTRAINT [FK_Asignaciones_Reportes] FOREIGN KEY([ReporteId])
REFERENCES [dbo].[Reportes] ([Id])
GO
ALTER TABLE [dbo].[Asignaciones] CHECK CONSTRAINT [FK_Asignaciones_Reportes]
GO
ALTER TABLE [dbo].[Asignaciones]  WITH CHECK ADD  CONSTRAINT [FK_Asignaciones_Responsable] FOREIGN KEY([ResponsableId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[Asignaciones] CHECK CONSTRAINT [FK_Asignaciones_Responsable]
GO
ALTER TABLE [dbo].[Evidencias]  WITH CHECK ADD  CONSTRAINT [FK_Evidencias_Reportes] FOREIGN KEY([ReporteId])
REFERENCES [dbo].[Reportes] ([Id])
GO
ALTER TABLE [dbo].[Evidencias] CHECK CONSTRAINT [FK_Evidencias_Reportes]
GO
ALTER TABLE [dbo].[Evidencias]  WITH CHECK ADD  CONSTRAINT [FK_Evidencias_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[Evidencias] CHECK CONSTRAINT [FK_Evidencias_Usuarios]
GO
ALTER TABLE [dbo].[HistorialReportes]  WITH CHECK ADD  CONSTRAINT [FK_Historial_EstadoAnterior] FOREIGN KEY([EstadoAnteriorId])
REFERENCES [dbo].[Estados] ([Id])
GO
ALTER TABLE [dbo].[HistorialReportes] CHECK CONSTRAINT [FK_Historial_EstadoAnterior]
GO
ALTER TABLE [dbo].[HistorialReportes]  WITH CHECK ADD  CONSTRAINT [FK_Historial_EstadoNuevo] FOREIGN KEY([EstadoNuevoId])
REFERENCES [dbo].[Estados] ([Id])
GO
ALTER TABLE [dbo].[HistorialReportes] CHECK CONSTRAINT [FK_Historial_EstadoNuevo]
GO
ALTER TABLE [dbo].[HistorialReportes]  WITH CHECK ADD  CONSTRAINT [FK_Historial_Reportes] FOREIGN KEY([ReporteId])
REFERENCES [dbo].[Reportes] ([Id])
GO
ALTER TABLE [dbo].[HistorialReportes] CHECK CONSTRAINT [FK_Historial_Reportes]
GO
ALTER TABLE [dbo].[HistorialReportes]  WITH CHECK ADD  CONSTRAINT [FK_Historial_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[HistorialReportes] CHECK CONSTRAINT [FK_Historial_Usuarios]
GO
ALTER TABLE [dbo].[Reportes]  WITH CHECK ADD  CONSTRAINT [FK_Reportes_Categorias] FOREIGN KEY([CategoriaId])
REFERENCES [dbo].[Categorias] ([Id])
GO
ALTER TABLE [dbo].[Reportes] CHECK CONSTRAINT [FK_Reportes_Categorias]
GO
ALTER TABLE [dbo].[Reportes]  WITH CHECK ADD  CONSTRAINT [FK_Reportes_Estados] FOREIGN KEY([EstadoId])
REFERENCES [dbo].[Estados] ([Id])
GO
ALTER TABLE [dbo].[Reportes] CHECK CONSTRAINT [FK_Reportes_Estados]
GO
ALTER TABLE [dbo].[Reportes]  WITH CHECK ADD  CONSTRAINT [FK_Reportes_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[Reportes] CHECK CONSTRAINT [FK_Reportes_Usuarios]
GO
ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Roles] FOREIGN KEY([RolId])
REFERENCES [dbo].[Roles] ([Id])
GO
ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Roles]
GO
ALTER TABLE [dbo].[Votos]  WITH CHECK ADD  CONSTRAINT [FK_Votos_Reportes] FOREIGN KEY([ReporteId])
REFERENCES [dbo].[Reportes] ([Id])
GO
ALTER TABLE [dbo].[Votos] CHECK CONSTRAINT [FK_Votos_Reportes]
GO
ALTER TABLE [dbo].[Votos]  WITH CHECK ADD  CONSTRAINT [FK_Votos_Usuarios] FOREIGN KEY([UsuarioId])
REFERENCES [dbo].[Usuarios] ([Id])
GO
ALTER TABLE [dbo].[Votos] CHECK CONSTRAINT [FK_Votos_Usuarios]
GO
ALTER TABLE [dbo].[Asignaciones]  WITH CHECK ADD  CONSTRAINT [CK_Asignaciones_Fechas] CHECK  (([FechaFinalizacion] IS NULL OR [FechaFinalizacion]>=[FechaAsignacion]))
GO
ALTER TABLE [dbo].[Asignaciones] CHECK CONSTRAINT [CK_Asignaciones_Fechas]
GO
ALTER TABLE [dbo].[Evidencias]  WITH CHECK ADD  CONSTRAINT [CK_Evidencias_Tipo] CHECK  (([TipoEvidencia]='Despues' OR [TipoEvidencia]='Antes'))
GO
ALTER TABLE [dbo].[Evidencias] CHECK CONSTRAINT [CK_Evidencias_Tipo]
GO
ALTER TABLE [dbo].[Reportes]  WITH CHECK ADD  CONSTRAINT [CK_Reportes_Latitud] CHECK  (([Latitud]>=(-90) AND [Latitud]<=(90)))
GO
ALTER TABLE [dbo].[Reportes] CHECK CONSTRAINT [CK_Reportes_Latitud]
GO
ALTER TABLE [dbo].[Reportes]  WITH CHECK ADD  CONSTRAINT [CK_Reportes_Longitud] CHECK  (([Longitud]>=(-180) AND [Longitud]<=(180)))
GO
ALTER TABLE [dbo].[Reportes] CHECK CONSTRAINT [CK_Reportes_Longitud]
GO

-- =============================================
-- DATOS INICIALES DE ALERTAVECINAL
-- =============================================

-- Roles del sistema

SET IDENTITY_INSERT dbo.Roles ON;

INSERT INTO dbo.Roles (Id, Nombre, Descripcion)
VALUES
(1, N'Administrador', N'Gestiona reportes y usuarios'),
(2, N'Vecino', N'Registra y consulta incidencias'),
(3, N'Responsable', N'Atiende incidencias asignadas');

SET IDENTITY_INSERT dbo.Roles OFF;
GO

-- Categorias de reportes

SET IDENTITY_INSERT dbo.Categorias ON;

INSERT INTO dbo.Categorias (Id, Nombre, Descripcion, Activo)
VALUES
(1, N'Baches', N'Calles deterioradas o con agujeros', 1),
(2, N'Alumbrado público', N'Luminarias apagadas o dañadas', 1),
(3, N'Fugas de agua', N'Fugas en tuberías o sistemas de agua', 1),
(4, N'Basura', N'Acumulación de desechos en espacios públicos', 1),
(5, N'Alcantarillado', N'Drenajes o alcantarillas dañadas', 1),
(6, N'Infraestructura', N'Daños en aceras, puentes y espacios públicos', 1),
(7, N'Otros', N'Incidencias que no pertenecen a otra categoría', 1);

SET IDENTITY_INSERT dbo.Categorias OFF;
GO

-- Estados de los reportes

SET IDENTITY_INSERT dbo.Estados ON;

INSERT INTO dbo.Estados (Id, Nombre, Descripcion)
VALUES
(1, N'Recibido', N'El reporte fue registrado correctamente'),
(2, N'En revisión', N'El administrador está evaluando el reporte'),
(3, N'Asignado', N'El reporte fue asignado a un responsable'),
(4, N'En proceso', N'Se está trabajando en la solución'),
(5, N'Resuelto', N'La incidencia fue solucionada'),
(6, N'Rechazado', N'El reporte fue rechazado con justificación');

SET IDENTITY_INSERT dbo.Estados OFF;
GO

-- Fin del script de base de datos