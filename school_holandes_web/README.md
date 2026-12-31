# Agenda escolar · Panel administrativo

Panel web del administrativo (fase 1): usuarios, gestión académica, cursos, materias, asignación docente, horario, alumnos, tutores, importación y configuración.

## Ejecutar

```bash
yarn install
yarn dev
```

En desarrollo la API está simulada con [MSW](https://mswjs.io). Ingresa con `admin` / `Admin123` (administrativo) o `mpaz` / `Admin123` (dirección, kardex).

Los datos se guardan en el navegador. Para reiniciarlos, borra la clave `agenda.mockDatabase.v3` de `localStorage`.

## Conectar el backend

Define las variables de entorno (ver `.env.example`):

| Variable | Uso |
| --- | --- |
| `VITE_API_BASE_URL` | Ruta base de la API, por ejemplo `https://dominio/api/v1` |
| `VITE_API_MOCK` | `false` para usar el servidor real |
| `VITE_PRIVACY_EMAIL` | Correo de contacto de las páginas legales. Obligatorio antes de publicar |

## Actualización obligatoria de la app

La app consulta `/version.json` (`public/version.json`) al abrir y al volver a primer plano. Si su versión es menor que `versionMinima`, se bloquea y muestra el botón para actualizar.

Sube `versionMinima` solo cuando la versión nueva ya esté disponible en Play Store, y sirve el archivo sin caché.

## Despliegue

```bash
VITE_API_MOCK=false VITE_PRIVACY_EMAIL=correo@dominio yarn build
```

Copia `dist/` a `/var/www/agenda`, `deploy/security-headers.conf` a `/etc/nginx/snippets/` y `deploy/nginx.conf` a tu configuración, con tu dominio y certificados.

## Google Play

| Campo de Play Console | Ruta |
| --- | --- |
| Política de privacidad | `/privacidad` |
| URL de eliminación de cuenta | `/eliminar-cuenta` |

El acceso de prueba del tutor simulado es `4567890` / `Padre123`.

El contrato es `../end-points/openapi.yaml`.

## Estructura

```
src/
  app/         dependencias, rutas y navegación
  core/        configuración, textos, red, sesión y tema
  components/  ui (shadcn), shared y layout
  features/    un módulo por carpeta: domain, data, presentation
  mocks/       API simulada
```

- Colores, tipografía y radios: `src/core/theme/theme.css`
- Textos: `src/core/constants/strings.ts`

## Comandos

```bash
yarn test
yarn lint
yarn build
```

## Con el backend real

`yarn dev:real` envía el inicio de sesión, los usuarios, los tutores y las notificaciones push a `school_holandes_api` (puerto 3000). El resto sigue simulado. Ver `../school_holandes_api/README.md`.
