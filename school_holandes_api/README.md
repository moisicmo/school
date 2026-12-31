# API de la agenda escolar

Backend NestJS con inicio de sesión, cuentas (usuarios internos y tutores), registro de celulares y envío de notificaciones push. Cubre solo esa parte del contrato de `../end-points/openapi.yaml`.

## Arrancar

Requiere Node 24, Yarn y PostgreSQL 16 en marcha.

```bash
createdb school_holandes
createdb school_holandes_test
yarn install
yarn setup
yarn dev
```

`yarn setup` crea `.env` con un secreto y la contraseña del primer administrativo (`ADMIN_USERNAME`, `ADMIN_PASSWORD`). Ese usuario solo se crea si la base está vacía. `yarn setup` supone que PostgreSQL acepta a tu usuario del sistema sin contraseña; si no, cambia `DATABASE_URL` y `TEST_DATABASE_URL` en `.env`.

`yarn test` ejecuta las pruebas sobre `TEST_DATABASE_URL`, que debe terminar en `_test` porque **se vacía** en cada ejecución.

## Base de datos

El esquema está en `prisma/schema.prisma` y sus cambios en `prisma/migrations/`.

| Comando | Para qué |
|---|---|
| `yarn db:migrate` | Crear una migración después de cambiar el esquema |
| `yarn db:deploy` | Aplicar las migraciones pendientes (lo hace `yarn dev`) |
| `yarn db:studio` | Ver y editar los datos en el navegador |

## Probar con la web

```bash
cd ../school_holandes_web
yarn dev:real
```

Usuarios, tutores, sesiones y notificaciones van a este backend. El resto sigue simulado.

## Probar con la app en un celular Android

```bash
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=USE_REAL_AUTH=true --dart-define=API_BASE_URL=http://localhost:3000/api/v1
```

El tutor se crea en la web (pantalla Tutores). En el primer ingreso activa su cuenta y define su contraseña.

## Activar el envío real

Sin Firebase el envío es simulado: se registra en la consola y no llega ningún aviso.

1. Define el `applicationId` definitivo de la app (hoy es `com.example.school_holandes`).
2. Crea un proyecto en Firebase, agrega una app Android con ese identificador y guarda `google-services.json` en `school_holandes/android/app/`.
3. En Firebase, Configuración del proyecto, Cuentas de servicio, genera una clave privada. Guárdala fuera del repositorio.
4. Escribe su ruta en `FIREBASE_SERVICE_ACCOUNT` del archivo `.env` y reinicia el backend.
5. Ejecuta la app agregando `--dart-define=USE_REAL_PUSH=true`.

## Diferencias con el contrato

- Sin servidor de correo: al crear un usuario o restablecer su contraseña, la respuesta trae `credencialInicial` para entregarla en mano.
- La recuperación de contraseña no está implementada.
- `/notificaciones/destinatarios` y `/notificaciones/push` no están en el contrato.
- Los alumnos aún no existen aquí: los hijos de un tutor se guardan por código.

## Antes de publicarlo en un servidor

Ponerlo detrás de HTTPS, poner contraseña a PostgreSQL y programar respaldos, y configurar `trust proxy` para que el límite de intentos cuente por usuario y no por el proxy.
