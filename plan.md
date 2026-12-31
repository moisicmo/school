# Plan: publicar la agenda escolar en Google Play

Estado al 31 de diciembre de 2026.

## La idea

1. Subir a **prueba cerrada** de Play una versión de demostración (datos de ejemplo, sin servidor).
2. Mientras corren los 14 días de prueba, completar el backend.
3. Publicar actualizaciones en la prueba cerrada con el backend real.
4. Pedir el paso a **producción** solo con la versión real.

## Qué hay hoy

| Carpeta | Qué es | Estado |
|---|---|---|
| `school_holandes/` | App Flutter (padre, profesor, regente) | Pantallas hechas; casi todos los datos son de ejemplo |
| `school_holandes_web/` | Panel web en React | Funciona con backend simulado; cuentas y push pueden ir al backend real |
| `school_holandes_api/` | Backend NestJS, PostgreSQL y Prisma | Solo cuentas, sesiones, celulares y push (envío simulado) |
| `end-points/` | Contrato de la API y casos de uso | Referencia para el backend |

Probado el 31/12 en navegador y emulador Android: crear cuentas, activarlas, iniciar y cerrar sesión, registrar el celular y enviar un push simulado.

## Cómo levantarlo

Requisitos: Node 24, Yarn 4 (`corepack enable`), PostgreSQL 16 y Flutter.

```bash
cd school_holandes_api
createdb school_holandes
createdb school_holandes_test
yarn install
yarn setup
yarn dev
```

`yarn setup` crea `.env` con la contraseña del primer usuario administrativo. Ese archivo no va a Git.

```bash
cd school_holandes_web
yarn install
yarn dev:real
```

```bash
cd school_holandes
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=USE_REAL_AUTH=true --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

`yarn dev` en la web, o `flutter run` sin parámetros, usan solo datos simulados. Más detalle en `school_holandes_api/README.md` y `school_holandes_web/README.md`.

## Por decidir

| Tema | Propuesta | Decisión |
|---|---|---|
| Identificador de la app (no se puede cambiar después) | `bo.edu.bolivianoholandes.agenda` | |
| Nombre visible | Agenda BH | |
| Cuenta de Play Console | A nombre del colegio | |
| Dónde publicar la web | Dominio del colegio | |
| Correo de contacto para privacidad | | |

## Fase 1: subir la prueba cerrada

### App

- [ ] Cambiar el identificador (hoy `com.example.school_holandes`, que Play rechaza).
- [ ] Cambiar el nombre visible (hoy `school_holandes`).
- [ ] Poner el escudo como ícono (hoy es el de Flutter).
- [ ] Permitir una compilación de demostración, marcada como tal y sin notificaciones. Hoy `android/app/build.gradle.kts` detiene la compilación final si faltan Firebase, las direcciones HTTPS o se piden datos de ejemplo.
- [ ] Crear la clave de firma y `android/key.properties`. Guardar copia de la clave y su contraseña fuera del repositorio.
- [ ] Generar el archivo `.aab`.

### Web pública

- [ ] Preparar una versión con inicio, privacidad, eliminar cuenta (por correo) y `version.json`, sin el panel simulado.
- [ ] Publicarla con HTTPS.
- [ ] Poner el correo real en `VITE_PRIVACY_EMAIL`.
- [ ] Que el colegio revise la política de privacidad.

### Play Console

- [ ] Abrir la cuenta (25 USD). La verificación puede tardar; es lo más urgente.
- [ ] Ficha: descripción corta y larga, ícono de 512 px, gráfico de cabecera de 1024 x 500 y capturas.
- [ ] Política de privacidad y enlace para eliminar la cuenta.
- [ ] Formularios: seguridad de datos, clasificación de contenido y público objetivo.
- [ ] Usuario y contraseña de prueba para los revisores.
- [ ] Juntar los correos de Google de unos 20 probadores con Android.

## Fase 2: los 14 días de prueba

Reglas de Google para [cuentas personales nuevas](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en):

- Al menos 12 probadores inscritos 14 días seguidos.
- Tienen que usar la app. Anotar sus comentarios y qué se cambió: Google lo pregunta.
- Se pueden subir versiones nuevas durante la prueba.

Si la cuenta es de organización, revisar en Play Console si esta prueba es obligatoria.

### Backend

- [ ] Alumnos, cursos, paralelos, materias, horario y gestión académica.
- [ ] Perfil del tutor e hijos (hoy solo se guarda el código del alumno).
- [ ] Asistencia, licencias y tareas no hechas.
- [ ] Avisos automáticos por falta, atraso y tarea no hecha.
- [ ] Kardex y su PDF.
- [ ] Configuración del colegio, importación desde Excel y solicitudes de baja.
- [ ] Al aprobar una baja, borrar de verdad la cuenta. El caso de uso CU-41 dice que solo se desactiva, y Play no lo acepta.
- [ ] Recuperación de contraseña (necesita servidor de correo).
- [ ] Comunicados y entrevistas. La app ya los muestra; el contrato marca los comunicados como fase 2, así que hay que hacerlos u ocultarlos.

### Firebase

- [ ] Crear el proyecto con el identificador definitivo.
- [ ] Poner `google-services.json` en `school_holandes/android/app/`.
- [ ] Poner la clave de la cuenta de servicio en `FIREBASE_SERVICE_ACCOUNT` del `.env` del backend.
- [ ] Probar que el aviso llega a un celular real.

### Servidor

- [ ] Publicar backend, PostgreSQL (con contraseña) y web con HTTPS. Hay una base de Nginx en `school_holandes_web/deploy/`.
- [ ] Configurar `trust proxy` en el backend para el límite de intentos.
- [ ] Programar respaldos de la base.

## Fase 3: producción

- [ ] Versión de la app sin datos de ejemplo:

```bash
flutter build appbundle \
  --dart-define=API_BASE_URL=https://DOMINIO/api/v1 \
  --dart-define=WEB_BASE_URL=https://DOMINIO \
  --dart-define=USE_REAL_PUSH=true
```

- [ ] Subir el número de versión en `pubspec.yaml` y en `lib/core/config/app_config.dart`.
- [ ] Solicitar el acceso a producción. La revisión suele tardar hasta 7 días.

## Fechas aproximadas

| Hito | Fecha |
|---|---|
| Primera subida a prueba cerrada | 4 de enero |
| Probadores inscritos | 6 de enero |
| Fin de los 14 días | 20 de enero |
| Aprobación para producción | Fines de enero |

El 15 de enero la app no estará pública, pero los probadores ya podrán usarla.

## Mejoras pendientes, no bloquean la publicación

- Guardar los tokens de la web fuera de `localStorage`.
- Ofuscar la app y revisar el respaldo automático de Android.
- En la web móvil, mostrar las tablas como tarjetas.
- En la app, revisar pantallas con letra muy grande en celulares chicos.
- iPhone: requiere cuenta de Apple y un proceso aparte.
