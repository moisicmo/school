# ADR-0002: Sesión con JWT y cliente API

- Estado: Aceptada
- Fecha: 2026-12-29
- Actualizada: 2026-12-30

## Contexto

La app mantiene la sesión del usuario y habla con un backend REST (`/api/v1`, JSON en camelCase y español, errores con `codigo`).

## Decisión

1. **Los tokens se guardan al iniciar sesión** en almacenamiento seguro (`flutter_secure_storage`), detrás de la interfaz `TokenStorage`. Si el login responde `requiereActivacion`, el token limitado **no** se guarda: solo se usa en la llamada de activación.
2. **Existe un único `ApiClient`** (basado en `dio`) en `lib/core/network/`, con `get`, `getList`, `post`, `put` y `delete`. Ninguna otra clase usa `dio` para peticiones. Los datasources solo construyen `FormData` para las peticiones `multipart/form-data` (correcciones de asistencia y licencias).
3. **Un interceptor agrega `Authorization: Bearer <jwt>`** a cada petición cuando hay token y la petición no trae ya su propio encabezado.
4. **Los errores se convierten en `ApiException`** con `type` (`network`, `unauthorized`, `forbidden`, `notFound`, `conflict`, `rateLimited`, `server`, `unknown`), `statusCode` y `code` (el `codigo` del backend). Los errores de negocio (422) se distinguen por `code`, y los códigos viven en `ApiErrorCodes`. Cada controlador traduce el código a un mensaje de `AppStrings`.
5. **Al abrir la app**, si hay token se entra a la pantalla del rol guardado (ver ADR-0004). Si no, se muestra el login.
6. **Cerrar sesión** avisa al servidor (un fallo se ignora), borra los tokens y limpia las banderas de rol.
7. **Cambio y recuperación de contraseña** usan `PUT /mi/clave`, `POST /auth/recuperacion` y `POST /auth/recuperacion/confirmar`. La política (mínimo 6 caracteres y un número) está en `PasswordPolicy`.
8. **Renovación automática del token.** `TokenRefreshInterceptor` (un `QueuedInterceptor`) atiende los 401 de rutas que no son `/auth/` (y de `/auth/logout`, para que la sesión se cierre en el servidor aunque el token haya vencido): llama a `POST /auth/renovar` con el token de renovación, guarda el par nuevo (el anterior deja de servir) y reintenta la petición original. Si varias peticiones fallan a la vez, solo la primera renueva y las demás reintentan con el token ya guardado. La renovación y el reintento usan un `Dio` aparte sin interceptores, para evitar bucles y bloqueos de la cola. Las peticiones `multipart` no se reintentan (su cuerpo ya se consumió): el usuario repite la acción con el token ya renovado.
9. **Sesión vencida.** Si la renovación responde 401 (`SESION_CERRADA` o `NO_AUTENTICADO`) o no hay token de renovación, se borran los tokens y las banderas de rol, y `SessionExpiredNotifier` hace que `SchoolApp` vuelva al login con un aviso. Si falla por red, la sesión se conserva y el error se muestra normal.
10. **Identificadores de operaciones que no deben duplicarse** (como la lista de asistencia) se generan en la app con UUID v4 (`UuidGenerator`, basado en `Random.secure`). El mismo id se reutiliza al reintentar.

11. **Límite de dispositivos.** Ante un `409 LIMITE_DISPOSITIVOS` el repositorio lanza `DeviceLimitException` con las sesiones abiertas. El usuario elige una y el login se reintenta con `cerrarSesionId`.

## Consecuencias

- El token nunca se guarda en preferencias en texto plano.
- El token de acceso no se renueva de forma preventiva: se renueva al primer 401. El backend aún debe confirmar que rota el token de renovación y cierra la sesión si se reutiliza uno viejo (propuesta del contrato).
- El token push se registra en `POST /mi/dispositivos` al aceptar las notificaciones, y se vuelve a registrar al abrir la sesión del padre y cada vez que FCM rota el token, porque el registro queda ligado a la sesión. Mientras la app está abierta, los mensajes push se muestran como aviso en pantalla; en segundo plano los muestra el sistema. Pendiente: abrir la pantalla correcta al tocar una notificación (el contrato no define el contenido `data` del mensaje) y dar de baja el dispositivo (`DELETE /mi/dispositivos/{id}`) al cerrar sesión.
- `flutter_secure_storage` puede exigir ajustes de `minSdk` en Android.
- El dispositivo se registra para push como `IOS` o `ANDROID`. La sesión se envía siempre como `ANDROID`, porque el contrato solo admite `ANDROID` o `WEB`: falta definir iOS con el backend.
- Para firmar el release en Android se crea `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Sin ese archivo se firma con la clave de debug.
