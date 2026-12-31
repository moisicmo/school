# ADR-0004: Enrutamiento por rol y enlaces profundos

- Estado: Aceptada
- Fecha: 2026-12-30

## Contexto

Una misma app sirve a padres, profesores y regente. Cada rol tiene su propio conjunto de pantallas y navegación inferior. Además, el correo de recuperación de contraseña debe poder abrir la app en la pantalla de contraseña nueva.

## Decisión

1. **Cada rol tiene una pantalla contenedora propia:** `ParentShellScreen` (`/home`), `TeacherShellScreen` (`/teacher-home`) y `RegentShellScreen` (`/regent-home`). Cada una crea sus controladores y una barra de navegación inferior con sus pestañas.
2. **El rol sale de `usuario.roles` en la respuesta de login.** `PROFESOR` abre el contenedor del profesor, `REGENTE` el del regente y cualquier otro rol el del padre. Administrativo y dirección usan el panel web.
3. **El rol se guarda en `FlagsStorage`** como banderas booleanas (`teacher_session`, `regent_session`) al guardar la sesión, y se limpian al cerrar sesión. `main.dart` las lee con `IsTeacherSessionUseCase` e `IsRegentSessionUseCase` para elegir la ruta inicial sin llamar al servidor.
4. **Las pestañas de un contenedor se mantienen vivas** (`IndexedStack`) cuando tienen formularios, para no perder lo escrito al cambiar de pestaña.
5. **`AppRouter` interpreta `settings.name` como URI.** Se enruta por `uri.path` y los parámetros llegan en `uri.queryParameters`. Así `/reset-password?token=...` abre la pantalla de contraseña nueva, tanto con la app abierta como en un arranque en frío (`main.dart` respeta `PlatformDispatcher.defaultRouteName` cuando es esa ruta).
6. **Las pantallas que necesitan datos** de otra reciben argumentos tipados (`ClassSlotArgs`, `NoticeDetailArgs`, `ProfileArgs`, `TeacherProfile`).

## Consecuencias

- Un usuario con varios roles entra al primero que coincide (profesor, luego regente). Si se necesita elegir, hará falta una pantalla de selección.
- **Pendiente:** declarar el intent-filter (Android) y los dominios asociados (iOS) para que el enlace del correo abra la app. Depende de la URL que defina el backend y del nombre del parámetro del token, que se asumió `token`.
- **Pendiente:** el regente aún no puede tomar la lista de faltantes (`tipo=CONTROL_REGENCIA`); la fila pendiente no responde al toque.
