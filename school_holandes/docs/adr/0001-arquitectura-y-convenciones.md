# ADR-0001: Arquitectura por capas y convenciones de código

- Estado: Aceptada
- Fecha: 2026-12-29
- Actualizada: 2026-12-30

## Contexto

La app Agenda escolar tiene tres roles (padre, profesor y regente) y crece por pantallas. Necesitamos una estructura que escale y reglas simples que mantengan el código limpio.

## Decisión

1. **Estructura feature-first con Clean Architecture.** Cada funcionalidad vive en `lib/features/<nombre>/` con tres capas: `domain` (entidades, contratos y casos de uso), `data` (modelos, fuentes de datos y repositorios) y `presentation` (pantallas, controladores y widgets propios del feature).
2. **Features actuales:** `auth`, `parent`, `notices`, `communications`, `interviews`, `notifications`, `teacher` y `regent`.
3. **Sin comentarios dentro del código.** El código se explica con nombres claros y funciones pequeñas.
4. **Sin valores hardcodeados.** Textos en `AppStrings`, colores en `AppColors`, medidas en `AppSpacing`, `AppRadius` y `AppSizes`, rutas de assets en `AppAssets`, y URLs, endpoints, claves de JSON y de almacenamiento en sus archivos de constantes o como constantes privadas del modelo que las usa.
5. **Carpeta `lib/components/`** con todos los componentes reutilizables (botones, inputs, contenedores, feedback y navegación). Las pantallas no construyen estilos propios. Lo que solo usa un feature (por ejemplo la tarjeta de una clase) vive en `presentation/widgets/` de ese feature.
6. **Tema en `lib/core/theme/`**: colores, tipografía (Poppins), medidas y `ThemeData`.
7. **Estado de pantalla con `ChangeNotifier`** y `ListenableBuilder`. No se agrega ninguna librería de estado hasta que haga falta.
8. **Dependencias creadas en `AppDependencies`.** Es el único lugar donde se decide qué implementación se usa. Los casos de uso se pasan por constructor a pantallas y controladores desde `AppRouter`.
9. **Un caso de uso por acción**, con una sola operación pública `call`.
10. **Un repositorio por feature.** En `teacher` y `regent` hay una sola interfaz de repositorio y una sola fuente de datos por feature, porque todas sus pantallas comparten el mismo contrato.

## Consecuencias

- Más archivos pequeños, pero cada cambio toca pocos lugares.
- Cambiar un texto, color o medida se hace en un solo archivo.
- Las reglas 3 y 4 no las verifica el analizador. Se revisan en cada revisión de código.
- Los features `teacher` y `regent` reutilizan entidades del otro cuando es el mismo concepto (por ejemplo `LicenseMedium`). Si crece el acoplamiento, ese concepto se mueve a un feature compartido.
