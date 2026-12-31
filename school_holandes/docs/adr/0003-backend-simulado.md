# ADR-0003: Backend simulado detrás de interfaces

- Estado: Aceptada
- Fecha: 2026-12-29
- Actualizada: 2026-12-30

## Contexto

Las pantallas se construyen antes de que el backend esté desplegado. El contrato está en `end-points/` (`openapi.yaml`, `Endpoints de la API.md` y `Casos de uso.md`).

## Decisión

1. Cada fuente de datos remota es una interfaz (por ejemplo `TeacherRemoteDataSource`) con dos implementaciones: `Api...`, que usa el `ApiClient` y el contrato real, y `Fake...`, que devuelve datos simulados con la misma forma de JSON del contrato, pasando por los mismos modelos.
2. La bandera de compilación `USE_FAKE_BACKEND` (por defecto `true`) elige la implementación en `AppDependencies`.
3. Los datos simulados viven en archivos propios (`fake_*_data.dart`), nunca en pantallas ni controladores. Las implementaciones simuladas con estado (comunicados, entrevistas, listas de asistencia, licencias) lo guardan en memoria y lo pierden al cerrar la app.
4. La URL del servidor se define con `API_BASE_URL`.
5. Usuarios de prueba: `rgutierrez` (padre), `jperez` (padre con el límite de dispositivos alcanzado), `mlopez` (padre con cuenta pendiente de activación), `cmendoza` (profesor) y `rchoque` (regente). Contraseña `holandes123`, excepto `mlopez` con `inicial123`. El token de recuperación simulado es `fake-reset-token`.
6. La notificación push usa `FakePushMessagingService` por defecto. Con `--dart-define=USE_REAL_PUSH=true` se usa `FirebasePushMessagingService` (Firebase Cloud Messaging), que requiere `google-services.json` en `android/app/` (el plugin de Gradle solo se aplica si el archivo existe, así el proyecto compila sin él).

## Consecuencias

- Pasar al backend real no cambia pantallas ni casos de uso:
  `flutter run --dart-define=USE_FAKE_BACKEND=false --dart-define=API_BASE_URL=https://...`
- Cada nuevo feature debe traer su versión simulada hasta que exista el endpoint.
- Las partes que el diseño muestra y el contrato no cubre se simulan solo en el fake y deben confirmarse con el backend:
  - Resumen "Hoy en clases" y "Este mes" del inicio del padre. El contrato no tiene endpoint: `ApiStudentDayRemoteDataSource` devuelve vacío y la pantalla avisa que no está disponible. Forma propuesta, ya leída por `StudentDayModel`: `{"fecha", "clases": [{"hora", "materia", "marca"}], "resumenMes": {"faltas", "atrasos", "tareasPendientes"}}`.
  - Incidencias y entregas del detalle de un aviso. `GET /mi/avisos/{id}` ya se usa con el backend real y muestra título, texto y correcciones. Campos propuestos, ya leídos por `NoticeDetailModel`: `incidencias: [{"marca", "materia", "horaInicio", "horaFin", "registradaPor", "registradaEn"}]` y `entregas: [{"canal": "PUSH" | "CORREO", "enviadoEn"}]`.
  - Fecha de confirmación y remitente estructurado de los comunicados, y nombre de la materia en las entrevistas.
  - Datos precargados en la activación de cuenta (correo, teléfono e hijos).
  - Hora y materia por fila en "Listas de hoy" del regente: el contrato solo trae paralelos con estado en `GET /asistencia/control`.
  - Las clases del profesor traen nombres de paralelo y materia pero no sus ids. Las tareas no hechas los obtienen de `/mi/asignaciones` por coincidencia de nombre.
- Marcar un aviso como leído (`POST /mi/avisos/{id}/leido`) es optimista: la tarjeta cambia al instante, la contadora de la pestaña Avisos sale de la lista local y, si la petición falla, se revierte. El fake recuerda los avisos leídos en memoria.
- Paginación: los listados de avisos, comunicados, entrevistas y licencias cargan una página (`pagina` y `tamanio`, respuesta con `totalPaginas`) y muestran "Ver más" al final. `PagedList` acumula las páginas y, tras una acción (confirmar, pedir otra fecha), recarga solo las páginas ya cargadas. Los avisos se paginan por hijo con el mismo número de página, y hay más si algún hijo tiene más. Los fakes paginan con `FakePaging.pageSize` (5) para poder probarlo. El buscador de alumnos del regente trae solo la primera página y se refina escribiendo.
- Sin implementar todavía: respaldo (archivo) en correcciones y licencias, y el enlace externo.
- Para conectar el backend: ejecutar con `USE_FAKE_BACKEND=false`. Si el backend define el resumen del alumno, solo cambia `ApiStudentDayRemoteDataSource`.
- Los identificadores de paralelo, materia, horario y lista son UUID (texto). Los datos simulados usan la misma forma.
- `test/contract_test.dart` pasa respuestas con la forma del contrato por los modelos. Cada modelo nuevo debe sumar su caso.
