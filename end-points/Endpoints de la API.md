# Endpoints de la API

Dec 22, 2026 · @Jose

Endpoints REST de la agenda digital escolar, obtenidos de los 44 [Casos de uso](Casos%20de%20uso.md), del [Modelo de datos](Modelo%20de%20datos.md) y de las [reglas de negocio](Disenio.md#reglas-de-negocio) RN-01 a RN-13. Están organizados por los módulos del [Diseño](Disenio.md): cada módulo publica sus propios controladores, dentro de su paquete `internal`.

Lo marcado como *Propuesta* no está en los casos de uso ni en el modelo, y debe confirmarse.

La especificación técnica está en [openapi.yaml](openapi.yaml) (OpenAPI 3.1), con los mismos endpoints, esquemas y errores. Si los dos documentos difieren, se corrige primero este y después la especificación.

## Convenciones generales

### Base, formato y versión

- **Ruta base:** `/api/v1`. Todas las rutas de este documento son relativas a ella; por ejemplo, `POST /auth/login` es `POST /api/v1/auth/login`.
- **Formato:** JSON en UTF-8, con nombres en `camelCase` y en español, igual que las columnas del modelo. Los archivos se suben con `multipart/form-data`.
- **Fechas y horas:** ISO 8601. `fecha` como `2027-03-15`, `hora` como `08:30` y los momentos con zona, como `2027-03-15T08:12:40-04:00`. El servidor trabaja con la hora de Bolivia (`America/La_Paz`).
- **Clientes:** la misma API atiende la app Android (padres, profesores y regente) y el panel web (administrativos y dirección). La tabla de cada endpoint indica el rol, no el cliente.
- **Versión:** un cambio que rompa la compatibilidad abre `/api/v2`. La app Android vieja sigue usando `/api/v1` hasta que se actualice.

### Identificadores

- Los recursos usan `uuid`, salvo el alumno.
- **Alumno (RN-09):** se identifica por el código del colegio, un número entero largo (`Long` en Java). En las rutas aparece como `{codigo}` y en el JSON como `alumnoId` o `codigo`, de tipo número.
  - *Propuesta:* si el colegio usa códigos mayores que 9.007.199.254.740.991 (el máximo que JavaScript representa sin perder precisión), se envían como texto. Con los códigos actuales del colegio no hace falta.

### Autenticación y sesiones

- Todos los endpoints piden `Authorization: Bearer <token de acceso>`, salvo los marcados como **Público**.
- El token de acceso es un JWT con `sub` (usuario), `roles` y `sid` (sesión). *Propuesta:* vence a los 15 minutos.
- El token de renovación (refresh token) es opaco, de un solo uso, y se cambia en cada renovación (`POST /auth/renovar`). *Propuesta:* vence a los 30 días sin uso.
- Un token cuya sesión está cerrada se rechaza aunque no haya vencido (RN-07). Así funcionan el cierre de sesión desde otro dispositivo y la baja de cuenta.
- **IP del cliente (RN-13):** se toma de `X-Forwarded-For` solo si el pedido viene de Nginx, el proxy inverso del servidor (ver [Monitoreo de sesiones y accesos](Disenio.md#monitoreo-de-sesiones-y-accesos)).

### Permisos

Además del rol, el servicio valida el **alcance**:

| Rol | Alcance |
| --- | --- |
| `PADRE` | Solo sus hijos vinculados y lo que les llega a ellos |
| `PROFESOR` | Solo los paralelos y materias con asignación vigente (`asignacion_docente`) |
| `REGENTE` | Todos los paralelos de la gestión vigente, para asistencia, licencias y observaciones |
| `ADMINISTRATIVO` | Toda la configuración y los datos académicos; no lee el kardex |
| `DIRECCION` | Lectura de kardex y vista general; no modifica datos |

Un pedido fuera del alcance responde `403 SIN_PERMISO`. Si revelar que el recurso existe es un problema (por ejemplo, un alumno que no es hijo del padre), responde `404 NO_ENCONTRADO`.

### Paginación

Las listas que pueden crecer son paginadas (RN-06 para tutores):

- **Parámetros:** `pagina` (desde 0), `tamanio` (*propuesta:* 20 por defecto, 100 como máximo) y `orden` (por ejemplo `apellidos,asc`).
- **Respuesta:**

```json
{
  "contenido": [ ],
  "pagina": 0,
  "tamanio": 20,
  "total": 412,
  "totalPaginas": 21
}
```

### Errores

Los errores siguen el formato *Problem Details* (RFC 9457), que Spring Boot 3 genera con `ProblemDetail`, más un campo `codigo` estable para que la app muestre el mensaje correcto:

```json
{
  "type": "https://agenda.colegio.bo/errores/hora-limite-superada",
  "title": "Pasó la hora límite para licencias de hoy",
  "status": 422,
  "codigo": "HORA_LIMITE_SUPERADA",
  "detail": "Las licencias para hoy se reciben hasta las 08:30.",
  "instance": "/api/v1/asistencia/licencias",
  "errores": [ ]
}
```

`errores` lista los campos inválidos en los `400`: `[{ "campo": "correo", "mensaje": "Formato inválido" }]`.

| HTTP | `codigo` | Cuándo |
| --- | --- | --- |
| 400 | `VALIDACION` | Faltan datos o tienen formato inválido |
| 401 | `NO_AUTENTICADO` | Sin token, token vencido o inválido |
| 401 | `SESION_CERRADA` | La sesión del token fue cerrada (logout, desde otro dispositivo o baja) |
| 403 | `SIN_PERMISO` | El rol o el alcance no lo permiten |
| 404 | `NO_ENCONTRADO` | El recurso no existe o no es visible para el usuario |
| 409 | `CONFLICTO` | Choca con el estado actual; cada endpoint indica su código específico |
| 413 | `ARCHIVO_DEMASIADO_GRANDE` | El archivo supera el límite |
| 415 | `TIPO_ARCHIVO_NO_PERMITIDO` | El tipo de archivo no está permitido |
| 422 | `REGLA_DE_NEGOCIO` | Datos válidos que una regla rechaza; cada endpoint indica su código específico |
| 429 | `DEMASIADOS_PEDIDOS` | Se superó el límite de pedidos (con `Retry-After`) |
| 500 | `ERROR_INTERNO` | Error no previsto; el detalle queda en los registros, nunca en la respuesta |

### Archivos

- Logo, respaldos de licencias, imágenes de comunicados, planillas y PDF se guardan en el almacenamiento de archivos (MinIO, en el servidor), no en la base.
- La API nunca devuelve la URL interna del almacenamiento: devuelve una **URL firmada** temporal para descargar (*propuesta:* 15 minutos).

### Auditoría, idempotencia y límites

- Toda escritura de negocio queda en `auditoria` con usuario, IP y valores antes y después.
- **Listas sin conexión (CU-19, 4b):** la app genera el `id` (uuid) de la lista. Si reenvía la misma lista al reconectar, la API responde con la ya guardada en lugar de duplicarla.
- *Propuesta:* límite de pedidos por IP en `/auth/*` (por ejemplo, 20 por minuto), además del bloqueo de IP por intentos fallidos de CU-01.

### Lo que no tiene endpoint

CU-27, CU-28 y CU-37 (envío de avisos) los ejecuta el worker al recibir eventos del outbox. No tienen endpoint: la app solo consulta los avisos ya creados (CU-29).

---

## Índice

| Módulo | Endpoints | CU | Fase |
| --- | --- | --- | --- |
| [`identidad`](#módulo-identidad) | Autenticación, sesiones, cuenta propia, usuarios internos, bajas, monitoreo | CU-01 a CU-06, CU-40, CU-41, CU-44 | 1, 2 y futura |
| [`configuracion`](#módulo-configuracion) | Datos y parámetros del colegio, enlace externo | CU-15 a CU-17 | 1 |
| [`academico`](#módulo-academico) | Gestiones, estructura, horario, alumnos, tutores, importación | CU-07 a CU-14 | 1 |
| [`asistencia`](#módulo-asistencia) | Listas, faltantes, correcciones, histórico, licencias | CU-18 a CU-21, CU-39 | 1 |
| [`tareas`](#módulo-tareas) | Tareas no hechas | CU-22, CU-23 | 1 |
| [`kardex`](#módulo-kardex) | Consulta y PDF | CU-24, CU-25 | 1 |
| [`notificaciones`](#módulo-notificaciones) | Dispositivos y avisos | CU-26, CU-29 | 1 |
| [`observaciones`](#módulo-observaciones-fase-2) | Llamadas de atención y felicitaciones | CU-42, CU-43 | 2 |
| [`comunicados`](#módulo-comunicados-fase-2) | Redacción, imágenes, lectura y confirmación | CU-30 a CU-32 | 2 |
| [`reuniones`](#módulo-reuniones-fase-2) | Entrevistas y solicitudes de reunión | CU-33 a CU-36 | 2 |
| [Vista general](#vista-general-fase-2) | Indicadores de solo lectura | CU-38 | 2 |

### Resumen de endpoints

| Método | Ruta | CU | Rol | Fase |
| --- | --- | --- | --- | --- |
| `POST` | `/auth/login` | CU-01, CU-06 | Público | 1 |
| `POST` | `/auth/renovar` | CU-01 | Público (con token de renovación) | 1 |
| `POST` | `/auth/logout` | CU-02 | Todos | 1 |
| `POST` | `/auth/recuperacion` | CU-03 | Público | 1 |
| `POST` | `/auth/recuperacion/confirmar` | CU-03 | Público | 1 |
| `POST` | `/auth/activacion` | CU-06 | Padre (token de activación) | 1 |
| `GET` | `/mi/perfil` | CU-01 | Todos | 1 |
| `PUT` | `/mi/clave` | CU-04 | Todos | 1 |
| `GET` | `/mi/sesiones` | CU-02 | Todos | 1 |
| `DELETE` | `/mi/sesiones/{id}` | CU-02 | Todos | 1 |
| `GET` | `/usuarios` | CU-05 | Administrativo | 1 |
| `POST` | `/usuarios` | CU-05 | Administrativo | 1 |
| `GET` | `/usuarios/{id}` | CU-05 | Administrativo | 1 |
| `PUT` | `/usuarios/{id}` | CU-05 | Administrativo | 1 |
| `POST` | `/usuarios/{id}/desactivar` | CU-05 | Administrativo | 1 |
| `POST` | `/usuarios/{id}/activar` | CU-05 | Administrativo | 1 |
| `POST` | `/usuarios/{id}/restablecer-clave` | CU-05 | Administrativo | 1 |
| `POST` | `/mi/solicitud-baja` | CU-40 | Padre | 2 |
| `GET` | `/mi/solicitud-baja` | CU-40 | Padre | 2 |
| `POST` | `/mi/solicitud-baja/cancelar` | CU-40 | Padre | 2 |
| `GET` | `/solicitudes-baja` | CU-41 | Administrativo | 2 |
| `GET` | `/solicitudes-baja/{id}` | CU-41 | Administrativo | 2 |
| `POST` | `/solicitudes-baja/{id}/aprobar` | CU-41 | Administrativo | 2 |
| `POST` | `/solicitudes-baja/{id}/rechazar` | CU-41 | Administrativo | 2 |
| `GET` | `/monitoreo/resumen` | CU-44 | Administrativo (*propuesta*) | Futura |
| `GET` | `/monitoreo/sesiones` | CU-44 | Administrativo (*propuesta*) | Futura |
| `GET` | `/monitoreo/intentos` | CU-44 | Administrativo (*propuesta*) | Futura |
| `POST` | `/monitoreo/sesiones/{id}/cerrar` | CU-44 | Administrativo (*propuesta*) | Futura |
| `GET` | `/monitoreo/exportar` | CU-44 | Administrativo (*propuesta*) | Futura |
| `GET` | `/colegio` | CU-15 | Todos | 1 |
| `PUT` | `/colegio` | CU-15 | Administrativo | 1 |
| `PUT` | `/colegio/logo` | CU-15 | Administrativo | 1 |
| `GET` | `/enlace-externo` | CU-17 | Todos | 1 |
| `PUT` | `/enlace-externo` | CU-16 | Administrativo | 1 |
| `DELETE` | `/enlace-externo` | CU-16 | Administrativo | 1 |
| `GET` | `/gestiones` | CU-07 | Administrativo | 1 |
| `POST` | `/gestiones` | CU-07 | Administrativo | 1 |
| `GET` | `/gestiones/{id}` | CU-07 | Administrativo, Dirección | 1 |
| `PUT` | `/gestiones/{id}` | CU-07 | Administrativo | 1 |
| `PUT` | `/gestiones/{id}/periodos` | CU-07 | Administrativo | 1 |
| `POST` | `/gestiones/{id}/activar` | CU-07 | Administrativo | 1 |
| `POST` | `/gestiones/{id}/cerrar` | CU-07 | Administrativo | 1 |
| `GET` | `/niveles` | CU-08 | Todos los internos | 1 |
| `POST` | `/niveles` | CU-08 | Administrativo | 1 |
| `PUT` | `/niveles/{id}` | CU-08 | Administrativo | 1 |
| `POST` | `/niveles/{id}/cursos` | CU-08 | Administrativo | 1 |
| `PUT` | `/cursos/{id}` | CU-08 | Administrativo | 1 |
| `GET` | `/paralelos` | CU-08 | Todos los internos | 1 |
| `POST` | `/cursos/{id}/paralelos` | CU-08 | Administrativo | 1 |
| `PUT` | `/paralelos/{id}` | CU-08 | Administrativo | 1 |
| `DELETE` | `/paralelos/{id}` | CU-08 | Administrativo | 1 |
| `GET` | `/paralelos/{id}/alumnos` | CU-19, CU-22, CU-39, CU-42 | Profesor, Regente, Administrativo, Dirección | 1 |
| `GET` | `/materias` | CU-09 | Todos los internos | 1 |
| `POST` | `/materias` | CU-09 | Administrativo | 1 |
| `PUT` | `/materias/{id}` | CU-09 | Administrativo | 1 |
| `DELETE` | `/materias/{id}` | CU-09 | Administrativo | 1 |
| `GET` | `/asignaciones` | CU-10 | Administrativo | 1 |
| `POST` | `/asignaciones` | CU-10 | Administrativo | 1 |
| `POST` | `/asignaciones/{id}/cerrar` | CU-10 | Administrativo | 1 |
| `GET` | `/mi/asignaciones` | CU-18, CU-22, CU-42 | Profesor | 1 |
| `GET` | `/bloques-horario` | CU-11 | Todos los internos | 1 |
| `PUT` | `/bloques-horario` | CU-11 | Administrativo | 1 |
| `GET` | `/paralelos/{id}/horario` | CU-11 | Todos los internos | 1 |
| `PUT` | `/paralelos/{id}/horario/{dia}/{bloqueId}` | CU-11 | Administrativo | 1 |
| `DELETE` | `/paralelos/{id}/horario/{dia}/{bloqueId}` | CU-11 | Administrativo | 1 |
| `GET` | `/alumnos` | CU-12, CU-24 | Administrativo, Dirección, Regente | 1 |
| `POST` | `/alumnos` | CU-12 | Administrativo | 1 |
| `GET` | `/alumnos/{codigo}` | CU-12 | Administrativo, Dirección, Regente | 1 |
| `PUT` | `/alumnos/{codigo}` | CU-12 | Administrativo | 1 |
| `POST` | `/alumnos/{codigo}/cambio-curso` | CU-12 | Administrativo | 1 |
| `POST` | `/alumnos/{codigo}/baja` | CU-12 | Administrativo | 1 |
| `GET` | `/alumnos/{codigo}/tutores` | CU-13 | Administrativo | 1 |
| `GET` | `/tutores` | CU-13 | Administrativo | 1 |
| `POST` | `/tutores` | CU-13 | Administrativo | 1 |
| `GET` | `/tutores/{id}` | CU-13 | Administrativo | 1 |
| `PUT` | `/tutores/{id}` | CU-13 | Administrativo | 1 |
| `PUT` | `/tutores/{id}/alumnos/{codigo}` | CU-13 | Administrativo | 1 |
| `DELETE` | `/tutores/{id}/alumnos/{codigo}` | CU-13 | Administrativo | 1 |
| `GET` | `/mi/hijos` | CU-06, CU-29 | Padre | 1 |
| `GET` | `/importaciones/plantillas/{tipo}` | CU-14 | Administrativo | 1 |
| `POST` | `/importaciones` | CU-14 | Administrativo | 1 |
| `GET` | `/importaciones` | CU-14 | Administrativo | 1 |
| `GET` | `/importaciones/{id}` | CU-14 | Administrativo | 1 |
| `GET` | `/importaciones/{id}/errores` | CU-14 | Administrativo | 1 |
| `GET` | `/asistencia/mis-listas` | CU-18 | Profesor | 1 |
| `GET` | `/asistencia/precarga` | CU-19, CU-39 | Profesor, Regente | 1 |
| `POST` | `/asistencia/listas` | CU-19, CU-39 | Profesor, Regente | 1 |
| `GET` | `/asistencia/listas/{id}` | CU-19, CU-20, CU-39 | Profesor, Regente | 1 |
| `POST` | `/asistencia/registros/{id}/correcciones` | CU-20 | Profesor, Regente | 1 |
| `GET` | `/asistencia/registros/{id}/historial` | CU-29, CU-39 | Regente, Profesor, Padre | 1 |
| `GET` | `/asistencia/control` | CU-39 | Regente | 1 |
| `GET` | `/asistencia/correcciones` | CU-20 | Regente | 1 |
| `GET` | `/asistencia/licencias` | CU-21 | Regente | 1 |
| `POST` | `/asistencia/licencias` | CU-21 | Regente | 1 |
| `POST` | `/asistencia/licencias/{id}/convertir-faltas` | CU-21 | Regente | 1 |
| `GET` | `/archivos/{id}/url` | CU-20, CU-21, CU-30 | Según el recurso | 1 |
| `POST` | `/tareas-no-hechas` | CU-22 | Profesor | 1 |
| `GET` | `/tareas-no-hechas` | CU-23 | Profesor | 1 |
| `GET` | `/tareas-no-hechas/{id}` | CU-23 | Profesor | 1 |
| `POST` | `/tareas-no-hechas/{id}/alumnos/{codigo}/anular` | CU-23 | Profesor | 1 |
| `GET` | `/kardex/alumnos/{codigo}` | CU-24 | Dirección | 1 |
| `POST` | `/kardex/alumnos/{codigo}/pdf` | CU-25 | Dirección | 1 |
| `GET` | `/kardex/exportaciones/{id}` | CU-25 | Dirección | 1 |
| `POST` | `/mi/dispositivos` | CU-26 | Padre | 1 |
| `DELETE` | `/mi/dispositivos/{id}` | CU-02, CU-26 | Padre | 1 |
| `GET` | `/mi/hijos/{codigo}/avisos` | CU-29 | Padre | 1 |
| `GET` | `/mi/avisos/{id}` | CU-29 | Padre | 1 |
| `POST` | `/mi/avisos/{id}/leido` | CU-29 | Padre | 1 |
| `GET` | `/mi/avisos/no-leidos` | CU-29 | Padre | 1 |
| `POST` | `/observaciones` | CU-42 | Profesor, Regente (*propuesta*) | 2 |
| `GET` | `/observaciones` | CU-43 | Profesor, Regente | 2 |
| `GET` | `/observaciones/{id}` | CU-43 | Profesor, Regente | 2 |
| `POST` | `/observaciones/{id}/alumnos/{codigo}/anular` | CU-43 | Profesor, Regente | 2 |
| `GET` | `/comunicados/destinos-disponibles` | CU-30 | Profesor, Regente, Administrativo | 2 |
| `POST` | `/comunicados` | CU-30 | Profesor, Regente, Administrativo | 2 |
| `GET` | `/comunicados` | CU-30, CU-32 | Emisores, Dirección | 2 |
| `GET` | `/comunicados/{id}` | CU-30, CU-32 | Emisor, Dirección | 2 |
| `PUT` | `/comunicados/{id}` | CU-30 | Emisor | 2 |
| `DELETE` | `/comunicados/{id}` | CU-30 | Emisor | 2 |
| `POST` | `/comunicados/{id}/imagenes` | CU-30 | Emisor | 2 |
| `DELETE` | `/comunicados/{id}/imagenes/{adjuntoId}` | CU-30 | Emisor | 2 |
| `POST` | `/comunicados/{id}/enviar` | CU-30 | Emisor | 2 |
| `GET` | `/comunicados/{id}/lecturas` | CU-32 | Emisor, Dirección | 2 |
| `POST` | `/comunicados/{id}/recordatorio` | CU-32 | Emisor | 2 |
| `GET` | `/mi/comunicados` | CU-31 | Padre | 2 |
| `GET` | `/mi/comunicados/{id}` | CU-31 | Padre | 2 |
| `POST` | `/mi/comunicados/{id}/confirmar` | CU-31 | Padre | 2 |
| `POST` | `/entrevistas` | CU-33 | Profesor | 2 |
| `GET` | `/entrevistas` | CU-33, CU-36 | Profesor | 2 |
| `GET` | `/entrevistas/{id}` | CU-33 a CU-36 | Profesor, Padre | 2 |
| `POST` | `/entrevistas/{id}/proponer` | CU-33, CU-36 | Profesor | 2 |
| `POST` | `/entrevistas/{id}/rechazar` | CU-36 | Profesor | 2 |
| `POST` | `/entrevistas/{id}/confirmar` | CU-34 | Padre | 2 |
| `POST` | `/entrevistas/{id}/pedir-otra-fecha` | CU-34 | Padre | 2 |
| `GET` | `/mi/hijos/{codigo}/profesores` | CU-35 | Padre | 2 |
| `POST` | `/mi/solicitudes-reunion` | CU-35 | Padre | 2 |
| `GET` | `/mi/entrevistas` | CU-34, CU-35 | Padre | 2 |
| `GET` | `/vista-general/resumen` | CU-38 | Dirección | 2 |
| `GET` | `/vista-general/paralelos/{id}` | CU-38 | Dirección | 2 |

---

# Módulo `identidad`

## Autenticación

### `POST /auth/login`

**CU-01, CU-06** · **Rol:** Público · **Fase:** 1

Valida usuario y contraseña, aplica el límite de dispositivos (RN-07), abre una sesión y devuelve los tokens. Cada llamada, exitosa o no, crea una fila en `intento_ingreso` con IP, plataforma y resultado (RN-13). Nunca se guarda la contraseña escrita.

**Cuerpo**

```json
{
  "usuario": "jperez",
  "clave": "********",
  "dispositivo": {
    "plataforma": "ANDROID",
    "descripcion": "Samsung Galaxy A15",
    "sistemaOperativo": "Android 14",
    "versionApp": "1.0.3",
    "idInstalacion": "4f1c2b9e-..."
  },
  "cerrarSesionId": null
}
```

- `usuario` acepta el nombre de usuario o el correo, sin distinguir mayúsculas. En los tutores es el documento de identidad.
- `dispositivo`: en `WEB` solo se envían `plataforma` y `descripcion`; el `User-Agent` lo toma el servidor de la cabecera.
- `cerrarSesionId`: se envía solo al reintentar después de un `409 LIMITE_DISPOSITIVOS`, con la sesión que el usuario eligió cerrar (CU-01, 3a, *propuesta*). Se cierra con `motivo_cierre = 'CERRADA_DESDE_OTRO'` y en la misma transacción se abre la nueva.

**Respuesta `200`**

```json
{
  "tokenAcceso": "eyJhbGciOi...",
  "tokenRenovacion": "b3f9...",
  "expiraEn": "2027-03-15T08:27:40-04:00",
  "sesionId": "8c1d...",
  "usuario": {
    "id": "a7e2...",
    "nombreCompleto": "Juan Pérez",
    "roles": ["PROFESOR"],
    "estado": "ACTIVO"
  },
  "requiereActivacion": false
}
```

Si la cuenta es de un tutor `PENDIENTE_ACTIVACION` (CU-06), responde `200` con `requiereActivacion: true` y un `tokenAcceso` limitado, que solo sirve para `POST /auth/activacion` (*propuesta:* vence a los 15 minutos). No devuelve `tokenRenovacion` ni abre sesión hasta activar.

**Errores**

| HTTP | `codigo` | Cuándo |
| --- | --- | --- |
| 401 | `CREDENCIALES_INVALIDAS` | Usuario inexistente o contraseña incorrecta. El mensaje es el mismo en ambos casos |
| 401 | `CREDENCIAL_INICIAL_VENCIDA` | Tutor con credencial inicial vencida (CU-06, 1a) |
| 403 | `CUENTA_INACTIVA` | Cuenta desactivada o dada de baja (CU-01, 2b). Solo se informa si la contraseña es correcta |
| 409 | `LIMITE_DISPOSITIVOS` | El usuario ya tiene abiertas `max_sesiones_por_usuario` sesiones. Solo se informa si la contraseña es correcta; incluye `sesionesAbiertas` |
| 429 | `IP_BLOQUEADA` | *Propuesta:* 10 intentos fallidos desde la IP en 5 minutos. Incluye `Retry-After` (CU-01, 1b) |

Ejemplo de `409 LIMITE_DISPOSITIVOS`:

```json
{
  "status": 409,
  "codigo": "LIMITE_DISPOSITIVOS",
  "detail": "Ya tienes la sesión abierta en 3 dispositivos.",
  "maximo": 3,
  "sesionesAbiertas": [
    { "id": "8c1d...", "plataforma": "ANDROID", "descripcion": "Samsung Galaxy A15", "ultimoUsoEn": "2027-03-14T19:02:11-04:00" },
    { "id": "1b7f...", "plataforma": "WEB", "descripcion": "Chrome en Windows", "ultimoUsoEn": "2027-03-10T10:40:00-04:00" }
  ]
}
```

### `POST /auth/renovar`

**CU-01** · **Rol:** Público, con token de renovación · **Fase:** 1

Entrega un nuevo token de acceso y un nuevo token de renovación; el anterior deja de servir. Actualiza `sesion.ultimo_uso_en` e `sesion.ip_ultima`, que son la base de "conectados ahora" (RN-13).

**Cuerpo:** `{ "tokenRenovacion": "b3f9..." }`

**Respuesta `200`:** igual que el login, sin `usuario`.

**Errores:** `401 SESION_CERRADA` si la sesión fue cerrada o venció; `401 NO_AUTENTICADO` si el token no existe. *Propuesta:* si llega un token de renovación ya usado, se cierra la sesión entera, porque indica que fue robado.

### `POST /auth/logout`

**CU-02** · **Rol:** Todos · **Fase:** 1

Cierra la sesión del token (`motivo_cierre = 'LOGOUT'`) y libera su lugar en el límite de dispositivos. En padres, `notificaciones` da de baja el dispositivo push registrado en esa sesión (*propuesta*, por `dispositivo.sesion_id`).

**Respuesta:** `204`.

### `POST /auth/recuperacion`

**CU-03** · **Rol:** Público · **Fase:** 1

Envía al correo un enlace de un solo uso, válido 30 minutos.

**Cuerpo:** `{ "correo": "juan.perez@correo.com" }`

**Respuesta:** siempre `202`, exista o no el correo, para no revelar qué correos están registrados. Tiene límite de pedidos por IP y por correo.

### `POST /auth/recuperacion/confirmar`

**CU-03** · **Rol:** Público · **Fase:** 1

Define la contraseña nueva con el token del enlace.

**Cuerpo**

```json
{ "token": "c2a1...", "claveNueva": "********" }
```

**Respuesta:** `204`. *Propuesta:* cierra todas las sesiones abiertas del usuario.

**Errores:** `422 TOKEN_INVALIDO_O_VENCIDO`; `400 VALIDACION` si la contraseña no cumple la política.

### `POST /auth/activacion`

**CU-06** · **Rol:** Padre, con el token limitado del login · **Fase:** 1

El tutor confirma sus datos y define su contraseña. La cuenta pasa a `ACTIVO`, se abre la sesión aplicando el límite de dispositivos y se devuelven los tokens completos.

**Cuerpo**

```json
{
  "correo": "maria.lopez@correo.com",
  "celular": "71234567",
  "claveNueva": "********",
  "dispositivo": { "plataforma": "ANDROID", "descripcion": "Xiaomi Redmi 13", "sistemaOperativo": "Android 14", "versionApp": "1.0.3", "idInstalacion": "..." }
}
```

**Respuesta `200`:** igual que el login, con `requiereActivacion: false`. Después, la app consulta `GET /mi/hijos` y ofrece registrar el celular (`POST /mi/dispositivos`).

**Errores:** `409 CUENTA_YA_ACTIVA`; `409 CORREO_EN_USO`.

## Cuenta propia

### `GET /mi/perfil`

**CU-01** · **Rol:** Todos · **Fase:** 1

Datos del usuario de la sesión: nombre, correo, roles y, en tutores, su celular. La app lo usa al abrir para decidir qué pantallas mostrar.

### `PUT /mi/clave`

**CU-04** · **Rol:** Todos · **Fase:** 1

**Cuerpo:** `{ "claveActual": "********", "claveNueva": "********" }`

**Respuesta:** `204`. *Propuesta:* cierra las demás sesiones del usuario y conserva la actual.

**Errores:** `422 CLAVE_ACTUAL_INCORRECTA`; `422 CLAVE_REPETIDA` si la nueva es igual a la actual.

### `GET /mi/sesiones`

**CU-02** · **Rol:** Todos · **Fase:** 1

Sesiones abiertas del usuario, para ver en qué dispositivos tiene la cuenta abierta.

**Respuesta `200`**

```json
[
  { "id": "8c1d...", "plataforma": "ANDROID", "descripcion": "Samsung Galaxy A15", "abiertaEn": "2027-03-01T07:55:00-04:00", "ultimoUsoEn": "2027-03-15T08:12:40-04:00", "actual": true },
  { "id": "1b7f...", "plataforma": "WEB", "descripcion": "Chrome en Windows", "abiertaEn": "2027-03-10T10:20:00-04:00", "ultimoUsoEn": "2027-03-10T10:40:00-04:00", "actual": false }
]
```

No muestra la IP al usuario; la IP solo aparece en el reporte de CU-44.

### `DELETE /mi/sesiones/{id}`

**CU-02, 1a** · **Rol:** Todos · **Fase:** 1

Cierra una sesión propia de otro dispositivo (`motivo_cierre = 'CERRADA_DESDE_OTRO'`). El token de ese dispositivo deja de servir en su siguiente pedido.

**Respuesta:** `204`. **Errores:** `404 NO_ENCONTRADO` si la sesión no es del usuario.

## Usuarios internos

### `GET /usuarios`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Lista paginada de usuarios internos (profesores, regente, dirección y administrativos). Los tutores se gestionan en `/tutores`.

**Parámetros:** `buscar` (nombre, usuario o correo), `rol`, `activo`, `pagina`, `tamanio`, `orden`.

### `POST /usuarios`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Crea un usuario interno y le envía al correo un enlace para definir su contraseña (`token_recuperacion` de tipo `DEFINIR_CLAVE`).

**Cuerpo**

```json
{
  "nombreCompleto": "Juan Pérez",
  "nombreUsuario": "jperez",
  "correo": "juan.perez@colegio.bo",
  "roles": ["PROFESOR"]
}
```

**Respuesta:** `201` con el usuario y la cabecera `Location`.

**Errores:** `409 USUARIO_DUPLICADO` (nombre de usuario o correo ya existen); `400 VALIDACION` si incluye el rol `PADRE`.

### `GET /usuarios/{id}`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Detalle del usuario, con roles, estado, último ingreso y cantidad de sesiones abiertas.

### `PUT /usuarios/{id}`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Edita nombre, correo y roles. Un cambio de roles vale desde el siguiente inicio de sesión; *propuesta:* quitar un rol cierra las sesiones abiertas del usuario para que el cambio aplique de inmediato.

**Errores:** `409 USUARIO_DUPLICADO`; `422 ULTIMO_ADMINISTRATIVO` si se le quita el rol al único administrativo activo.

### `POST /usuarios/{id}/desactivar`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Marca la cuenta como inactiva y cierra todas sus sesiones. No borra nada.

**Respuesta:** `204`. **Errores:** `422 PROFESOR_CON_ASIGNACIONES` si es un profesor con asignaciones vigentes (*propuesta*: primero se reasignan sus materias, CU-10).

### `POST /usuarios/{id}/activar`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Reactiva una cuenta desactivada. **Respuesta:** `204`.

### `POST /usuarios/{id}/restablecer-clave`

**CU-05** · **Rol:** Administrativo · **Fase:** 1

Envía al correo del usuario un enlace para definir una contraseña nueva. El administrativo nunca ve ni escribe la contraseña. **Respuesta:** `202`.

## Baja de cuenta (fase 2)

### `POST /mi/solicitud-baja`

**CU-40** · **Rol:** Padre · **Fase:** 2

Crea una solicitud de baja `PENDIENTE` (RN-01). La cuenta sigue activa hasta que un administrativo la apruebe.

**Cuerpo:** `{ "motivo": "Mi hijo se cambió de colegio", "clave": "********" }`

**Respuesta:** `201` con la solicitud.

**Errores:** `422 CLAVE_ACTUAL_INCORRECTA`; `409 SOLICITUD_PENDIENTE_EXISTE`.

### `GET /mi/solicitud-baja`

**CU-40** · **Rol:** Padre · **Fase:** 2

La solicitud más reciente del padre y su estado. **Respuesta:** `200`, o `204` si nunca pidió la baja.

### `POST /mi/solicitud-baja/cancelar`

**CU-40** · **Rol:** Padre · **Fase:** 2

Cancela la solicitud pendiente. **Respuesta:** `204`. **Errores:** `409 SOLICITUD_NO_PENDIENTE`.

### `GET /solicitudes-baja`

**CU-41** · **Rol:** Administrativo · **Fase:** 2

Lista paginada de solicitudes. **Parámetros:** `estado` (por defecto `PENDIENTE`), `pagina`, `tamanio`.

### `GET /solicitudes-baja/{id}`

**CU-41** · **Rol:** Administrativo · **Fase:** 2

Detalle con los hijos del tutor y, por cada uno, si tiene otros tutores activos. Así el panel advierte cuando un hijo quedaría sin tutores.

```json
{
  "id": "5e0a...",
  "tutor": { "id": "d41b...", "nombres": "María", "apellidos": "López", "documentoIdentidad": "4567890" },
  "motivo": "Mi hijo se cambió de colegio",
  "estado": "PENDIENTE",
  "solicitadaEn": "2027-05-02T20:15:00-04:00",
  "hijos": [
    { "codigo": 20210457, "nombreCompleto": "Ana López", "paralelo": "3ro de Primaria A", "otrosTutoresActivos": 0 }
  ]
}
```

### `POST /solicitudes-baja/{id}/aprobar`

**CU-41** · **Rol:** Administrativo · **Fase:** 2

En la misma transacción: desactiva la cuenta, cierra sus sesiones (`BAJA_CUENTA`), marca la solicitud `APROBADA` y publica `CuentaDadaDeBaja`, que da de baja sus dispositivos push.

**Cuerpo:** `{ "confirmarHijosSinTutor": true }`, obligatorio en `true` si algún hijo queda sin tutores activos.

**Respuesta:** `204`. **Errores:** `409 SOLICITUD_NO_PENDIENTE`; `422 HIJOS_SIN_TUTOR` si falta la confirmación.

### `POST /solicitudes-baja/{id}/rechazar`

**CU-41** · **Rol:** Administrativo · **Fase:** 2

**Cuerpo:** `{ "motivo": "Primero debe registrarse otro tutor para Ana" }`, obligatorio.

**Respuesta:** `204`. **Errores:** `409 SOLICITUD_NO_PENDIENTE`.

## Monitoreo de sesiones y accesos (fase futura)

Endpoints del reporte de CU-44 (RN-13). Leen `sesion` e `intento_ingreso`, que se llenan desde la fase 1. Cada consulta queda en `auditoria`, porque la IP y el dispositivo son datos personales. El tráfico total de la API (ataques de muchos pedidos por segundo) no está aquí: se mide en los registros de acceso de Nginx.

### `GET /monitoreo/resumen`

**CU-44** · **Rol:** Administrativo (*propuesta*) · **Fase:** Futura

**Parámetros:** `ventanaMinutos` para "conectados ahora" (*propuesta:* 15) y `horasIntentos` (por defecto 24).

**Respuesta `200`**

```json
{
  "generadoEn": "2027-03-15T08:20:00-04:00",
  "conectadosAhora": {
    "total": 312,
    "porRol": { "PADRE": 268, "PROFESOR": 38, "REGENTE": 1, "ADMINISTRATIVO": 3, "DIRECCION": 2 },
    "porPlataforma": { "ANDROID": 295, "WEB": 17 }
  },
  "sesionesAbiertas": {
    "total": 1840,
    "porSistemaOperativo": [ { "valor": "Android 14", "cantidad": 610 } ],
    "porVersionApp": [ { "valor": "1.0.3", "cantidad": 1502 } ]
  },
  "intentos": {
    "total": 2210,
    "porResultado": { "EXITOSO": 2105, "CREDENCIALES_INVALIDAS": 92, "LIMITE_DISPOSITIVOS": 9, "IP_BLOQUEADA": 4 }
  },
  "ipsSospechosas": [
    { "ip": "181.115.20.7", "intentosFallidos": 48, "usuariosDistintos": 31, "ultimoIntentoEn": "2027-03-15T03:12:00-04:00" }
  ]
}
```

`ipsSospechosas` resalta las IP con muchos intentos fallidos o con muchos usuarios distintos probados (CU-44, 2a).

### `GET /monitoreo/sesiones`

**CU-44** · **Rol:** Administrativo (*propuesta*) · **Fase:** Futura

Detalle paginado de sesiones.

**Parámetros:** `desde`, `hasta`, `rol`, `plataforma`, `ip`, `usuarioId`, `soloAbiertas`, `soloConectadas`, `pagina`, `tamanio`.

Cada fila trae usuario, roles al abrir, plataforma, dispositivo, sistema operativo, versión de la app, IP de inicio, IP del último uso, apertura, último uso, cierre y motivo de cierre.

### `GET /monitoreo/intentos`

**CU-44** · **Rol:** Administrativo (*propuesta*) · **Fase:** Futura

Detalle paginado de intentos de ingreso.

**Parámetros:** `desde`, `hasta`, `resultado`, `ip`, `usuarioIngresado`, `pagina`, `tamanio`.

### `POST /monitoreo/sesiones/{id}/cerrar`

**CU-44, 4a** · **Rol:** Administrativo (*propuesta*) · **Fase:** Futura · *Propuesta*

Cierra una sesión sospechosa de cualquier usuario. **Cuerpo:** `{ "motivo": "IP con intentos masivos" }`. **Respuesta:** `204`.

### `GET /monitoreo/exportar`

**CU-44, 4b** · **Rol:** Administrativo (*propuesta*) · **Fase:** Futura · *Propuesta*

Descarga en CSV (`text/csv`) las sesiones o los intentos con los mismos filtros. **Parámetros:** `tipo` (`SESIONES` o `INTENTOS`) más los filtros de cada lista. *Propuesta:* como máximo 31 días por exportación.

---

# Módulo `configuracion`

### `GET /colegio`

**CU-15** · **Rol:** Todos · **Fase:** 1

Nombre, membrete y URL firmada del logo, para el encabezado de la app y del panel. Los administrativos reciben además los parámetros `horaLimiteLicencia` y `maxSesionesPorUsuario`.

### `PUT /colegio`

**CU-15** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo**

```json
{
  "nombre": "Unidad Educativa San Andrés",
  "membrete": "Av. Arce 1234 · La Paz · Tel. 2-2441234",
  "horaLimiteLicencia": "08:30",
  "maxSesionesPorUsuario": 3
}
```

**Respuesta:** `200` con los datos guardados. Los módulos que leen los parámetros los toman de una caché corta, así que el cambio puede tardar unos minutos en aplicarse.

**Errores:** `400 VALIDACION` si `maxSesionesPorUsuario` es menor que 1. Bajar el máximo no cierra sesiones ya abiertas: se aplica en el siguiente inicio de sesión.

### `PUT /colegio/logo`

**CU-15** · **Rol:** Administrativo · **Fase:** 1

`multipart/form-data` con el campo `archivo`: PNG, JPG o SVG de hasta 300 KB.

**Respuesta:** `200` con la URL firmada nueva. **Errores:** `413`, `415`.

### `GET /enlace-externo`

**CU-17** · **Rol:** Todos · **Fase:** 1

**Respuesta:** `200` con `{ "url": "https://...", "texto": "Plataforma de notas" }`, o `204` si no hay un enlace activo.

### `PUT /enlace-externo`

**CU-16** · **Rol:** Administrativo · **Fase:** 1

Crea o reemplaza el único enlace activo. **Cuerpo:** `{ "url": "https://...", "texto": "Plataforma de notas" }`.

**Errores:** `400 VALIDACION` si la URL no empieza con `https://` o el texto supera 80 caracteres.

### `DELETE /enlace-externo`

**CU-16** · **Rol:** Administrativo · **Fase:** 1

Marca el enlace como inactivo; la app deja de mostrarlo. **Respuesta:** `204`.

---

# Módulo `academico`

## Gestión y periodos

### `GET /gestiones`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Gestiones con su estado, la vigente primero.

### `POST /gestiones`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Crea una gestión en `BORRADOR`.

**Cuerpo:** `{ "anio": 2027, "fechaInicio": "2027-02-01", "fechaFin": "2027-12-03" }`

**Errores:** `409 GESTION_DUPLICADA` si ya existe ese año.

### `GET /gestiones/{id}`

**CU-07** · **Rol:** Administrativo, Dirección · **Fase:** 1

Gestión con sus periodos. Dirección la usa para los filtros del kardex.

### `PUT /gestiones/{id}`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Edita las fechas de una gestión en `BORRADOR` o `VIGENTE`. **Errores:** `422 PERIODOS_FUERA_DE_GESTION` si un periodo queda afuera.

### `PUT /gestiones/{id}/periodos`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Reemplaza la lista completa de periodos.

**Cuerpo**

```json
[
  { "nombre": "Primer trimestre", "orden": 1, "fechaInicio": "2027-02-01", "fechaFin": "2027-05-07" },
  { "nombre": "Segundo trimestre", "orden": 2, "fechaInicio": "2027-05-10", "fechaFin": "2027-08-27" },
  { "nombre": "Tercer trimestre", "orden": 3, "fechaInicio": "2027-08-30", "fechaFin": "2027-12-03" }
]
```

**Errores:** `422 PERIODOS_SUPERPUESTOS`; `422 PERIODOS_FUERA_DE_GESTION`.

### `POST /gestiones/{id}/activar`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Pasa la gestión a `VIGENTE`. **Errores:** `409 GESTION_VIGENTE_EXISTE` (CU-07, 4a); `422 SIN_PERIODOS`.

### `POST /gestiones/{id}/cerrar`

**CU-07** · **Rol:** Administrativo · **Fase:** 1

Pasa la gestión a `CERRADA`. Sus datos quedan de solo lectura. **Respuesta:** `204`.

## Niveles, cursos y paralelos

### `GET /niveles`

**CU-08** · **Rol:** Todos los internos · **Fase:** 1

Árbol de niveles con sus cursos y, si se pide `gestionId`, los paralelos de esa gestión.

### `POST /niveles` · `PUT /niveles/{id}`

**CU-08** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo:** `{ "nombre": "Secundaria", "orden": 3 }`. **Errores:** `409 NOMBRE_DUPLICADO`.

### `POST /niveles/{id}/cursos` · `PUT /cursos/{id}`

**CU-08** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo:** `{ "nombre": "1ro de Secundaria", "orden": 1 }`. **Errores:** `409 NOMBRE_DUPLICADO` dentro del nivel.

### `GET /paralelos`

**CU-08** · **Rol:** Todos los internos · **Fase:** 1

**Parámetros:** `gestionId` (por defecto la vigente), `nivelId`, `cursoId`. Cada paralelo trae la cantidad de alumnos matriculados.

### `POST /cursos/{id}/paralelos` · `PUT /paralelos/{id}`

**CU-08** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo:** `{ "nombre": "A", "gestionId": "..." }`. **Errores:** `409 NOMBRE_DUPLICADO` en el curso y la gestión.

### `DELETE /paralelos/{id}`

**CU-08** · **Rol:** Administrativo · **Fase:** 1

**Respuesta:** `204`. **Errores:** `409 PARALELO_CON_ALUMNOS` si tiene matrículas abiertas.

### `GET /paralelos/{id}/alumnos`

**CU-19, CU-22, CU-39, CU-42** · **Rol:** Profesor (solo sus paralelos), Regente, Administrativo, Dirección · **Fase:** 1

Alumnos con matrícula abierta en el paralelo, ordenados por apellido: `codigo`, `nombres`, `apellidos`. Lo usa la app al registrar tareas y observaciones. Para pasar lista se usa `GET /asistencia/precarga`, que además trae las licencias.

## Materias

### `GET /materias`

**CU-09** · **Rol:** Todos los internos · **Fase:** 1

**Parámetros:** `nivelId`, `activa`.

### `POST /materias` · `PUT /materias/{id}`

**CU-09** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo:** `{ "nivelId": "...", "nombre": "Matemática" }`. **Errores:** `409 NOMBRE_DUPLICADO` en el nivel.

### `DELETE /materias/{id}`

**CU-09** · **Rol:** Administrativo · **Fase:** 1

Si la materia no tiene registros, se elimina (`204`). Si tiene, no se borra: queda inactiva y responde `200` con `{ "activa": false }`.

## Asignación docente

### `GET /asignaciones`

**CU-10** · **Rol:** Administrativo · **Fase:** 1

**Parámetros:** `paraleloId`, `profesorId`, `materiaId`, `vigentes` (por defecto `true`).

### `POST /asignaciones`

**CU-10** · **Rol:** Administrativo · **Fase:** 1

Asigna un profesor a un paralelo y materia. Si ya había otro vigente, cierra su asignación con `fechaHasta = fechaDesde - 1` en la misma transacción.

**Cuerpo:** `{ "paraleloId": "...", "materiaId": "...", "profesorId": "...", "fechaDesde": "2027-03-01" }`

**Errores:** `422 NO_ES_PROFESOR`; `409 CHOQUE_HORARIO` si el profesor ya tiene otra clase en alguno de los bloques de esa materia.

### `POST /asignaciones/{id}/cerrar`

**CU-10** · **Rol:** Administrativo · **Fase:** 1

Cierra una asignación sin reemplazo. **Cuerpo:** `{ "fechaHasta": "2027-06-30" }`.

### `GET /mi/asignaciones`

**CU-18, CU-22, CU-42** · **Rol:** Profesor · **Fase:** 1

Paralelos y materias vigentes del profesor. La app los usa para elegir dónde registrar tareas y observaciones.

## Horario

### `GET /bloques-horario` · `PUT /bloques-horario`

**CU-11** · **Rol:** Lectura: todos los internos; escritura: Administrativo · **Fase:** 1

`PUT` reemplaza la lista de bloques:

```json
[
  { "orden": 1, "horaInicio": "07:45", "horaFin": "08:30" },
  { "orden": 2, "horaInicio": "08:30", "horaFin": "09:15" }
]
```

**Errores:** `422 BLOQUES_SUPERPUESTOS`; `409 BLOQUE_EN_USO` si se quita un bloque con clases.

### `GET /paralelos/{id}/horario`

**CU-11** · **Rol:** Todos los internos · **Fase:** 1

Grilla de días por bloques, con la materia y el profesor de la asignación vigente.

### `PUT /paralelos/{id}/horario/{dia}/{bloqueId}`

**CU-11** · **Rol:** Administrativo · **Fase:** 1

Asigna una materia a la celda (`dia` de 1, lunes, a 5, viernes). **Cuerpo:** `{ "materiaId": "..." }`.

**Errores:** `409 CHOQUE_HORARIO` si el profesor de esa materia ya tiene clase en ese día y bloque en otro paralelo; `422 MATERIA_SIN_PROFESOR` (*propuesta:* se permite, pero se advierte).

### `DELETE /paralelos/{id}/horario/{dia}/{bloqueId}`

**CU-11** · **Rol:** Administrativo · **Fase:** 1

Vacía la celda. Las listas ya tomadas conservan su copia del horario. **Respuesta:** `204`.

## Alumnos

### `GET /alumnos`

**CU-12, CU-24** · **Rol:** Administrativo, Dirección, Regente · **Fase:** 1

Lista paginada.

**Parámetros:** `buscar` (apellidos o nombres), `codigo` (igualdad exacta), `paraleloId`, `estado`, `pagina`, `tamanio`.

### `POST /alumnos`

**CU-12** · **Rol:** Administrativo · **Fase:** 1

Alta de un alumno con el código del colegio y su matrícula inicial.

**Cuerpo**

```json
{
  "codigo": 20210457,
  "nombres": "Ana",
  "apellidos": "López Mamani",
  "documentoIdentidad": null,
  "fechaNacimiento": null,
  "paraleloId": "...",
  "fechaDesde": "2027-02-01"
}
```

**Respuesta:** `201` con `Location: /api/v1/alumnos/20210457`. Publica `AlumnoActualizado`.

**Errores:** `409 CODIGO_ALUMNO_DUPLICADO` (CU-12, 2c); `400 VALIDACION` si el código no es positivo.

### `GET /alumnos/{codigo}`

**CU-12** · **Rol:** Administrativo, Dirección, Regente · **Fase:** 1

Datos del alumno, matrícula actual e historial de cursos.

### `PUT /alumnos/{codigo}`

**CU-12** · **Rol:** Administrativo · **Fase:** 1

Edita nombres, apellidos, documento y fecha de nacimiento. El código no se puede cambiar (RN-09): si se envía un `codigo` distinto al de la ruta, responde `422 CODIGO_NO_EDITABLE`.

### `POST /alumnos/{codigo}/cambio-curso`

**CU-12, 2b** · **Rol:** Administrativo · **Fase:** 1

Cierra la matrícula actual y abre otra desde una fecha.

**Cuerpo:** `{ "paraleloId": "...", "fechaDesde": "2027-04-15", "motivo": "Cambio de turno" }`

**Errores:** `422 FECHA_ANTERIOR_A_MATRICULA`; `409 MISMO_PARALELO`.

### `POST /alumnos/{codigo}/baja`

**CU-12** · **Rol:** Administrativo · **Fase:** 1

**Cuerpo:** `{ "fecha": "2027-06-30", "motivo": "Cambio de colegio" }`. Cierra la matrícula y marca al alumno `BAJA`; no borra nada.

### `GET /alumnos/{codigo}/tutores`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Tutores vinculados, con parentesco y estado de su cuenta.

## Tutores

### `GET /tutores`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Tabla paginada (RN-06). Nunca devuelve la tabla completa.

**Parámetros:** `pagina` (por defecto 0), `tamanio` (*propuesta:* 20), `buscar` (documento, nombres o apellidos), `codigoAlumno`, `estadoCuenta` (`PENDIENTE_ACTIVACION`, `ACTIVO`, `INACTIVO`), `orden` (por defecto `apellidos,asc`).

**Respuesta `200`**

```json
{
  "contenido": [
    {
      "id": "d41b...",
      "documentoIdentidad": "4567890",
      "nombres": "María",
      "apellidos": "López",
      "celular": "71234567",
      "estadoCuenta": "ACTIVO",
      "hijos": [ { "codigo": 20210457, "nombreCompleto": "Ana López Mamani", "parentesco": "MADRE" } ]
    }
  ],
  "pagina": 0,
  "tamanio": 20,
  "total": 412,
  "totalPaginas": 21
}
```

### `POST /tutores`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Crea el tutor y su cuenta `PENDIENTE_ACTIVACION`, y lo vincula con uno o más alumnos por su código.

**Cuerpo**

```json
{
  "documentoIdentidad": "4567890",
  "nombres": "María",
  "apellidos": "López",
  "correo": "maria.lopez@correo.com",
  "celular": "71234567",
  "hijos": [ { "codigo": 20210457, "parentesco": "MADRE" } ]
}
```

**Respuesta:** `201` con el tutor y la credencial inicial para entregar al tutor (se muestra una sola vez). Publica `TutorVinculado` por cada hijo.

**Errores:** `409 TUTOR_DUPLICADO` con el `id` del existente, para vincularlo en lugar de crearlo; `422 CODIGO_ALUMNO_INEXISTENTE` (CU-13, 3b).

### `GET /tutores/{id}` · `PUT /tutores/{id}`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Detalle y edición de nombres, correo y celular. El documento no se edita.

### `PUT /tutores/{id}/alumnos/{codigo}`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Crea o actualiza el vínculo con un alumno (RN-08). **Cuerpo:** `{ "parentesco": "MADRE" }`.

**Respuesta:** `201` si es nuevo (publica `TutorVinculado`) o `200` si cambió el parentesco. **Errores:** `404 CODIGO_ALUMNO_INEXISTENTE`.

### `DELETE /tutores/{id}/alumnos/{codigo}`

**CU-13** · **Rol:** Administrativo · **Fase:** 1

Quita el vínculo. Desde ese momento el tutor deja de recibir avisos de ese alumno. **Respuesta:** `204`.

### `GET /mi/hijos`

**CU-06, CU-29** · **Rol:** Padre · **Fase:** 1

Hijos vinculados al tutor, con curso actual y cantidad de avisos no leídos.

```json
[
  { "codigo": 20210457, "nombres": "Ana", "apellidos": "López Mamani", "paralelo": "3ro de Primaria A", "avisosNoLeidos": 2 }
]
```

## Importación desde Excel

### `GET /importaciones/plantillas/{tipo}`

**CU-14** · **Rol:** Administrativo · **Fase:** 1

Descarga la plantilla vacía (`.xlsx`). `tipo`: `ESTRUCTURA`, `HORARIO`, `ALUMNOS` o `TUTORES`.

### `POST /importaciones`

**CU-14** · **Rol:** Administrativo · **Fase:** 1

`multipart/form-data` con `tipo` y `archivo`. Valida el formato, guarda el archivo y encola el procesamiento en el worker.

**Respuesta `202`:** `{ "id": "...", "estado": "EN_PROCESO" }` con `Location: /api/v1/importaciones/{id}`.

**Errores:** `415` si no es `.xlsx`; `422 FORMATO_INVALIDO` si faltan columnas; `409 IMPORTACION_EN_CURSO` si hay otra del mismo tipo en proceso (*propuesta*).

La planilla de tutores lleva una fila por hijo, con el código del estudiante y el parentesco. Conviene importar primero los alumnos (CU-14, 3b).

### `GET /importaciones`

**CU-14** · **Rol:** Administrativo · **Fase:** 1

Historial paginado de importaciones.

### `GET /importaciones/{id}`

**CU-14** · **Rol:** Administrativo · **Fase:** 1

Estado y resumen. El panel lo consulta cada pocos segundos mientras está `EN_PROCESO`.

```json
{ "id": "...", "tipo": "TUTORES", "estado": "TERMINADA", "filasNuevas": 380, "filasActualizadas": 25, "filasError": 7 }
```

### `GET /importaciones/{id}/errores`

**CU-14** · **Rol:** Administrativo · **Fase:** 1

Filas con error y su motivo, paginadas: `[{ "fila": 14, "motivo": "El código de estudiante 20219999 no existe" }]`.

---

# Módulo `asistencia`

Marcas: `P` presente, `F` falta, `A` atraso, `L` licencia. Las listas `MATERIA` las toma el profesor (RN-02) y las listas `CONTROL_REGENCIA` la regente (RN-03).

### `GET /asistencia/mis-listas`

**CU-18** · **Rol:** Profesor · **Fase:** 1

Bloques del día del profesor según el horario y sus asignaciones.

**Parámetros:** `fecha` (por defecto hoy).

```json
[
  { "horarioClaseId": "...", "bloque": { "orden": 1, "horaInicio": "07:45", "horaFin": "08:30" }, "paralelo": "3ro de Primaria A", "materia": "Matemática", "estado": "TOMADA", "listaId": "..." },
  { "horarioClaseId": "...", "bloque": { "orden": 2, "horaInicio": "08:30", "horaFin": "09:15" }, "paralelo": "4to de Primaria B", "materia": "Matemática", "estado": "PENDIENTE", "listaId": null }
]
```

### `GET /asistencia/precarga`

**CU-19, CU-39** · **Rol:** Profesor, Regente · **Fase:** 1

Alumnos para pasar lista: todos en `P` y en `L` los que tienen licencia ese día. Si la lista ya fue tomada, responde `409 LISTA_YA_TOMADA` con su `listaId`, para abrirla y corregir.

**Parámetros**
- Lista de materia: `tipo=MATERIA`, `horarioClaseId`, `fecha`.
- Lista de faltantes: `tipo=CONTROL_REGENCIA`, `paraleloId`, `fecha`.

```json
{
  "tipo": "MATERIA",
  "fecha": "2027-03-15",
  "paralelo": "3ro de Primaria A",
  "materia": "Matemática",
  "bloque": { "orden": 1, "horaInicio": "07:45", "horaFin": "08:30" },
  "alumnos": [
    { "codigo": 20210457, "nombreCompleto": "López Mamani, Ana", "marca": "P", "licenciaId": null, "faltanteDelDia": true },
    { "codigo": 20210458, "nombreCompleto": "Mamani Quispe, Luis", "marca": "L", "licenciaId": "...", "faltanteDelDia": false }
  ]
}
```

`faltanteDelDia` avisa al profesor que la regente marcó al alumno como faltante. Si lo marca presente, el faltante se corrige solo (CU-39, 3b).

### `POST /asistencia/listas`

**CU-19, CU-39** · **Rol:** Profesor (listas `MATERIA`), Regente (listas `CONTROL_REGENCIA`) · **Fase:** 1

Guarda la lista con un registro por alumno. En la misma transacción publica `FaltaRegistrada`, `AtrasoRegistrado` o `FaltanteRegistrado`. En una lista `MATERIA`, corrige automáticamente los faltantes del día de los alumnos marcados `P` o `A` y publica `AsistenciaCorregida` (CU-39, 3b).

**Cuerpo**

```json
{
  "id": "2b9e6a40-....",
  "tipo": "MATERIA",
  "horarioClaseId": "...",
  "paraleloId": null,
  "fecha": "2027-03-15",
  "origen": "EN_LINEA",
  "tomadaEn": "2027-03-15T07:50:12-04:00",
  "registros": [
    { "alumnoId": 20210457, "marca": "P" },
    { "alumnoId": 20210458, "marca": "L" },
    { "alumnoId": 20210459, "marca": "F" }
  ]
}
```

- `id` lo genera la app, para que una lista enviada sin conexión (`origen = SIN_CONEXION`) no se duplique al reenviarse.
- En `CONTROL_REGENCIA` se envía `paraleloId` en lugar de `horarioClaseId`, y solo se usan `P`, `F` y `L`.

**Respuesta `201`**

```json
{
  "id": "2b9e6a40-....",
  "resumen": { "presentes": 27, "faltas": 1, "atrasos": 0, "licencias": 1 },
  "faltantesCorregidos": [ { "alumnoId": 20210457, "marcaAnterior": "F", "marcaNueva": "P" } ]
}
```

Si ya existe una lista con el mismo `id` y el mismo contenido, responde `200` con la lista guardada.

**Errores**

| HTTP | `codigo` | Cuándo |
| --- | --- | --- |
| 403 | `SIN_PERMISO` | El profesor no tiene asignación vigente para esa clase, o un profesor envía una lista `CONTROL_REGENCIA` |
| 409 | `LISTA_YA_TOMADA` | Otra persona ya tomó la lista de ese bloque (CU-19, 4a; CU-39, 4a). Incluye `listaId` |
| 422 | `ALUMNOS_NO_COINCIDEN` | Falta algún alumno matriculado o sobra uno que no está en el paralelo |
| 422 | `FECHA_FUTURA` | La fecha es posterior a hoy |
| 422 | `MARCA_NO_PERMITIDA` | Marca `A` en una lista `CONTROL_REGENCIA` |

### `GET /asistencia/listas/{id}`

**CU-19, CU-20, CU-39** · **Rol:** Profesor (sus listas), Regente · **Fase:** 1

Lista tomada con sus registros. Cada registro trae `id`, alumno, marca vigente, marca original y si fue corregido.

### `POST /asistencia/registros/{id}/correcciones`

**CU-20** · **Rol:** Profesor (registros de sus listas), Regente (listas de control y, *propuesta*, cualquiera pasado el plazo del profesor) · **Fase:** 1

Cambia la marca vigente sin borrar la original y publica `AsistenciaCorregida`. Con una licencia recibida por otro medio (RN-05), el profesor cambia `F` a `L` e indica cómo la recibió.

`multipart/form-data`, con la parte `datos` en JSON y la parte opcional `respaldo` (foto o captura, JPG, PNG o PDF):

```json
{
  "marcaNueva": "L",
  "motivo": "La mamá avisó por WhatsApp que estaba enfermo",
  "medioLicencia": "WHATSAPP"
}
```

`medioLicencia` (`PRESENCIAL`, `TELEFONO`, `WHATSAPP`) solo se envía al cambiar `F` a `L`.

**Respuesta `201`:** la corrección, con el registro actualizado.

**Errores:** `422 MISMA_MARCA`; `422 PLAZO_CORRECCION_VENCIDO` (*propuesta:* el profesor solo corrige el mismo día); `403 SIN_PERMISO`.

### `GET /asistencia/registros/{id}/historial`

**CU-39, 6a · CU-29** · **Rol:** Regente, Profesor (sus listas), Padre (solo registros de sus hijos) · **Fase:** 1

Histórico del registro: la marca original y sus correcciones en orden. Así la app muestra cómo cambió el estado general del día cuando un faltante se corrigió solo.

```json
{
  "registroId": "...",
  "alumno": { "codigo": 20210457, "nombreCompleto": "Ana López Mamani" },
  "fecha": "2027-03-15",
  "tipoLista": "CONTROL_REGENCIA",
  "marcaVigente": "P",
  "historial": [
    { "marca": "F", "en": "2027-03-15T07:58:00-04:00", "por": "Regente: Rosa Choque", "tipo": "ORIGINAL" },
    { "marca": "P", "en": "2027-03-15T08:41:00-04:00", "por": "Sistema", "tipo": "AUTOMATICA_POR_PRESENCIA", "motivo": "Presente en Matemática, 08:30, registrado por Juan Pérez" }
  ]
}
```

Al padre no se le muestran el respaldo ni el nombre de quien corrigió (*propuesta*): ve la marca, la hora y el motivo.

### `GET /asistencia/control`

**CU-39** · **Rol:** Regente · **Fase:** 1

Tablero del día de la regente: paralelos con la lista de faltantes pendiente o tomada y, por cada faltante, si sigue en `F` o ya fue corregido.

**Parámetros:** `fecha` (por defecto hoy), `nivelId`.

```json
{
  "fecha": "2027-03-15",
  "paralelos": [
    {
      "paraleloId": "...",
      "nombre": "3ro de Primaria A",
      "estado": "TOMADA",
      "listaId": "...",
      "faltantes": [
        { "registroId": "...", "codigo": 20210457, "nombreCompleto": "Ana López Mamani", "marcaVigente": "P", "corregido": true }
      ]
    },
    { "paraleloId": "...", "nombre": "3ro de Primaria B", "estado": "PENDIENTE", "listaId": null, "faltantes": [] }
  ]
}
```

### `GET /asistencia/correcciones`

**CU-20** · **Rol:** Regente · **Fase:** 1

Correcciones del periodo, para revisar las licencias que los profesores recibieron por otro medio.

**Parámetros:** `desde`, `hasta`, `paraleloId`, `conMedioLicencia=true` (filtra `medio_licencia IS NOT NULL`), `tipo` (`MANUAL`, `AUTOMATICA_POR_PRESENCIA`), `pagina`, `tamanio`.

### `GET /asistencia/licencias`

**CU-21** · **Rol:** Regente · **Fase:** 1

Licencias paginadas. **Parámetros:** `fecha` (vigentes ese día), `alumnoId`, `medioRecepcion`, `pagina`, `tamanio`.

### `POST /asistencia/licencias`

**CU-21** · **Rol:** Regente · **Fase:** 1

Registra una licencia recibida en persona, por teléfono o por WhatsApp (nunca desde la app del padre). Las listas de esas fechas precargan `L`.

`multipart/form-data`, con la parte `datos` y la parte opcional `respaldo`:

```json
{
  "alumnoId": 20210457,
  "fechaDesde": "2027-03-15",
  "fechaHasta": "2027-03-16",
  "motivo": "Cita médica",
  "medioRecepcion": "TELEFONO"
}
```

**Respuesta `201`**

```json
{
  "id": "...",
  "faltasConvertibles": [
    { "registroId": "...", "fecha": "2027-03-15", "materia": "Matemática", "bloque": 1 }
  ]
}
```

`faltasConvertibles` lista las faltas ya registradas en esas fechas, para ofrecer convertirlas a licencia (CU-21, 4a).

**Errores**

| HTTP | `codigo` | Cuándo |
| --- | --- | --- |
| 422 | `HORA_LIMITE_SUPERADA` | La licencia incluye hoy y ya pasó `horaLimiteLicencia` (RN-04). El detalle sugiere registrarla desde mañana o que el profesor corrija con CU-20 |
| 422 | `FECHAS_INVALIDAS` | `fechaHasta` es anterior a `fechaDesde` |
| 409 | `LICENCIA_SUPERPUESTA` | *Propuesta:* el alumno ya tiene una licencia en esas fechas |
| 404 | `NO_ENCONTRADO` | El alumno no existe o está de baja |

Las licencias que empiezan en días futuros no tienen hora límite.

### `POST /asistencia/licencias/{id}/convertir-faltas`

**CU-21, 4a** · **Rol:** Regente · **Fase:** 1

Cambia a `L` las faltas elegidas, con una corrección por registro ligada a la licencia (`licencia_id`), y publica `AsistenciaCorregida`.

**Cuerpo:** `{ "registroIds": ["...", "..."] }`. **Respuesta:** `200` con las correcciones creadas.

### `GET /archivos/{id}/url`

**CU-20, CU-21, CU-30** · **Rol:** Según el recurso dueño del archivo · **Fase:** 1

Devuelve una URL firmada temporal para ver un respaldo o una imagen. El servicio verifica que el usuario pueda ver el recurso al que pertenece el archivo.

**Respuesta `200`:** `{ "url": "https://...", "expiraEn": "..." }`.

---

# Módulo `tareas`

### `POST /tareas-no-hechas`

**CU-22** · **Rol:** Profesor · **Fase:** 1

Registra una tarea no hecha y los alumnos que no la entregaron. Publica `TareaNoHechaRegistrada` por alumno.

**Cuerpo**

```json
{
  "paraleloId": "...",
  "materiaId": "...",
  "fecha": "2027-03-15",
  "descripcion": "Ejercicios 1 al 10 de la página 45",
  "alumnoIds": [20210457, 20210459]
}
```

**Errores:** `403 SIN_PERMISO` sin asignación vigente; `422 FECHA_FUTURA`; `422 SIN_ALUMNOS`; `422 ALUMNO_FUERA_DEL_PARALELO`.

### `GET /tareas-no-hechas`

**CU-23** · **Rol:** Profesor · **Fase:** 1

Tareas registradas por el profesor, paginadas. **Parámetros:** `desde`, `hasta`, `paraleloId`, `materiaId`.

### `GET /tareas-no-hechas/{id}`

**CU-23** · **Rol:** Profesor (quien la registró) · **Fase:** 1

Detalle con los alumnos marcados y si alguno fue anulado.

### `POST /tareas-no-hechas/{id}/alumnos/{codigo}/anular`

**CU-23** · **Rol:** Profesor (quien la registró) · **Fase:** 1

Anula la marca de un alumno registrada por error. No la borra.

**Cuerpo:** `{ "motivo": "Sí entregó la tarea" }`. **Respuesta:** `204`. *Propuesta:* publica `TareaNoHechaAnulada`.

**Errores:** `409 YA_ANULADA`; `403 SIN_PERMISO` si no la registró él.

---

# Módulo `kardex`

### `GET /kardex/alumnos/{codigo}`

**CU-24** · **Rol:** Dirección · **Fase:** 1

Totales y detalle del kardex, con filtros.

**Parámetros:** `periodoId` o `desde` y `hasta`, `tipo` (uno o varios), `materiaId`, `incluirAnuladas` (por defecto `true`), `pagina`, `tamanio`.

```json
{
  "alumno": { "codigo": 20210457, "nombreCompleto": "Ana López Mamani", "paralelo": "3ro de Primaria A" },
  "totales": { "FALTA": 3, "ATRASO": 2, "LICENCIA": 1, "FALTANTE_DIA": 2, "TAREA_NO_HECHA": 4, "LLAMADA_ATENCION": 0 },
  "felicitaciones": 1,
  "detalle": {
    "contenido": [
      {
        "fecha": "2027-03-15",
        "tipoOriginal": "FALTANTE_DIA",
        "tipoActual": "PRESENTE",
        "estado": "CORREGIDA",
        "materia": null,
        "registradaPor": "Rosa Choque",
        "cambios": [ { "tipoNuevo": "PRESENTE", "motivo": "Presente en Matemática, 08:30", "realizadoPor": "Sistema", "realizadoEn": "2027-03-15T08:41:00-04:00" } ]
      }
    ],
    "pagina": 0, "tamanio": 20, "total": 13, "totalPaginas": 1
  }
}
```

Los totales no cuentan las incidencias anuladas ni las corregidas a presente; las felicitaciones van aparte y no suman (ver reglas del módulo `kardex` en el [Modelo de datos](Modelo%20de%20datos.md#módulo-kardex)).

### `POST /kardex/alumnos/{codigo}/pdf`

**CU-25** · **Rol:** Dirección · **Fase:** 1

Encola la generación del PDF en el worker con los mismos filtros de la consulta. Queda en `auditoria` quién lo exportó.

**Cuerpo:** los filtros del `GET` (`periodoId`, `tipo`, `materiaId`).

**Respuesta `202`:** `{ "id": "...", "estado": "EN_PROCESO" }` con `Location: /api/v1/kardex/exportaciones/{id}`.

### `GET /kardex/exportaciones/{id}`

**CU-25** · **Rol:** Dirección (quien la pidió) · **Fase:** 1

Estado de la exportación: `EN_PROCESO`, `LISTA` (con `urlDescarga` firmada), `FALLIDA` (CU-25, 3a; se reintenta con otro `POST`) o `VENCIDA` (CU-25, 4a; se genera de nuevo con otro `POST`).

El pedido se guarda en `exportacion_kardex`. El PDF queda en el almacenamiento solo hasta `vence_en` (*propuesta:* 1 hora); después se borra y el estado pasa a `VENCIDA`, así que para descargarlo de nuevo se hace otro `POST` (ver [Modelo de datos](Modelo%20de%20datos.md#módulo-kardex)).

---

# Módulo `notificaciones`

### `POST /mi/dispositivos`

**CU-26** · **Rol:** Padre · **Fase:** 1

Registra el token push del celular, ligado a la sesión actual. Si el token ya existe, lo actualiza en lugar de duplicarlo.

**Cuerpo:** `{ "tokenPush": "fcm:...", "plataforma": "ANDROID", "descripcion": "Samsung Galaxy A15" }`

**Respuesta:** `201` (nuevo) o `200` (actualizado), con el `id` del dispositivo.

### `DELETE /mi/dispositivos/{id}`

**CU-02, CU-26** · **Rol:** Padre · **Fase:** 1

Da de baja el dispositivo; deja de recibir push. **Respuesta:** `204`.

### `GET /mi/hijos/{codigo}/avisos`

**CU-29** · **Rol:** Padre · **Fase:** 1

Avisos del hijo para este tutor, del más reciente al más antiguo, paginados. **Parámetros:** `categoria`, `soloNoLeidos`, `pagina`, `tamanio`.

```json
{
  "contenido": [
    {
      "id": "...",
      "categoria": "CORRECCION",
      "tipoIncidencia": "FALTANTE_DIA",
      "titulo": "Corrección: Ana sí asistió hoy",
      "texto": "La regente la había marcado faltante a las 07:58. A las 08:30 estaba presente en Matemática.",
      "fechaEvento": "2027-03-15",
      "creadoEn": "2027-03-15T08:41:30-04:00",
      "leido": false,
      "avisoOriginalId": "...",
      "referencia": { "tipo": "REGISTRO_ASISTENCIA", "id": "..." }
    }
  ],
  "pagina": 0, "tamanio": 20, "total": 37, "totalPaginas": 2
}
```

**Errores:** `404 NO_ENCONTRADO` si el alumno no es hijo del tutor.

### `GET /mi/avisos/{id}`

**CU-29** · **Rol:** Padre (destinatario) · **Fase:** 1

Detalle del aviso. Si es de asistencia y fue corregido, trae el aviso original y sus correcciones (CU-29, 3a). Para la línea de tiempo completa, la app usa `GET /asistencia/registros/{id}/historial` con `referencia.id`.

### `POST /mi/avisos/{id}/leido`

**CU-29** · **Rol:** Padre (destinatario) · **Fase:** 1

Marca el aviso como leído; si ya lo estaba, no cambia nada. **Respuesta:** `204`.

### `GET /mi/avisos/no-leidos`

**CU-29** · **Rol:** Padre · **Fase:** 1

Cantidad de avisos no leídos por hijo, para los contadores de la pantalla de inicio: `[{ "codigo": 20210457, "noLeidos": 2 }]`.

---

# Módulo `observaciones` (fase 2)

Llamadas de atención y felicitaciones (RN-11). Funcionan igual que las tareas no hechas.

### `POST /observaciones`

**CU-42** · **Rol:** Profesor; Regente (*propuesta*) · **Fase:** 2

**Cuerpo**

```json
{
  "tipo": "FELICITACION",
  "paraleloId": "...",
  "materiaId": "...",
  "fecha": "2027-05-20",
  "descripcion": "Excelente participación en la feria de ciencias",
  "alumnoIds": [20210457]
}
```

`materiaId` es obligatorio si la registra un profesor y nulo si la registra la regente. Publica `LlamadaAtencionRegistrada` o `FelicitacionRegistrada` por alumno.

**Errores:** `403 SIN_PERMISO` sin asignación vigente; `422 FECHA_FUTURA`; `422 SIN_ALUMNOS`.

### `GET /observaciones` · `GET /observaciones/{id}`

**CU-43** · **Rol:** Profesor, Regente (las propias) · **Fase:** 2

Lista paginada y detalle. **Parámetros:** `tipo`, `desde`, `hasta`, `paraleloId`.

### `POST /observaciones/{id}/alumnos/{codigo}/anular`

**CU-43** · **Rol:** Quien la registró · **Fase:** 2

**Cuerpo:** `{ "motivo": "Se registró al alumno equivocado" }`. Publica `ObservacionAnulada`. **Respuesta:** `204`.

---

# Módulo `comunicados` (fase 2)

### `GET /comunicados/destinos-disponibles`

**CU-30** · **Rol:** Profesor, Regente, Administrativo · **Fase:** 2

Niveles, paralelos y alumnos que el usuario puede elegir como destino. Un profesor solo ve sus paralelos y sus alumnos.

### `POST /comunicados`

**CU-30** · **Rol:** Profesor, Regente, Administrativo · **Fase:** 2

Crea un comunicado en `BORRADOR`.

**Cuerpo**

```json
{
  "titulo": "Feria de ciencias",
  "texto": "Invitamos a las familias a la feria...",
  "requiereConfirmacion": true,
  "destinos": [
    { "tipo": "PARALELO", "referenciaId": "..." },
    { "tipo": "ALUMNO", "alumnoId": 20210457 }
  ]
}
```

**Respuesta:** `201`. **Errores:** `403 DESTINO_FUERA_DE_ALCANCE`.

### `GET /comunicados` · `GET /comunicados/{id}`

**CU-30, CU-32** · **Rol:** Emisor (los suyos); Dirección (todos) · **Fase:** 2

Lista paginada y detalle. **Parámetros:** `estado`, `desde`, `hasta`.

### `PUT /comunicados/{id}` · `DELETE /comunicados/{id}`

**CU-30** · **Rol:** Emisor · **Fase:** 2

Edita o elimina un borrador. **Errores:** `409 COMUNICADO_YA_ENVIADO`.

### `POST /comunicados/{id}/imagenes`

**CU-30, 3a** · **Rol:** Emisor · **Fase:** 2

Agrega una imagen al borrador (RN-10). `multipart/form-data` con `archivo` y `orden`. El servidor la reduce si es necesario y guarda su ancho y alto.

**Errores:** `415` si no es JPG ni PNG; `413` si pesa más de 2 MB después de reducirla (*propuesta*); `422 LIMITE_IMAGENES` con más de 5 (*propuesta*); `403 SIN_PERMISO` si el rol no puede enviar imágenes (pendiente de definir quién puede).

### `DELETE /comunicados/{id}/imagenes/{adjuntoId}`

**CU-30** · **Rol:** Emisor · **Fase:** 2

Quita una imagen del borrador. **Respuesta:** `204`.

### `POST /comunicados/{id}/enviar`

**CU-30** · **Rol:** Emisor · **Fase:** 2

Resuelve los tutores de los destinos, crea un destinatario por tutor, pasa a `ENVIADO` y publica `ComunicadoPublicado`.

**Respuesta `200`:** `{ "destinatarios": 148 }`. **Errores:** `409 COMUNICADO_YA_ENVIADO`; `422 SIN_DESTINATARIOS`.

### `GET /comunicados/{id}/lecturas`

**CU-32** · **Rol:** Emisor, Dirección · **Fase:** 2

Totales (enviados, abiertos, confirmados, pendientes) y detalle paginado por tutor y alumno. **Parámetros:** `estado` (`PENDIENTE`, `ABIERTO`, `CONFIRMADO`), `pagina`, `tamanio`.

### `POST /comunicados/{id}/recordatorio`

**CU-32** · **Rol:** Emisor · **Fase:** 2

Reenvía el aviso solo a los tutores pendientes (*propuesta*). **Respuesta `202`:** `{ "tutores": 23 }`. **Errores:** `429 RECORDATORIO_RECIENTE` (*propuesta:* uno cada 24 horas).

### `GET /mi/comunicados`

**CU-31** · **Rol:** Padre · **Fase:** 2

Comunicados recibidos, paginados, con `abierto` y `confirmado`. **Parámetros:** `alumnoId`, `soloPendientes`.

### `GET /mi/comunicados/{id}`

**CU-31** · **Rol:** Padre (destinatario) · **Fase:** 2

Texto, imágenes en orden (con URL firmada) y adjuntos. La primera vez registra la apertura (`abierto_en`).

### `POST /mi/comunicados/{id}/confirmar`

**CU-31** · **Rol:** Padre (destinatario) · **Fase:** 2

Confirma la lectura. **Respuesta:** `204`. **Errores:** `422 NO_REQUIERE_CONFIRMACION`.

---

# Módulo `reuniones` (fase 2)

Los estados de la entrevista están en el [Modelo de datos](Modelo%20de%20datos.md#módulo-reuniones-fase-2).

### `POST /entrevistas`

**CU-33** · **Rol:** Profesor · **Fase:** 2

Programa una entrevista (estado `PROPUESTA`) y publica `EntrevistaPropuesta`.

**Cuerpo:** `{ "alumnoId": 20210457, "motivo": "Seguimiento en Matemática", "fecha": "2027-04-10", "hora": "15:00", "lugar": "Sala de profesores" }`

**Errores:** `403 ALUMNO_FUERA_DE_ALCANCE`; `422 FECHA_PASADA`.

### `GET /entrevistas`

**CU-33, CU-36** · **Rol:** Profesor · **Fase:** 2

Entrevistas y solicitudes del profesor, paginadas. **Parámetros:** `estado`, `desde`, `hasta`.

### `GET /entrevistas/{id}`

**CU-33 a CU-36** · **Rol:** Profesor de la entrevista; Padre tutor del alumno · **Fase:** 2

Detalle con su historial de estados.

### `POST /entrevistas/{id}/proponer`

**CU-33, CU-36** · **Rol:** Profesor · **Fase:** 2

Propone fecha, hora y lugar a una solicitud del tutor (`SOLICITADA`) o a un pedido de otra fecha (`REPROGRAMACION_PEDIDA`). Pasa a `PROPUESTA`.

**Cuerpo:** `{ "fecha": "2027-04-12", "hora": "16:00", "lugar": "Dirección" }`. **Errores:** `409 TRANSICION_NO_PERMITIDA`.

### `POST /entrevistas/{id}/rechazar`

**CU-36** · **Rol:** Profesor · **Fase:** 2

Rechaza una solicitud. **Cuerpo:** `{ "motivo": "..." }`. **Errores:** `409 TRANSICION_NO_PERMITIDA`.

### `POST /entrevistas/{id}/confirmar`

**CU-34** · **Rol:** Padre · **Fase:** 2

Confirma la entrevista propuesta y publica `EntrevistaConfirmada`. **Errores:** `409 TRANSICION_NO_PERMITIDA`.

### `POST /entrevistas/{id}/pedir-otra-fecha`

**CU-34** · **Rol:** Padre · **Fase:** 2

**Cuerpo:** `{ "fechaSugerida": "2027-04-11", "horaSugerida": "17:00", "nota": "Trabajo hasta las 16:30" }`. Pasa a `REPROGRAMACION_PEDIDA`.

### `GET /mi/hijos/{codigo}/profesores`

**CU-35** · **Rol:** Padre · **Fase:** 2

Profesores con asignación vigente en el paralelo del hijo, con su materia.

### `POST /mi/solicitudes-reunion`

**CU-35** · **Rol:** Padre · **Fase:** 2

Crea una entrevista `SOLICITADA` por el tutor. *Propuesta:* publica `ReunionSolicitada`.

**Cuerpo:** `{ "alumnoId": 20210457, "profesorId": "...", "motivo": "Consulta sobre notas", "preferencias": "Martes o jueves por la tarde" }`

**Errores:** `422 PROFESOR_NO_ENSENA_AL_ALUMNO`.

### `GET /mi/entrevistas`

**CU-34, CU-35** · **Rol:** Padre · **Fase:** 2

Entrevistas de los hijos del tutor, paginadas. **Parámetros:** `alumnoId`, `estado`.

---

# Vista general (fase 2)

Endpoints de solo lectura para la dirección (CU-38). No tienen tablas propias: cada indicador lo calcula el módulo dueño de los datos.

### `GET /vista-general/resumen`

**CU-38** · **Rol:** Dirección · **Fase:** 2

Indicadores del día y del periodo: asistencia y faltantes por curso, tareas no hechas, llamadas de atención y felicitaciones, comunicados con su porcentaje de lectura y entrevistas programadas.

**Parámetros:** `fecha` (por defecto hoy), `periodoId`, `nivelId`.

### `GET /vista-general/paralelos/{id}`

**CU-38** · **Rol:** Dirección · **Fase:** 2

Detalle de un paralelo con sus alumnos y sus totales. Desde cada alumno el panel abre el kardex (`GET /kardex/alumnos/{codigo}`).

---

## Pendientes y propuestas

- [ ] **Ruta base y dominio:** confirmar `/api/v1` y el dominio público de la API.
- [ ] **Duración de los tokens:** acceso de 15 minutos y renovación de 30 días sin uso (*propuesta*). La duración del token de acceso define también la ventana de "conectados ahora" (RN-13).
- [ ] **Cierre de otra sesión al iniciar sesión (CU-01, 3a):** confirmar que se reenvían las credenciales con `cerrarSesionId`, en lugar de un token temporal.
- [ ] **Cambio de contraseña:** confirmar si cierra las demás sesiones del usuario.
- [x] **PDF del kardex:** resuelto en el modelo con la tabla `exportacion_kardex`. El PDF se guarda de forma temporal y se borra al vencer.
- [ ] **Vencimiento del PDF del kardex:** confirmar cuánto tiempo queda disponible (*propuesta:* 1 hora).
- [ ] **Historial para el padre:** confirmar qué ve de una corrección (*propuesta:* marca, hora y motivo, sin el nombre de quien corrigió ni el respaldo).
- [ ] **Imágenes en comunicados:** definir qué roles pueden adjuntarlas (pendiente de CU-30).
- [ ] **Límites de pedidos:** confirmar los límites por IP en `/auth/*` y el bloqueo por intentos fallidos.
- [ ] **Documentación viva:** la especificación [openapi.yaml](openapi.yaml) se escribió antes del código. *Propuesta:* al implementar, generarla desde el código con `springdoc-openapi` y compararla con esta, para detectar diferencias.
