# AlertaVecinal

## Descripción del proyecto

AlertaVecinal es una aplicación móvil desarrollada para facilitar
el registro, seguimiento y gestión de incidencias comunitarias.

La aplicación permite a los vecinos reportar problemas relacionados
con la infraestructura y los servicios públicos de su comunidad,
adjuntar evidencias fotográficas y consultar el estado de atención
de sus reportes.

El sistema utiliza una arquitectura cliente-servidor, compuesta
por una aplicación móvil, una API REST y una base de datos relacional.

## Objetivo general

Desarrollar una aplicación móvil que facilite la comunicación entre
los vecinos y los responsables de atender incidencias comunitarias,
permitiendo una gestión organizada y transparente de los reportes.

## Tecnologías utilizadas

| Componente | Tecnología |
|---|---|
| Aplicación móvil | Flutter |
| Lenguaje móvil | Dart |
| Backend | ASP.NET Core Web API |
| Lenguaje backend | C# |
| Framework backend | .NET 10 |
| Base de datos | Microsoft SQL Server |
| Acceso a datos | Entity Framework Core |
| Autenticación | JSON Web Token (JWT) |
| Documentación de API | Swagger |
| Control de versiones | Git y GitHub |

## Funcionalidades principales

- Registro e inicio de sesión de usuarios.
- Autenticación mediante JWT.
- Gestión de usuarios según su rol.
- Registro de incidencias comunitarias.
- Clasificación de reportes por categorías.
- Registro de ubicación de incidencias.
- Incorporación de evidencias fotográficas.
- Consulta de reportes comunitarios.
- Seguimiento del estado de los reportes.
- Gestión administrativa de incidencias.

## Roles del sistema

### Administrador

Gestiona los usuarios, supervisa los reportes comunitarios
y administra el proceso de atención de incidencias.

### Vecino

Registra incidencias, adjunta evidencias y consulta
los reportes de la comunidad.

### Responsable

Atiende las incidencias que le son asignadas.

## Categorías de incidencias

- Baches.
- Alumbrado público.
- Fugas de agua.
- Basura.
- Alcantarillado.
- Infraestructura.
- Otros.

## Estados de los reportes

1. Recibido.
2. En revisión.
3. Asignado.
4. En proceso.
5. Resuelto.
6. Rechazado.

## Arquitectura del sistema

La comunicación entre los componentes se realiza mediante
solicitudes HTTP y una API REST.

```text
Aplicación móvil Flutter
          |
          | HTTP / JSON / JWT
          |
          v
ASP.NET Core Web API
          |
          | Entity Framework Core
          |
          v
Microsoft SQL Server
```

## Estructura del repositorio

```text
AlertaVecinal/
|
|-- AlertaVecinal.API/
|   |-- Controllers/
|   |-- Models/
|   |-- Data/
|   |-- DT0s/
|   |-- Program.cs
|   |-- appsettings.json
|
|-- alerta_vecinal_app/
|   |-- android/
|   |-- lib/
|   |-- pubspec.yaml
|
|-- AlertaVecinalDB.sql
|-- .gitignore
|-- README.md
```

## Requisitos de instalación

- .NET SDK 10.
- Flutter SDK.
- Dart SDK, incluido en Flutter.
- Microsoft SQL Server.
- SQL Server Management Studio.
- Android Studio y emulador Android.
- Visual Studio Code o un editor compatible.
- Git.

## Instalación y configuración

### 1. Obtener el proyecto

Descargar o clonar el repositorio desde GitHub.

### 2. Crear la base de datos

Abrir SQL Server Management Studio y conectarse
a una instancia local de SQL Server.

Abrir y ejecutar el archivo:

AlertaVecinalDB.sql

El script está diseñado para una instalación nueva,
en la que no exista previamente la base de datos.

Este archivo crea la base de datos AlertaVecinalDB
con las siguientes nueve tablas:

- Roles.
- Usuarios.
- Categorias.
- Estados.
- Reportes.
- Evidencias.
- Votos.
- Asignaciones.
- HistorialReportes.

