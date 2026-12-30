# Agenda digital escolar — Resumen del proyecto

Nov 26, 2026 · @Jose

## Qué es

La agenda digital conecta al colegio con los padres de familia desde el celular. Cuando un alumno falta, llega tarde o no entrega una tarea, sus padres lo saben en el momento, y todo queda registrado en un historial por estudiante (kardex) que la dirección puede consultar e imprimir en cualquier momento.

Reemplaza la agenda de papel y los avisos sueltos por un solo canal oficial, con registro de quién hizo qué y cuándo.

## Quién la usa

Cada persona ve solo lo que le corresponde: un padre ve a sus hijos y un profesor ve a los alumnos de sus cursos. El sistema está dimensionado para un colegio de 1.500 a 2.000 estudiantes, con un máximo de 4.000 padres o tutores usando la app, unos 50 profesores, 2 directoras y 2 administrativos.

| Rol | Qué puede hacer |
| --- | --- |
| Padre de familia | Recibe avisos de faltas, atrasos y tareas no hechas, lee comunicados y confirma entrevistas |
| Profesor | Registra la asistencia de su materia y las tareas no hechas, envía comunicados y programa entrevistas con los padres |
| Regente | Controla la asistencia y registra licencias |
| Administrativo | Carga cursos, horarios, alumnos y padres, y obtiene reportes |
| Director | Ve toda la información del colegio sin poder modificarla; la dirección es la única que consulta e imprime el kardex |

## Qué hace

El sistema se entrega en dos fases para que el colegio empiece a usarlo pronto con lo más importante.

**Fase 1: asistencia y kardex**

- Asistencia por materia en cada clase: presente, falta, atraso o licencia.
- Aviso inmediato al celular de los padres por cada falta, atraso o tarea no hecha.
- Registro de tareas no hechas por parte del profesor.
- Kardex por estudiante con faltas, atrasos y tareas no hechas, que la dirección puede ver en pantalla o imprimir en cualquier momento.
- App para padres y profesores, disponible solo para celulares Android, y panel web para el colegio.
- Un enlace configurable que la app y el panel muestran para llevar a una página externa elegida por el colegio. El colegio puede cambiar la dirección cuando quiera, sin actualizar la app.

**Fase 2: comunicación con las familias**

- Comunicados a un alumno, un grupo, un curso o un nivel, con confirmación de lectura de cada padre o tutor.
- Entrevistas: el profesor propone fecha y hora, y el padre confirma o pide otra fecha.
- Vista general para el director con toda la información del colegio.

## Un día con la agenda

Ejemplo: Ana, de 3.º B, no llega a la clase de Matemática de las 8:00.

1. El profesor pasa lista desde su celular y marca la falta de Ana.
2. En menos de un minuto, la mamá y el papá de Ana reciben cada uno un aviso en su celular.
3. Si Ana también falta a las clases siguientes, los padres reciben un solo resumen, no un aviso por cada clase.
4. Si el profesor se equivocó, corrige la falta y los padres reciben un aviso de corrección.
5. La falta queda en el kardex de Ana, con fecha, materia y quién la registró. Nada se borra: las correcciones quedan anotadas.

Los atrasos y las tareas no hechas funcionan igual: se registran, los padres reciben el aviso y quedan en el kardex del alumno.

## Qué recibe el colegio

- **Los instaladores del sistema:** la app para Android, el panel web y el servidor, con su manual de instalación. La primera instalación de cada fase la realiza la empresa desarrolladora en la cuenta de nube que contrate el colegio.
- **Una licencia perpetua de uso:** el colegio paga una sola vez por cada fase y puede usar el sistema sin límite de tiempo, sin pagos anuales por licencia.
- **La propiedad intelectual no se entrega:** el código fuente y el diseño del sistema siguen siendo de la empresa desarrolladora. El colegio puede usarlo, pero no modificarlo, revenderlo ni distribuirlo.

## Plazos e inversión

El desarrollo completo toma 12 semanas y la licencia perpetua de uso cuesta Bs 20.000, pagados por fase. La fase 1 estará lista el 15 de enero de 2027.

| Fase | Duración | Licencia perpetua |
| --- | --- | --- |
| Fase 1: asistencia y kardex | 6 semanas | Bs 10.000 |
| Fase 2: comunicados, entrevistas y director | 6 semanas | Bs 10.000 |

- **Soporte y garantía:** 6 meses en total, contados desde la entrega de la fase 2, para corregir errores y atender problemas sin costo.

## Costos adicionales

Estos gastos no forman parte del desarrollo del sistema ni de su licencia. El colegio los contrata y paga directamente, a su nombre; la empresa desarrolladora hace la instalación en esas cuentas.

| Concepto | Frecuencia |
| --- | --- |
| Servicios en la nube: servidores, base de datos, seguridad y envío de avisos | Mensual |
| Dominio web | Anual |
| Publicación de la app en Google Play | Una sola vez |

- **Servidores propios a futuro:** como hoy el colegio no cuenta con la infraestructura adecuada, el sistema funcionará en servicios alquilados en la nube. Más adelante, si el colegio compra el hardware necesario, el sistema se puede trasladar a sus propios servidores y dejar de pagar el alquiler mensual. Esa migración se cotiza aparte en su momento.

Los servicios de nube y la publicación en Google Play se cobran en dólares, por lo que su costo en bolivianos varía con el tipo de cambio.

## Decisiones pendientes con el colegio

- [ ] ¿Quién pasa lista en cada materia: el profesor, el regente o ambos?
- [ ] ¿A qué página llevará el enlace configurable al inicio, y dónde debe verse en la app (pantalla principal, menú)?
- [ ] La app será solo para Android: ¿cómo recibirán los avisos los padres que tienen iPhone?