También incorpora los registros iniciales necesarios:

- 3 roles.
- 7 categorías.
- 6 estados.

Por seguridad y privacidad, el script no contiene
usuarios registrados, contraseñas ni reportes reales.

El script fue probado satisfactoriamente en SQL Server 2025.

### 3. Configurar la conexión a SQL Server

Ingresar a la carpeta AlertaVecinal.API y revisar
el archivo appsettings.json.

La conexión predeterminada utiliza autenticación
integrada de Windows y una instancia local de SQL Server.

```text
Server=localhost;Database=AlertaVecinalDB;Trusted_Connection=True;TrustServerCertificate=True;
```

Si se utiliza una instancia diferente, modificar
la cadena de conexión según corresponda.

### 4. Configurar la autenticación JWT

Abrir una terminal dentro de AlertaVecinal.API.

Configurar los secretos de usuario mediante los
siguientes comandos:

```powershell
dotnet user-secrets set "Jwt:Key" "REEMPLAZAR_CON_UNA_CLAVE_ALEATORIA_SEGURA"
dotnet user-secrets set "Jwt:Issuer" "AlertaVecinalAPI"
dotnet user-secrets set "Jwt:Audience" "AlertaVecinalApp"
```

La clave JWT debe sustituirse por una clave propia,
aleatoria y segura, de al menos 32 bytes.

Los secretos de usuario se almacenan fuera del repositorio
y no deben publicarse en GitHub.

### 5. Ejecutar la API

Desde la carpeta AlertaVecinal.API, ejecutar:

```powershell
dotnet restore
dotnet build
dotnet run --launch-profile http
```

La API utiliza la siguiente dirección local:

```text
http://localhost:5199
```

La documentación de los servicios REST puede
consultarse mediante Swagger:

```text
http://localhost:5199/swagger
```

### 6. Ejecutar la aplicación móvil

Abrir una terminal dentro de la carpeta
alerta_vecinal_app.

Ejecutar:

```powershell
flutter pub get
flutter analyze
flutter run
```

La aplicación está configurada para comunicarse
con la API desde el emulador de Android mediante:

```text
http://10.0.2.2:5199
```

La dirección 10.0.2.2 permite que el emulador Android
acceda al servidor local del equipo anfitrión.

Si se utiliza un dispositivo físico, será necesario
adaptar la dirección de la API y la configuración de red.

### 7. Acceso inicial al sistema

Registrar un usuario desde la aplicación móvil.

Los usuarios registrados reciben inicialmente
el rol Vecino.

Para realizar pruebas administrativas, se puede
asignar el rol Administrador a un usuario de prueba
desde SQL Server, utilizando su identificador.

```sql
USE AlertaVecinalDB;
GO

-- Sustituir 0 por el Id del usuario de prueba.
UPDATE dbo.Usuarios
SET RolId = 1
WHERE Id = 0;
```

Después de modificar el rol, cerrar sesión e iniciar
sesión nuevamente para obtener un nuevo token JWT.

## Seguridad y privacidad

El proyecto implementa las siguientes medidas:

- Autenticación mediante tokens JWT.
- Almacenamiento seguro del token en la aplicación móvil.
- Almacenamiento de contraseñas mediante hash.
- Separación de funcionalidades según roles.
- Exclusión de secretos y credenciales del repositorio.
- Exclusión de evidencias fotográficas generadas durante las pruebas.
- Exclusión de archivos temporales y de compilación.
- Distribución de una base de datos sin información personal.

La configuración HTTP corresponde a un entorno local
de desarrollo académico.

Para una implementación en producción se requiere
HTTPS y una configuración de seguridad adicional.

## Contexto académico

AlertaVecinal fue desarrollado como proyecto académico
de la asignatura Programación Móvil I.

Su finalidad es aplicar los conocimientos adquiridos
en desarrollo de aplicaciones móviles, programación
de servicios web, autenticación, bases de datos
y arquitectura cliente-servidor.

## Estado del proyecto

Proyecto académico desarrollado para fines educativos
y demostrativos.
