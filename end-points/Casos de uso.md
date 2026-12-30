# Casos de uso

Dec 9, 2026 · @Jose

Detalle de los 44 casos de uso de la agenda digital escolar, a partir de la tabla de [Diseño](Disenio.md). Cada caso tiene su descripción, sus condiciones, sus flujos y su propio diagrama. Las reglas de negocio (RN-01 a RN-13) están en el [Diseño](Disenio.md#reglas-de-negocio) y se citan en cada caso que afectan.

## Cómo leer este documento

- **Actores:** "Dirección" son las 2 directoras; "Todos" son padre de familia, profesor, regente, administrativo y dirección; "Sistema" indica un caso que se dispara solo, por un evento, sin una persona.
- **Precondición común:** salvo CU-01, CU-03 y CU-06, todos los casos con un actor humano requieren la sesión iniciada (CU-01). No se repite en cada diagrama.
- **Alcance por asignación:** el módulo `identidad` evalúa los permisos por asignación: un profesor solo ve sus cursos y materias, y un padre solo ve a sus hijos.
- **Diagramas:** cada caso tiene dos diagramas.
  - **De casos de uso:** el actor, el caso dentro del módulo que lo resuelve, los casos relacionados y los actores externos (servicio push, servidor de correo).
  - **De secuencia:** el paso a paso entre el actor, la app o el panel, los módulos del servidor y los servicios externos, con los flujos alternativos principales en bloques `alt` u `opt`.
  - `«include»`: el caso siempre usa al otro.
  - `«extend»`: el otro caso se agrega solo en ciertas condiciones.
  - Línea punteada con nombre de evento: comunicación por evento entre módulos.
- **Supuestos:** lo marcado como *Propuesta* no está en el diseño original y debe confirmarse.

## Índice

| ID | Caso de uso | Módulo | Fase |
| --- | --- | --- | --- |
| [CU-01](#cu-01-iniciar-sesión) | Iniciar sesión | `identidad` | 1 |
| [CU-02](#cu-02-cerrar-sesión) | Cerrar sesión | `identidad` | 1 |
| [CU-03](#cu-03-recuperar-contraseña) | Recuperar contraseña | `identidad` | 1 |
| [CU-04](#cu-04-cambiar-contraseña) | Cambiar contraseña | `identidad` | 1 |
| [CU-05](#cu-05-gestionar-usuarios-internos) | Gestionar usuarios internos | `identidad` | 1 |
| [CU-06](#cu-06-activar-cuenta-de-tutor-en-su-primer-ingreso) | Activar cuenta de tutor en su primer ingreso | `identidad` | 1 |
| [CU-07](#cu-07-gestionar-la-gestión-académica-y-sus-periodos) | Gestionar la gestión académica y sus periodos | `academico` | 1 |
| [CU-08](#cu-08-gestionar-niveles-cursos-y-paralelos) | Gestionar niveles, cursos y paralelos | `academico` | 1 |
| [CU-09](#cu-09-gestionar-materias) | Gestionar materias | `academico` | 1 |
| [CU-10](#cu-10-asignar-docentes-a-curso-y-materia) | Asignar docentes a curso y materia | `academico` | 1 |
| [CU-11](#cu-11-gestionar-el-horario-de-clases-por-bloques) | Gestionar el horario de clases por bloques | `academico` | 1 |
| [CU-12](#cu-12-gestionar-alumnos) | Gestionar alumnos | `academico` | 1 |
| [CU-13](#cu-13-gestionar-tutores-y-vincularlos-con-alumnos) | Gestionar tutores y vincularlos con alumnos | `academico` | 1 |
| [CU-14](#cu-14-importar-alumnos-tutores-cursos-y-horario-desde-excel) | Importar alumnos, tutores, cursos y horario desde Excel | `academico` | 1 |
| [CU-15](#cu-15-configurar-datos-y-parámetros-del-colegio) | Configurar datos y parámetros del colegio | `configuracion` | 1 |
| [CU-16](#cu-16-configurar-el-enlace-externo) | Configurar el enlace externo | `configuracion` | 1 |
| [CU-17](#cu-17-abrir-el-enlace-externo) | Abrir el enlace externo | `configuracion` | 1 |
| [CU-18](#cu-18-consultar-las-listas-pendientes-del-día) | Consultar las listas pendientes del día | `asistencia` | 1 |
| [CU-19](#cu-19-registrar-la-asistencia-de-una-clase) | Registrar la asistencia de una clase | `asistencia` | 1 |
| [CU-20](#cu-20-corregir-un-registro-de-asistencia) | Corregir un registro de asistencia | `asistencia` | 1 |
| [CU-21](#cu-21-registrar-una-licencia) | Registrar una licencia | `asistencia` | 1 |
| [CU-22](#cu-22-registrar-una-tarea-no-hecha) | Registrar una tarea no hecha | `tareas` | 1 |
| [CU-23](#cu-23-anular-una-tarea-no-hecha-registrada-por-error) | Anular una tarea no hecha registrada por error | `tareas` | 1 |
| [CU-24](#cu-24-consultar-el-kardex-de-un-alumno) | Consultar el kardex de un alumno | `kardex` | 1 |
| [CU-25](#cu-25-imprimir-o-exportar-el-kardex-a-pdf) | Imprimir o exportar el kardex a PDF | `kardex` | 1 |
| [CU-26](#cu-26-registrar-el-celular-para-recibir-avisos) | Registrar el celular para recibir avisos | `notificaciones` | 1 |
| [CU-27](#cu-27-enviar-aviso-inmediato-de-falta-atraso-o-tarea-no-hecha) | Enviar aviso inmediato de falta, atraso o tarea no hecha | `notificaciones` | 1 |
| [CU-28](#cu-28-enviar-aviso-de-corrección) | Enviar aviso de corrección | `notificaciones` | 1 |
| [CU-29](#cu-29-consultar-los-avisos-recibidos-de-cada-hijo) | Consultar los avisos recibidos de cada hijo | `notificaciones` | 1 |
| [CU-30](#cu-30-redactar-y-enviar-un-comunicado) | Redactar y enviar un comunicado | `comunicados` | 2 |
| [CU-31](#cu-31-leer-y-confirmar-un-comunicado) | Leer y confirmar un comunicado | `comunicados` | 2 |
| [CU-32](#cu-32-consultar-quién-leyó-un-comunicado) | Consultar quién leyó un comunicado | `comunicados` | 2 |
| [CU-33](#cu-33-programar-una-entrevista-con-fecha-y-horario) | Programar una entrevista con fecha y horario | `reuniones` | 2 |
| [CU-34](#cu-34-confirmar-una-entrevista-o-pedir-otra-fecha) | Confirmar una entrevista o pedir otra fecha | `reuniones` | 2 |
| [CU-35](#cu-35-solicitar-una-reunión) | Solicitar una reunión | `reuniones` | 2 |
| [CU-36](#cu-36-responder-una-solicitud-de-reunión) | Responder una solicitud de reunión | `reuniones` | 2 |
| [CU-37](#cu-37-enviar-avisos-de-comunicados-y-entrevistas) | Enviar avisos de comunicados y entrevistas | `notificaciones` | 2 |
| [CU-38](#cu-38-consultar-la-vista-general-del-colegio) | Consultar la vista general del colegio | Varios | 2 |
| [CU-39](#cu-39-relevar-la-lista-de-faltantes-del-primer-periodo) | Relevar la lista de faltantes del primer periodo | `asistencia` | 1 |
| [CU-40](#cu-40-solicitar-la-baja-de-la-cuenta) | Solicitar la baja de la cuenta | `identidad` | 2 |
| [CU-41](#cu-41-atender-una-solicitud-de-baja-de-cuenta) | Atender una solicitud de baja de cuenta | `identidad` | 2 |
| [CU-42](#cu-42-registrar-una-llamada-de-atención-o-una-felicitación) | Registrar una llamada de atención o una felicitación | `observaciones` | 2 |
| [CU-43](#cu-43-anular-una-llamada-de-atención-o-una-felicitación) | Anular una llamada de atención o una felicitación | `observaciones` | 2 |
| [CU-44](#cu-44-consultar-el-reporte-de-sesiones-y-accesos) | Consultar el reporte de sesiones y accesos | `identidad` | Futura |

Los casos nuevos (CU-39 a CU-44) se describen dentro de la sección de su módulo.

---

# Módulo `identidad`

## CU-01 Iniciar sesión

**Actor principal:** Todos · **Módulo:** `identidad` · **Fase:** 1

Una persona ingresa a la app o al panel web con su usuario y contraseña, y el sistema le muestra solo lo que su rol le permite. La misma cuenta puede tener sesión abierta en varios dispositivos, hasta el máximo que define el colegio (RN-07).

**Precondiciones**
- La persona tiene una cuenta activa.

**Flujo principal**
1. La persona ingresa su usuario y contraseña.
2. El sistema valida las credenciales.
3. El sistema cuenta las sesiones abiertas de la cuenta y verifica que no alcancen el máximo de dispositivos (parámetro de CU-15).
4. El sistema abre una sesión para ese dispositivo y guarda los datos que pide RN-13: IP real del cliente, plataforma, dispositivo, sistema operativo, versión de la app o navegador, y los roles de la persona en ese momento.
5. El sistema emite un token JWT con los roles de la persona y el identificador de la sesión.
6. El sistema muestra la pantalla de inicio que corresponde a su rol.

En todos los casos, exitosos o no, el sistema registra el intento de ingreso con su resultado, la IP y el dispositivo (RN-13). Nunca guarda la contraseña escrita.

**Flujos alternativos**
- **2a. Credenciales incorrectas:** el sistema muestra un mensaje genérico, sin indicar cuál dato falló.
- **2b. Cuenta desactivada o dada de baja:** el sistema rechaza el ingreso.
- **2c. Tutor en su primer ingreso:** continúa con CU-06.
- **1a. Olvidó su contraseña:** continúa con CU-03.
- **3a. Se alcanzó el máximo de dispositivos:** el sistema muestra los dispositivos con sesión abierta y su último uso. *Propuesta:* la persona puede cerrar la sesión de uno de ellos para ingresar en el actual. Si no cierra ninguna, no se abre la sesión.
- **1b. IP bloqueada por muchos intentos fallidos:** *Propuesta:* si desde esa IP hubo demasiados intentos fallidos en poco tiempo (por ejemplo, 10 en 5 minutos), el sistema rechaza el ingreso por unos minutos sin validar las credenciales, y registra el intento como `IP_BLOQUEADA`.

**Postcondiciones**
- La persona tiene una sesión válida en ese dispositivo, contada dentro del límite.

```mermaid
flowchart LR
    T["👤 Todos los roles"]
    subgraph identidad
        CU01(["CU-01 Iniciar sesión"])
        CU03(["CU-03 Recuperar contraseña"])
        CU06(["CU-06 Activar cuenta de tutor"])
        SES[("Sesiones abiertas")]
    end
    subgraph configuracion
        PAR[["Máximo de dispositivos"]]
    end
    T --> CU01
    CU03 -.->|«extend»| CU01
    CU06 -.->|«extend»| CU01
    CU01 -.->|cuenta y abre| SES
    CU01 -.->|consulta| PAR
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant APP as App / Panel
    participant ID as identidad
    participant CFG as configuracion
    U->>APP: Ingresa usuario y contraseña
    APP->>ID: POST /auth/login con datos del dispositivo
    ID->>ID: Toma la IP real del cliente que informa Nginx
    ID->>ID: Valida credenciales y estado de la cuenta
    Note over ID: En todos los casos registra el intento<br/>con resultado, IP y dispositivo
    alt Credenciales válidas y cuenta activa
        ID->>CFG: Máximo de dispositivos por usuario
        CFG-->>ID: Límite
        ID->>ID: Cuenta las sesiones abiertas
        alt Por debajo del límite
            ID->>ID: Abre la sesión con IP, dispositivo y roles
            ID-->>APP: Token JWT con roles e id de sesión
            APP-->>U: Pantalla de inicio según su rol
        else Límite alcanzado
            ID-->>APP: 409 con los dispositivos abiertos
            APP-->>U: Elegir una sesión para cerrar (propuesta)
            opt Cierra otra sesión
                U->>APP: Cerrar sesión de otro dispositivo
                APP->>ID: Cerrar esa sesión y reintentar el ingreso
                ID-->>APP: Token JWT con roles e id de sesión
                APP-->>U: Pantalla de inicio según su rol
            end
        end
    else Tutor en su primer ingreso
        ID-->>APP: Cuenta pendiente de activación
        APP-->>U: Continúa en CU-06
    else Credenciales incorrectas o cuenta desactivada
        ID-->>APP: 401 con mensaje genérico
        APP-->>U: No se pudo iniciar sesión
    end
```

## CU-02 Cerrar sesión

**Actor principal:** Todos · **Módulo:** `identidad` · **Fase:** 1

La persona termina su sesión en el dispositivo que está usando.

**Precondiciones**
- La sesión está iniciada.

**Flujo principal**
1. La persona elige "Cerrar sesión".
2. El sistema cierra la sesión de ese dispositivo y el token deja de ser válido. Así se libera un lugar dentro del máximo de dispositivos (RN-07).
3. Si es un padre de familia, el sistema da de baja ese dispositivo para los avisos push (registrado en CU-26).
4. El sistema vuelve a la pantalla de ingreso.

**Flujos alternativos**
- **1a. Cerrar la sesión de otro dispositivo:** desde su perfil, la persona ve sus sesiones abiertas y cierra la de un equipo perdido o que ya no usa. Esto también ocurre desde CU-01, cuando se alcanzó el límite.

**Postcondiciones**
- El dispositivo ya no tiene acceso ni recibe avisos de esa cuenta.

*Propuesta:* el paso 3 evita que un celular prestado o cambiado siga recibiendo avisos.

```mermaid
flowchart LR
    T["👤 Todos los roles"]
    subgraph identidad
        CU02(["CU-02 Cerrar sesión"])
    end
    subgraph notificaciones
        DIS[("Dispositivos registrados")]
    end
    T --> CU02
    CU02 -.->|dar de baja dispositivo| DIS
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant APP as App / Panel
    participant ID as identidad
    participant NOT as notificaciones
    U->>APP: Cerrar sesión
    opt Es padre de familia
        APP->>NOT: Dar de baja el dispositivo
        NOT-->>APP: Dispositivo eliminado
    end
    APP->>ID: POST /auth/logout
    ID->>ID: Marca la sesión como cerrada, libera un lugar del límite
    ID-->>APP: Sesión cerrada
    APP->>APP: Borra el token guardado
    APP-->>U: Pantalla de ingreso
```

## CU-03 Recuperar contraseña

**Actor principal:** Todos · **Actor secundario:** Servidor de correo · **Módulo:** `identidad` · **Fase:** 1

La persona que olvidó su contraseña define una nueva usando un enlace que recibe por correo.

**Precondiciones**
- La cuenta tiene un correo registrado.

**Flujo principal**
1. La persona elige "Olvidé mi contraseña" e ingresa su correo.
2. El sistema genera un enlace de un solo uso, con vencimiento, y lo envía por correo.
3. La persona abre el enlace y escribe la nueva contraseña.
4. El sistema valida las reglas de contraseña y la guarda.

**Flujos alternativos**
- **1a. Correo no registrado:** el sistema muestra el mismo mensaje que en el caso exitoso, para no revelar qué correos existen.
- **3a. Enlace vencido o ya usado:** el sistema pide iniciar el proceso de nuevo.

**Postcondiciones**
- La contraseña anterior deja de funcionar.

```mermaid
flowchart LR
    T["👤 Todos los roles"]
    MAIL["✉️ Servidor de correo"]
    subgraph identidad
        CU03(["CU-03 Recuperar contraseña"])
        CU01(["CU-01 Iniciar sesión"])
    end
    T --> CU03
    CU03 --> MAIL
    CU03 -.->|«extend»| CU01
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant APP as App / Panel
    participant ID as identidad
    participant MAIL as Servidor de correo
    U->>APP: Olvidé mi contraseña, ingresa su correo
    APP->>ID: Solicitar recuperación
    opt El correo está registrado
        ID->>ID: Genera enlace de un solo uso con vencimiento
        ID->>MAIL: Envía el enlace
        MAIL-->>U: Correo con el enlace
    end
    ID-->>APP: Mensaje genérico de envío
    U->>APP: Abre el enlace y escribe la nueva contraseña
    APP->>ID: Guardar nueva contraseña con el enlace
    alt Enlace válido y contraseña cumple las reglas
        ID-->>APP: Contraseña actualizada
        APP-->>U: Ya puede iniciar sesión
    else Enlace vencido o usado
        ID-->>APP: Enlace inválido
        APP-->>U: Debe iniciar el proceso de nuevo
    end
```

## CU-04 Cambiar contraseña

**Actor principal:** Todos · **Módulo:** `identidad` · **Fase:** 1

La persona cambia su contraseña desde su perfil.

**Flujo principal**
1. La persona ingresa su contraseña actual y la nueva dos veces.
2. El sistema verifica la contraseña actual.
3. El sistema valida las reglas de la nueva contraseña y la guarda.

**Flujos alternativos**
- **2a. Contraseña actual incorrecta:** el sistema rechaza el cambio.
- **3a. La nueva no cumple las reglas o no coincide:** el sistema indica el problema.

**Postcondiciones**
- La nueva contraseña queda vigente y el cambio queda auditado.

```mermaid
flowchart LR
    T["👤 Todos los roles"]
    subgraph identidad
        CU04(["CU-04 Cambiar contraseña"])
    end
    T --> CU04
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant APP as App / Panel
    participant ID as identidad
    U->>APP: Contraseña actual y nueva dos veces
    APP->>ID: Cambiar contraseña
    ID->>ID: Verifica la actual y las reglas de la nueva
    alt Todo correcto
        ID->>ID: Guarda y audita el cambio
        ID-->>APP: Contraseña cambiada
        APP-->>U: Confirmación
    else Actual incorrecta o nueva inválida
        ID-->>APP: Error con el motivo
        APP-->>U: Indica el problema
    end
```

## CU-05 Gestionar usuarios internos

**Actor principal:** Administrativo · **Módulo:** `identidad` · **Fase:** 1

El administrativo crea y mantiene las cuentas de profesores, regente, dirección y administrativos.

**Flujo principal**
1. El administrativo abre la lista de usuarios internos.
2. Crea un usuario con nombre, correo y rol, o edita uno existente.
3. El sistema valida que el correo no esté repetido y guarda.
4. El sistema envía al usuario sus datos de ingreso o un enlace para definir su contraseña.

**Flujos alternativos**
- **2a. Desactivar un usuario:** la cuenta deja de poder ingresar, pero no se borra, para conservar la auditoría de lo que registró.
- **2b. Restablecer contraseña:** el sistema envía un enlace como en CU-03.

**Postcondiciones**
- El usuario puede ingresar con su rol. Un profesor necesita además asignaciones (CU-10) para ver cursos.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    MAIL["✉️ Servidor de correo"]
    subgraph identidad
        CU05(["CU-05 Gestionar usuarios internos"])
    end
    subgraph academico
        CU10(["CU-10 Asignar docentes"])
    end
    ADM --> CU05
    CU05 --> MAIL
    CU10 -.->|requiere profesor creado| CU05
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ID as identidad
    participant MAIL as Servidor de correo
    ADM->>PAN: Nuevo usuario con nombre, correo y rol
    PAN->>ID: Crear usuario interno
    ID->>ID: Valida correo no repetido
    alt Datos válidos
        ID->>ID: Guarda usuario con su rol
        ID->>MAIL: Enlace para definir contraseña
        ID-->>PAN: Usuario creado
        PAN-->>ADM: Confirmación
    else Correo repetido
        ID-->>PAN: Error de duplicado
        PAN-->>ADM: Indica el problema
    end
    opt Desactivar usuario
        ADM->>PAN: Desactivar
        PAN->>ID: Marcar cuenta como inactiva
        ID-->>PAN: Cuenta desactivada, registros conservados
    end
```

## CU-06 Activar cuenta de tutor en su primer ingreso

**Actor principal:** Padre de familia · **Módulo:** `identidad` · **Fase:** 1

El padre o tutor, ya registrado por el colegio, activa su cuenta y define su propia contraseña.

**Precondiciones**
- El tutor fue registrado y vinculado a al menos un alumno (CU-13 o CU-14).

**Flujo principal**
1. El tutor ingresa en la app con la credencial inicial que le dio el colegio.
2. El sistema detecta que la cuenta no está activada.
3. El tutor confirma sus datos y define su contraseña.
4. El sistema activa la cuenta y muestra a sus hijos vinculados.
5. La app le ofrece registrar el celular para recibir avisos (CU-26).

**Flujos alternativos**
- **1a. Credencial inicial incorrecta o vencida:** el tutor debe pedirla de nuevo al colegio.

**Postcondiciones**
- La cuenta del tutor está activa.

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    subgraph identidad
        CU06(["CU-06 Activar cuenta de tutor"])
        CU01(["CU-01 Iniciar sesión"])
    end
    subgraph notificaciones
        CU26(["CU-26 Registrar el celular"])
    end
    PAD --> CU06
    CU06 -.->|«extend»| CU01
    CU06 -.->|«include»| CU26
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant ID as identidad
    participant ACA as academico
    participant NOT as notificaciones
    PAD->>APP: Ingresa con la credencial inicial
    APP->>ID: POST /auth/login
    ID-->>APP: Cuenta pendiente de activación
    APP-->>PAD: Confirmar datos y definir contraseña
    PAD->>APP: Datos confirmados y nueva contraseña
    APP->>ID: Activar cuenta
    ID->>ID: Guarda contraseña y activa la cuenta
    ID-->>APP: Token JWT
    APP->>ACA: Consultar hijos vinculados
    ACA-->>APP: Lista de hijos
    APP-->>PAD: Pantalla de inicio con sus hijos
    APP->>NOT: Registrar el celular (CU-26)
```

## CU-40 Solicitar la baja de la cuenta

**Actor principal:** Padre de familia · **Módulo:** `identidad` · **Fase:** 2

El padre o tutor pide al colegio que dé de baja su cuenta en la agenda (RN-01).

**Precondiciones**
- La cuenta del tutor está activa.
- No tiene otra solicitud de baja pendiente.

**Flujo principal**
1. El tutor elige "Dar de baja mi cuenta" en su perfil.
2. El sistema explica las consecuencias: no podrá ingresar ni recibirá avisos de sus hijos.
3. El tutor escribe el motivo, que es opcional, y confirma con su contraseña.
4. El sistema guarda la solicitud como pendiente y avisa a los administrativos.

**Flujos alternativos**
- **3a. Contraseña incorrecta:** el sistema no registra la solicitud.
- **4a. Cancelar la solicitud:** mientras está pendiente, el tutor puede cancelarla.

**Postcondiciones**
- La cuenta sigue activa hasta que un administrativo atienda la solicitud (CU-41).

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    ADM["👤 Administrativo"]
    subgraph identidad
        CU40(["CU-40 Solicitar la baja de la cuenta"])
        CU41(["CU-41 Atender solicitud de baja"])
    end
    PAD --> CU40
    ADM --> CU41
    CU41 -.->|responde a| CU40
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant ID as identidad
    participant MAIL as Servidor de correo
    PAD->>APP: Dar de baja mi cuenta
    APP-->>PAD: Consecuencias de la baja
    PAD->>APP: Motivo opcional y contraseña
    APP->>ID: Solicitar baja
    ID->>ID: Verifica la contraseña y que no haya otra pendiente
    alt Datos válidos
        ID->>ID: Guarda la solicitud como pendiente
        ID->>MAIL: Aviso a los administrativos
        ID-->>APP: Solicitud registrada
        APP-->>PAD: El colegio atenderá su solicitud
    else Contraseña incorrecta o ya hay una pendiente
        ID-->>APP: Error con el motivo
        APP-->>PAD: Indica el problema
    end
```

## CU-41 Atender una solicitud de baja de cuenta

**Actor principal:** Administrativo · **Actor secundario:** Servidor de correo · **Módulo:** `identidad` · **Fase:** 2

El administrativo aprueba o rechaza la solicitud de baja de un tutor (RN-01).

**Precondiciones**
- Hay una solicitud pendiente (CU-40).

**Flujo principal**
1. El administrativo abre la lista de solicitudes pendientes.
2. Revisa la solicitud: el tutor, sus hijos vinculados y el motivo.
3. Elige "Aprobar".
4. El sistema desactiva la cuenta, cierra todas sus sesiones y publica `CuentaDadaDeBaja`.
5. `notificaciones` da de baja los dispositivos del tutor y deja de enviarle avisos.
6. El sistema informa al tutor por correo.

**Flujos alternativos**
- **2a. Un hijo quedaría sin tutores activos:** el sistema lo advierte antes de aprobar, para que el colegio registre otro tutor (CU-13).
- **3a. Rechazar:** el administrativo indica el motivo, la cuenta sigue activa y el tutor recibe el motivo por correo.

**Postcondiciones**
- La cuenta no se borra: queda desactivada y conserva los vínculos con sus hijos, las lecturas de comunicados y la auditoría.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    MAIL["✉️ Servidor de correo"]
    subgraph identidad
        CU41(["CU-41 Atender solicitud de baja"])
        CU40(["CU-40 Solicitar la baja"])
    end
    subgraph notificaciones
        DIS[("Dispositivos registrados")]
    end
    EV{{"CuentaDadaDeBaja"}}
    ADM --> CU41
    CU41 -.->|requiere| CU40
    CU41 --> MAIL
    CU41 -.->|publica| EV
    EV -.->|dar de baja dispositivos| DIS
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ID as identidad
    participant ACA as academico
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    participant MAIL as Servidor de correo
    ADM->>PAN: Abre las solicitudes pendientes
    PAN->>ID: Listar solicitudes de baja
    ID-->>PAN: Solicitudes
    ADM->>PAN: Elige una solicitud
    PAN->>ACA: Hijos del tutor y sus otros tutores activos
    ACA-->>PAN: Hijos y tutores
    opt Algún hijo quedaría sin tutores activos
        PAN-->>ADM: Advertencia
    end
    alt Aprobar
        ADM->>PAN: Aprobar
        PAN->>ID: Aprobar baja
        ID->>ID: Desactiva la cuenta y cierra sus sesiones
        ID->>BUS: CuentaDadaDeBaja
        ID->>MAIL: Aviso de baja al tutor
        ID-->>PAN: Cuenta dada de baja
        BUS->>NOT: Da de baja sus dispositivos
    else Rechazar
        ADM->>PAN: Motivo del rechazo
        PAN->>ID: Rechazar solicitud
        ID->>MAIL: Motivo del rechazo al tutor
        ID-->>PAN: Solicitud rechazada
    end
```

## CU-44 Consultar el reporte de sesiones y accesos

**Actor principal:** Administrativo (*propuesta*) · **Módulo:** `identidad` · **Fase:** Futura (los datos se capturan desde la fase 1)

El usuario autorizado consulta cuántos usuarios están conectados, desde qué dispositivos e IP lo hacen y con qué rol, para detectar uso anormal o ataques (RN-13).

**Precondiciones**
- CU-01 ya registra las sesiones y los intentos de ingreso con IP, dispositivo y rol.

**Flujo principal**
1. El usuario abre "Sesiones y accesos" en el panel web.
2. El sistema muestra un resumen:
   - Usuarios conectados ahora (sesión abierta con uso en los últimos 15 minutos, *propuesta*), en total y por rol y plataforma.
   - Sesiones abiertas por tipo de dispositivo, sistema operativo y versión de la app.
   - Intentos de ingreso de las últimas 24 horas, exitosos y fallidos.
3. El usuario filtra por rango de fechas, rol, plataforma, IP o usuario.
4. El sistema muestra el detalle de sesiones: usuario, rol, dispositivo, IP de inicio y última IP, apertura, último uso y cierre.

**Flujos alternativos**
- **2a. Posible ataque:** el sistema resalta las IP con muchos intentos fallidos, las IP desde las que se prueban muchos usuarios distintos y los usuarios con muchos intentos fallidos desde IP distintas.
- **4a. Cerrar una sesión sospechosa:** el usuario cierra una sesión desde el reporte y queda en la auditoría (*propuesta*).
- **4b. Exportar:** el usuario descarga el detalle filtrado en CSV (*propuesta*).

**Postcondiciones**
- La consulta y las exportaciones quedan en la auditoría, porque el reporte muestra datos personales (IP y dispositivo).

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph identidad
        CU44(["CU-44 Reporte de sesiones y accesos"])
        CU01(["CU-01 Iniciar sesión"])
        SES[("Sesiones")]
        INT[("Intentos de ingreso")]
    end
    ADM --> CU44
    CU01 -.->|registra| SES
    CU01 -.->|registra| INT
    CU44 -.->|consulta| SES
    CU44 -.->|consulta| INT
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ID as identidad
    ADM->>PAN: Abre Sesiones y accesos
    PAN->>ID: Resumen de sesiones e intentos
    ID->>ID: Verifica el rol autorizado
    ID->>ID: Cuenta conectados ahora por rol y plataforma
    ID->>ID: Agrupa intentos de las últimas 24 horas por resultado e IP
    ID-->>PAN: Resumen con IP sospechosas resaltadas
    PAN-->>ADM: Panel de sesiones y accesos
    ADM->>PAN: Filtra por fechas, rol, plataforma, IP o usuario
    PAN->>ID: Detalle paginado de sesiones
    ID->>ID: Registra la consulta en auditoría
    ID-->>PAN: Sesiones con usuario, rol, dispositivo e IP
    PAN-->>ADM: Detalle
    opt Cerrar una sesión sospechosa (propuesta)
        ADM->>PAN: Cerrar sesión
        PAN->>ID: Cerrar sesión desde el reporte
        ID-->>PAN: Sesión cerrada y auditada
    end
```

---

# Módulo `academico`

## CU-07 Gestionar la gestión académica y sus periodos

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo crea el año escolar (gestión) y sus periodos, y marca cuál está vigente.

**Flujo principal**
1. El administrativo crea una gestión con su año y fechas de inicio y fin.
2. Define los periodos (por ejemplo, trimestres) con sus fechas.
3. El sistema valida que los periodos no se superpongan y estén dentro de la gestión.
4. El administrativo marca la gestión como vigente.

**Flujos alternativos**
- **4a. Ya hay otra gestión vigente:** el sistema pide cerrarla primero.
- **Cerrar una gestión:** queda en modo lectura; sus registros siguen visibles en el kardex.

**Postcondiciones**
- Cursos, horarios y asistencia se registran dentro de la gestión vigente.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU07(["CU-07 Gestionar gestión y periodos"])
        CU08(["CU-08 Niveles, cursos y paralelos"])
    end
    ADM --> CU07
    CU08 -.->|requiere gestión vigente| CU07
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    ADM->>PAN: Nueva gestión con año y fechas
    PAN->>ACA: Crear gestión
    ACA-->>PAN: Gestión creada
    ADM->>PAN: Define los periodos
    PAN->>ACA: Guardar periodos
    ACA->>ACA: Valida que no se superpongan y estén dentro de la gestión
    ACA-->>PAN: Periodos guardados
    ADM->>PAN: Marcar como vigente
    PAN->>ACA: Activar gestión
    alt No hay otra gestión vigente
        ACA-->>PAN: Gestión vigente
        PAN-->>ADM: Confirmación
    else Ya hay otra vigente
        ACA-->>PAN: Debe cerrar la anterior
        PAN-->>ADM: Indica el problema
    end
```

## CU-08 Gestionar niveles, cursos y paralelos

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo define la estructura del colegio: niveles (inicial, primaria, secundaria), cursos y paralelos.

**Precondiciones**
- Existe una gestión vigente (CU-07).

**Flujo principal**
1. El administrativo crea o edita un nivel.
2. Dentro del nivel, crea los cursos.
3. Dentro de cada curso, crea los paralelos (A, B, C…).
4. El sistema valida que no haya nombres repetidos y guarda.

**Flujos alternativos**
- **Eliminar un paralelo con alumnos:** el sistema no lo permite; primero se cambia de curso a los alumnos (CU-12).

**Postcondiciones**
- Los paralelos quedan disponibles para asignar docentes, horario y alumnos.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU08(["CU-08 Niveles, cursos y paralelos"])
        CU07(["CU-07 Gestión y periodos"])
    end
    ADM --> CU08
    CU08 -.->|requiere| CU07
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    ADM->>PAN: Crea o edita un nivel
    PAN->>ACA: Guardar nivel
    ACA-->>PAN: Nivel guardado
    ADM->>PAN: Agrega cursos al nivel
    PAN->>ACA: Guardar cursos
    ACA-->>PAN: Cursos guardados
    ADM->>PAN: Agrega paralelos a cada curso
    PAN->>ACA: Guardar paralelos
    ACA->>ACA: Valida nombres no repetidos en la gestión vigente
    ACA-->>PAN: Paralelos guardados
    opt Eliminar un paralelo
        ADM->>PAN: Eliminar paralelo
        PAN->>ACA: Eliminar
        alt Sin alumnos
            ACA-->>PAN: Eliminado
        else Con alumnos
            ACA-->>PAN: Rechazado, primero cambiar de curso a los alumnos
        end
    end
```

## CU-09 Gestionar materias

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo mantiene el catálogo de materias que se dictan.

**Flujo principal**
1. El administrativo crea o edita una materia con su nombre y nivel.
2. El sistema valida que no esté repetida en el mismo nivel y guarda.

**Flujos alternativos**
- **Desactivar una materia con registros:** se desactiva en lugar de borrarse, para no perder el historial.

**Postcondiciones**
- La materia está disponible para asignar docentes (CU-10) y armar el horario (CU-11).

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU09(["CU-09 Gestionar materias"])
    end
    ADM --> CU09
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    ADM->>PAN: Nueva materia con nombre y nivel
    PAN->>ACA: Guardar materia
    ACA->>ACA: Valida que no esté repetida en el nivel
    alt Válida
        ACA-->>PAN: Materia guardada
        PAN-->>ADM: Confirmación
    else Repetida
        ACA-->>PAN: Error de duplicado
        PAN-->>ADM: Indica el problema
    end
    opt Desactivar materia con registros
        ADM->>PAN: Desactivar
        PAN->>ACA: Marcar como inactiva
        ACA-->>PAN: Desactivada, historial conservado
    end
```

## CU-10 Asignar docentes a curso y materia

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo indica qué profesor dicta cada materia en cada paralelo. Esta asignación define lo que el profesor puede ver y registrar.

**Precondiciones**
- Existen el profesor (CU-05), el paralelo (CU-08) y la materia (CU-09).

**Flujo principal**
1. El administrativo elige un paralelo y una materia.
2. Selecciona al profesor.
3. El sistema guarda la asignación para la gestión vigente.

**Flujos alternativos**
- **Cambio de profesor a mitad de año:** se cierra la asignación anterior con fecha y se crea una nueva; los registros pasados conservan a su autor.

**Postcondiciones**
- El evaluador de permisos de `identidad` habilita al profesor sobre ese paralelo y materia.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU10(["CU-10 Asignar docentes"])
        CU08(["CU-08 Paralelos"])
        CU09(["CU-09 Materias"])
    end
    subgraph identidad
        CU05(["CU-05 Usuarios internos"])
        PER[["Evaluador de permisos"]]
    end
    ADM --> CU10
    CU10 -.->|requiere| CU08
    CU10 -.->|requiere| CU09
    CU10 -.->|requiere| CU05
    PER -.->|consulta asignaciones| CU10
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    participant ID as identidad
    ADM->>PAN: Elige paralelo y materia
    PAN->>ID: Listar profesores activos
    ID-->>PAN: Profesores
    ADM->>PAN: Selecciona al profesor
    PAN->>ACA: Crear asignación en la gestión vigente
    opt La materia ya tenía otro profesor
        ACA->>ACA: Cierra la asignación anterior con fecha
    end
    ACA-->>PAN: Asignación guardada
    PAN-->>ADM: Confirmación
    Note over ID,ACA: Desde ahora el evaluador de permisos<br/>habilita al profesor sobre ese paralelo y materia
```

## CU-11 Gestionar el horario de clases por bloques

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo arma el horario semanal de cada paralelo en bloques (día, hora de inicio y fin, materia y profesor). El horario determina qué listas de asistencia hay que pasar cada día.

**Precondiciones**
- Existen las asignaciones docentes (CU-10).

**Flujo principal**
1. El administrativo define los bloques horarios del colegio.
2. Para cada paralelo, asigna una materia a cada bloque de cada día.
3. El sistema toma el profesor desde la asignación (CU-10).
4. El sistema valida que un profesor no tenga dos clases en el mismo bloque y guarda.

**Flujos alternativos**
- **4a. Choque de horario:** el sistema muestra el conflicto y no guarda ese bloque.

**Postcondiciones**
- CU-18 puede calcular las listas pendientes del día.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU11(["CU-11 Gestionar horario por bloques"])
        CU10(["CU-10 Asignar docentes"])
    end
    subgraph asistencia
        CU18(["CU-18 Listas pendientes del día"])
    end
    ADM --> CU11
    CU11 -.->|«include»| CU10
    CU18 -.->|consulta horario| CU11
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    ADM->>PAN: Define los bloques horarios del colegio
    PAN->>ACA: Guardar bloques
    ACA-->>PAN: Bloques guardados
    ADM->>PAN: Asigna una materia a un bloque de un paralelo
    PAN->>ACA: Guardar bloque del horario
    ACA->>ACA: Toma el profesor desde la asignación (CU-10)
    ACA->>ACA: Verifica choques del profesor en ese bloque
    alt Sin choque
        ACA-->>PAN: Bloque guardado
        PAN-->>ADM: Horario actualizado
    else Choque de horario
        ACA-->>PAN: Conflicto con otra clase del profesor
        PAN-->>ADM: Muestra el conflicto
    end
```

## CU-12 Gestionar alumnos

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo da de alta, da de baja y cambia de curso a los alumnos. Cada alumno se identifica con su código único: un número entero que el colegio administra en otro sistema y que la agenda no genera (RN-09).

**Flujo principal**
1. El administrativo busca al alumno o elige "Nuevo alumno".
2. Ingresa o edita sus datos y su paralelo. En el alta, el código del estudiante es obligatorio y se copia del sistema del colegio.
3. El sistema valida que el código no esté repetido y guarda.
4. El sistema publica el evento `AlumnoActualizado`.

**Flujos alternativos**
- **2c. El código ya existe:** el sistema rechaza el alta y muestra al alumno que tiene ese código. El código no se puede editar después del alta, porque es la clave que usan el kardex y los demás módulos.
- **2a. Baja:** el alumno deja de aparecer en las listas desde la fecha de baja; su kardex se conserva.
- **2b. Cambio de curso:** el alumno pasa al nuevo paralelo desde una fecha; sus registros anteriores siguen en su kardex.

**Postcondiciones**
- Las listas de asistencia reflejan el cambio.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU12(["CU-12 Gestionar alumnos"])
    end
    subgraph otros["Módulos que escuchan"]
        EV{{"AlumnoActualizado"}}
    end
    ADM --> CU12
    CU12 -.->|publica| EV
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    participant BUS as Registro de eventos
    ADM->>PAN: Nuevo alumno, baja o cambio de curso
    PAN->>ACA: Guardar alumno con su código del colegio
    ACA->>ACA: Valida que el código no esté repetido
    alt Alta o edición
        ACA->>ACA: Guarda datos y paralelo
    else Baja
        ACA->>ACA: Registra fecha de baja, conserva su historial
    else Cambio de curso
        ACA->>ACA: Cambia de paralelo desde una fecha
    end
    ACA->>BUS: Publica AlumnoActualizado en la misma transacción
    ACA-->>PAN: Alumno guardado
    PAN-->>ADM: Confirmación
```

## CU-13 Gestionar tutores y vincularlos con alumnos

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo registra a los padres o tutores y los vincula con sus hijos. Un alumno puede tener varios tutores y un tutor varios hijos.

**Flujo principal**
1. El administrativo abre la tabla de tutores. La tabla es paginada (RN-06): muestra una página por vez, con búsqueda por documento, nombre o código de estudiante, y el total de resultados.
2. Registra al tutor con nombre, documento, correo y celular, o lo busca si ya existe.
3. Lo vincula con uno o más alumnos por su código de estudiante, indicando el parentesco.
4. El sistema crea la cuenta del tutor en `identidad`, pendiente de activación.
5. El sistema publica el evento `TutorVinculado`.

**Flujos alternativos**
- **1a. Cambiar de página o de orden:** el sistema trae solo la página pedida desde el servidor. *Propuesta:* 20 filas por página, ordenadas por apellido.
- **2a. El tutor ya existe (por ejemplo, tiene otro hijo en el colegio):** solo se agrega el vínculo.
- **3a. Desvincular:** el tutor deja de ver al alumno y de recibir sus avisos.
- **3b. Código de estudiante inexistente:** el sistema no crea el vínculo e indica el problema.

**Postcondiciones**
- El tutor puede activar su cuenta (CU-06) y recibirá los avisos del alumno.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU13(["CU-13 Gestionar tutores y vínculos"])
        CU12(["CU-12 Gestionar alumnos"])
    end
    subgraph identidad
        CTA[["Cuenta de tutor pendiente"]]
    end
    EV{{"TutorVinculado"}}
    ADM --> CU13
    CU13 -.->|requiere alumno| CU12
    CU13 --> CTA
    CU13 -.->|publica| EV
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant ACA as academico
    participant ID as identidad
    participant BUS as Registro de eventos
    ADM->>PAN: Abre la tabla de tutores
    PAN->>ACA: GET /tutores?pagina=0&tamanio=20&buscar=
    ACA-->>PAN: Página de tutores y total de resultados
    ADM->>PAN: Busca al tutor por documento
    PAN->>ACA: Buscar tutor (paginado)
    alt El tutor no existe
        ACA-->>PAN: No encontrado
        ADM->>PAN: Datos del tutor
        PAN->>ACA: Crear tutor
        ACA->>ID: Crear cuenta de tutor pendiente de activación
        ID-->>ACA: Cuenta creada
    else Ya existe
        ACA-->>PAN: Tutor encontrado
    end
    ADM->>PAN: Vincula con alumnos por código y parentesco
    PAN->>ACA: Guardar vínculos
    ACA->>ACA: Verifica que cada código de estudiante exista
    ACA->>BUS: Publica TutorVinculado
    ACA-->>PAN: Vínculos guardados
    PAN-->>ADM: Confirmación
```

## CU-14 Importar alumnos, tutores, cursos y horario desde Excel

**Actor principal:** Administrativo · **Módulo:** `academico` · **Fase:** 1

El administrativo carga de una sola vez los datos del colegio desde planillas Excel con un formato definido. La importación corre en el worker para no hacer lenta la API.

**Flujo principal**
1. El administrativo descarga la plantilla, la llena y la sube.
2. El sistema valida el formato y responde que la importación está en proceso.
3. El worker procesa las filas: crea o actualiza cursos, alumnos, tutores, vínculos y horario.
4. El sistema muestra un resumen: filas importadas, actualizadas y con error.

**Plantillas**
- **Alumnos:** cada fila lleva el código único del estudiante (RN-09), que identifica al alumno. Si el código ya existe, la fila actualiza sus datos.
- **Tutores (RN-08):** cada fila tiene documento, nombres, apellidos, correo, celular, parentesco y **código de estudiante**. El vínculo se crea con ese código. Un tutor con varios hijos ocupa una fila por hijo, y el tutor se reconoce por su documento.
- **Orden de carga:** primero alumnos y después tutores, porque el vínculo necesita que el código del estudiante ya exista.

**Flujos alternativos**
- **2a. Formato inválido:** el sistema rechaza el archivo e indica qué falta.
- **3a. Filas con error:** se omiten y se listan con el motivo, para corregirlas y volver a subir.
- **3b. Código de estudiante inexistente en la planilla de tutores:** la fila se marca con error y el tutor no se crea, salvo que tenga otra fila válida.

**Postcondiciones**
- Los datos quedan como si se hubieran cargado a mano, con los mismos eventos publicados.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph academico
        CU14(["CU-14 Importar desde Excel"])
        CU08(["CU-08 Cursos y paralelos"])
        CU11(["CU-11 Horario"])
        CU12(["CU-12 Alumnos"])
        CU13(["CU-13 Tutores y vínculos"])
    end
    W[["Worker"]]
    ADM --> CU14
    CU14 -.->|se ejecuta en| W
    CU14 -.->|«include»| CU08
    CU14 -.->|«include»| CU12
    CU14 -.->|«include»| CU13
    CU14 -.->|«include»| CU11
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant API as API · academico
    participant W as Worker · academico
    ADM->>PAN: Sube la planilla Excel
    PAN->>API: Enviar archivo
    API->>API: Valida formato de la plantilla
    alt Formato inválido
        API-->>PAN: Rechazado con lo que falta
        PAN-->>ADM: Muestra el error
    else Formato válido
        API->>W: Encola la importación
        API-->>PAN: Importación en proceso
        loop Por cada fila
            W->>W: Crea o actualiza cursos, alumnos (por código), tutores (por documento), vínculos (por código de estudiante) y horario
            W->>W: Publica los mismos eventos que la carga manual
        end
        W->>W: Arma el resumen con filas importadas y con error
        PAN->>API: Consultar estado
        API-->>PAN: Resumen de la importación
        PAN-->>ADM: Importadas, actualizadas y errores por fila
    end
```

---

# Módulo `configuracion`

## CU-15 Configurar datos y parámetros del colegio

**Actor principal:** Administrativo · **Módulo:** `configuracion` · **Fase:** 1

El administrativo define el nombre, el logo y el membrete que aparecen en la app, el panel y el PDF del kardex. También define los parámetros que aplican las reglas de negocio.

**Flujo principal**
1. El administrativo abre la configuración del colegio.
2. Edita el nombre, sube el logo y define el texto del membrete.
3. Edita los parámetros:
   - **Hora límite de licencias** (RN-04): por defecto, 08:30.
   - **Máximo de dispositivos por usuario** (RN-07): *Propuesta:* 3.
4. El sistema valida el tipo y tamaño de la imagen y los rangos de los parámetros, y guarda.

**Flujos alternativos**
- **4a. Imagen inválida:** el sistema la rechaza e indica el formato aceptado.
- **4b. Parámetro fuera de rango:** por ejemplo, un máximo de dispositivos menor que 1. El sistema indica el valor permitido.

**Postcondiciones**
- Los PDF generados desde ese momento usan el nuevo membrete (CU-25).
- Los nuevos parámetros se aplican desde el siguiente inicio de sesión (CU-01) y el siguiente registro de licencia (CU-21). Las sesiones que ya estaban abiertas no se cierran si se baja el máximo.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph configuracion
        CU15(["CU-15 Configurar datos y parámetros del colegio"])
    end
    subgraph kardex
        CU25(["CU-25 Kardex en PDF"])
    end
    subgraph identidad
        CU01(["CU-01 Iniciar sesión"])
    end
    subgraph asistencia
        CU21(["CU-21 Registrar una licencia"])
    end
    ADM --> CU15
    CU25 -.->|usa membrete| CU15
    CU01 -.->|máximo de dispositivos| CU15
    CU21 -.->|hora límite| CU15
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant CFG as configuracion
    ADM->>PAN: Edita nombre, logo, membrete y parámetros
    PAN->>CFG: Guardar datos del colegio
    CFG->>CFG: Valida tipo y tamaño del logo y rangos de los parámetros
    alt Datos válidos
        CFG->>CFG: Guarda y audita el cambio
        CFG-->>PAN: Configuración guardada
        PAN-->>ADM: Vista previa con los nuevos datos
    else Imagen o parámetro inválido
        CFG-->>PAN: Formato, tamaño o valor no aceptado
        PAN-->>ADM: Indica el valor aceptado
    end
```

## CU-16 Configurar el enlace externo

**Actor principal:** Administrativo · **Módulo:** `configuracion` · **Fase:** 1

El administrativo define la URL y el texto del enlace que la app y el panel muestran, sin necesidad de actualizar la app.

**Flujo principal**
1. El administrativo ingresa la URL y el texto del enlace.
2. El sistema valida que la URL sea `https` y guarda.

**Flujos alternativos**
- **Desactivar el enlace:** la app y el panel dejan de mostrarlo.

**Postcondiciones**
- La próxima vez que la app o el panel carguen la configuración, muestran el nuevo enlace.

```mermaid
flowchart LR
    ADM["👤 Administrativo"]
    subgraph configuracion
        CU16(["CU-16 Configurar el enlace externo"])
        CU17(["CU-17 Abrir el enlace externo"])
    end
    ADM --> CU16
    CU17 -.->|usa URL y texto| CU16
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor ADM as Administrativo
    participant PAN as Panel web
    participant CFG as configuracion
    ADM->>PAN: Ingresa URL y texto del enlace
    PAN->>CFG: Guardar enlace
    CFG->>CFG: Valida que la URL use https
    alt URL válida
        CFG-->>PAN: Enlace guardado
        PAN-->>ADM: Confirmación
    else URL inválida
        CFG-->>PAN: Error de formato
        PAN-->>ADM: Indica el problema
    end
    opt Desactivar el enlace
        ADM->>PAN: Desactivar
        PAN->>CFG: Marcar enlace como inactivo
        CFG-->>PAN: Enlace oculto en app y panel
    end
```

## CU-17 Abrir el enlace externo

**Actor principal:** Todos · **Actor secundario:** Página externa · **Módulo:** `configuracion` · **Fase:** 1

La persona toca el enlace configurado y se abre la página externa elegida por el colegio.

**Precondiciones**
- El enlace está configurado y activo (CU-16).

**Flujo principal**
1. La app o el panel obtienen la URL y el texto vigentes.
2. La persona toca el enlace.
3. La página externa se abre en el navegador.

**Pendiente:** a qué página llevará al inicio y en qué lugar de la app se muestra.

```mermaid
flowchart LR
    T["👤 Todos los roles"]
    EXT["🌐 Página externa"]
    subgraph configuracion
        CU17(["CU-17 Abrir el enlace externo"])
    end
    T --> CU17
    CU17 --> EXT
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Usuario
    participant APP as App / Panel
    participant CFG as configuracion
    participant EXT as Página externa
    APP->>CFG: Obtener configuración del enlace
    CFG-->>APP: URL, texto y estado
    alt Enlace activo
        APP-->>U: Muestra el enlace con su texto
        U->>APP: Toca el enlace
        APP->>EXT: Abre la URL en el navegador
        EXT-->>U: Página externa
    else Enlace inactivo
        APP-->>U: No muestra el enlace
    end
```

---

# Módulo `asistencia`

> **Quién toma la asistencia (resuelto):** la asistencia es por materia y la toma el profesor de esa materia (RN-02). Además, la regente releva la lista de faltantes del primer periodo (RN-03, CU-39). En este documento, "primer periodo" es el primer bloque del horario del día; no se refiere a los periodos de la gestión (trimestres) de CU-07.

## CU-18 Consultar las listas pendientes del día

**Actor principal:** Profesor · **Módulo:** `asistencia` · **Fase:** 1

El profesor ve las clases del día en las que todavía no pasó lista.

**Precondiciones**
- Existen horario (CU-11) y asignaciones (CU-10).

**Flujo principal**
1. El profesor abre "Listas de hoy".
2. El sistema consulta a `academico` los bloques del día en los que el profesor tiene clase según sus asignaciones.
3. El sistema muestra cada bloque como pendiente o tomado.
4. El profesor elige un bloque pendiente y continúa en CU-19.

**Flujos alternativos**
- **2a. Día sin clases:** el sistema muestra que no hay listas pendientes.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph asistencia
        CU18(["CU-18 Listas pendientes del día"])
        CU19(["CU-19 Registrar la asistencia"])
    end
    subgraph academico
        CU11(["CU-11 Horario"])
    end
    PRO --> CU18
    CU18 -.->|consulta| CU11
    CU19 -.->|«extend»| CU18
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Profesor
    participant APP as App
    participant ASI as asistencia
    participant ACA as academico
    U->>APP: Abre Listas de hoy
    APP->>ASI: Consultar listas pendientes del día
    ASI->>ACA: Bloques de hoy del profesor según horario y asignaciones
    ACA-->>ASI: Bloques del día
    ASI->>ASI: Marca cada bloque como pendiente o tomado
    alt Hay clases hoy
        ASI-->>APP: Bloques con su estado
        APP-->>U: Lista de clases pendientes y tomadas
        U->>APP: Elige un bloque pendiente (continúa en CU-19)
    else Día sin clases
        ASI-->>APP: Lista vacía
        APP-->>U: No hay listas pendientes
    end
```

## CU-19 Registrar la asistencia de una clase

**Actor principal:** Profesor · **Módulo:** `asistencia` · **Fase:** 1

El profesor pasa lista en un bloque del horario de su materia y marca a cada alumno como presente, falta, atraso o licencia (RN-02).

**Precondiciones**
- El profesor tiene una asignación vigente sobre ese paralelo y materia (CU-10).

**Flujo principal**
1. El profesor elige el bloque (desde CU-18).
2. El sistema muestra la lista de alumnos, todos como presentes, con las licencias vigentes ya marcadas (CU-21).
3. El profesor marca las faltas y los atrasos.
4. El profesor guarda.
5. El sistema registra la lista y publica `FaltaRegistrada` o `AtrasoRegistrado` por cada caso.
6. Si un alumno marcado presente figuraba como faltante en la lista de la regente de ese día, el sistema corrige el faltante y guarda el histórico (CU-39, 3b).
7. `kardex` guarda las incidencias y `notificaciones` avisa a los tutores (CU-27 y, por la corrección, CU-28).

**Flujos alternativos**
- **4a. La lista de ese bloque ya fue tomada:** el sistema no permite tomarla de nuevo; los cambios se hacen con CU-20.
- **4b. Sin conexión:** *Propuesta:* la app guarda la lista y la envía al recuperar la conexión.

**Postcondiciones**
- El bloque queda como tomado y las incidencias quedan en el kardex.
- La lista del profesor corrige el estado general del día: si un alumno figura como faltante en la lista de la regente (CU-39) y el profesor lo marca presente, el faltante se corrige solo y se conserva el histórico.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph asistencia
        CU19(["CU-19 Registrar la asistencia"])
        CU18(["CU-18 Listas pendientes"])
        CU21(["CU-21 Licencias"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU27(["CU-27 Aviso inmediato"])
    end
    PRO --> CU19
    CU19 -.->|«extend»| CU18
    CU19 -.->|precarga| CU21
    CU19 -.->|FaltaRegistrada / AtrasoRegistrado| KAR
    CU19 -.->|FaltaRegistrada / AtrasoRegistrado| CU27
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Profesor
    participant APP as App
    participant ASI as asistencia
    participant ACA as academico
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    U->>APP: Elige el bloque
    APP->>ASI: Abrir lista del bloque
    ASI->>ACA: Verifica la asignación vigente del profesor
    ASI->>ACA: Alumnos activos del paralelo
    ACA-->>ASI: Alumnos
    ASI->>ASI: Precarga licencias vigentes (CU-21)
    alt Lista no tomada
        ASI-->>APP: Alumnos como presentes, licencias marcadas
        U->>APP: Marca faltas y atrasos y guarda
        APP->>ASI: Registrar asistencia
        ASI->>ASI: Guarda la lista con autor y hora
        ASI->>BUS: FaltaRegistrada o AtrasoRegistrado por alumno
        opt Alumnos presentes que figuraban como faltantes del día
            ASI->>ASI: Corrige el faltante y guarda el histórico (CU-39, 3b)
            ASI->>BUS: AsistenciaCorregida
        end
        ASI-->>APP: Lista guardada
        APP-->>U: Bloque marcado como tomado
        par Entrega del evento
            BUS->>KAR: Guarda la incidencia
        and
            BUS->>NOT: Aviso inmediato (CU-27)
        end
    else Lista ya tomada
        ASI-->>APP: La lista ya fue tomada
        APP-->>U: Usar corrección (CU-20)
    end
```

## CU-20 Corregir un registro de asistencia

**Actor principal:** Profesor / Regente · **Módulo:** `asistencia` · **Fase:** 1

El usuario corrige una marca equivocada. El registro original no se borra: la corrección queda anotada. El profesor corrige las listas de su materia (CU-19) y la regente corrige sus listas de faltantes (CU-39).

**Precondiciones**
- La lista ya fue tomada (CU-19 o CU-39).

**Flujo principal**
1. El usuario abre una lista tomada.
2. Cambia la marca de un alumno (por ejemplo, de falta a presente) e indica el motivo.
3. El sistema guarda la corrección con quién y cuándo, y publica `AsistenciaCorregida`.
4. `kardex` anota la corrección y `notificaciones` envía el aviso de corrección (CU-28).

**Flujos alternativos**
- **2a. Fuera del plazo permitido:** *Propuesta:* pasado un plazo (por ejemplo, el mismo día), solo la regente puede corregir la lista del profesor.
- **2b. Licencia recibida por otro medio (RN-05):** los padres hacen llegar la licencia directamente al profesor: en persona, por llamada telefónica o por WhatsApp. El profesor cambia la falta a licencia (`F` → `L`), indica el medio y, si tiene, adjunta una foto o captura del respaldo. La corrección queda marcada para que la regente la vea en su lista de licencias del día.

**Postcondiciones**
- El kardex muestra el registro original y su corrección.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    REG["👤 Regente"]
    subgraph asistencia
        CU20(["CU-20 Corregir asistencia"])
        CU19(["CU-19 Registrar la asistencia"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU28(["CU-28 Aviso de corrección"])
    end
    PRO --> CU20
    REG --> CU20
    CU20 -.->|requiere| CU19
    CU20 -.->|AsistenciaCorregida| KAR
    CU20 -.->|AsistenciaCorregida| CU28
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Profesor o Regente
    participant APP as App
    participant ASI as asistencia
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    U->>APP: Abre una lista tomada
    APP->>ASI: Obtener registros del bloque
    ASI-->>APP: Marcas actuales
    U->>APP: Cambia la marca de un alumno e indica el motivo
    opt Licencia recibida por otro medio
        U->>APP: Falta a licencia, con foto del respaldo
    end
    APP->>ASI: Corregir registro
    ASI->>ASI: Verifica permiso y plazo
    alt Corrección permitida
        ASI->>ASI: Guarda la corrección sin borrar el original
        ASI->>BUS: AsistenciaCorregida
        ASI-->>APP: Corrección guardada
        APP-->>U: Confirmación
        par Entrega del evento
            BUS->>KAR: Anota la corrección
        and
            BUS->>NOT: Aviso de corrección (CU-28)
        end
    else Fuera de plazo
        ASI-->>APP: Solo el regente puede corregir
        APP-->>U: Indica el motivo
    end
```

## CU-21 Registrar una licencia

**Actor principal:** Regente · **Módulo:** `asistencia` · **Fase:** 1

La regente registra que un alumno tiene permiso para faltar en un rango de fechas, de modo que las listas lo muestren como licencia. Recibe las solicitudes de licencia de cada día hasta las 8:30 (RN-04). Esa hora es un parámetro del colegio (CU-15).

Las solicitudes llegan fuera del sistema: en persona, por llamada telefónica o por chat de WhatsApp. Los padres no piden licencias desde la app; la regente las registra en el sistema.

**Flujo principal**
1. La regente recibe la solicitud y busca al alumno.
2. Ingresa las fechas (o los bloques), el motivo, el medio por el que la recibió (en persona, teléfono o WhatsApp) y, si hay, el respaldo (por ejemplo, una captura del chat).
3. El sistema verifica la hora límite: si la licencia incluye el día de hoy, la hora actual debe ser anterior a la hora límite.
4. El sistema guarda la licencia con la hora en que se recibió.
5. Las listas de esos días muestran al alumno con licencia (CU-19 y CU-39).

**Flujos alternativos**
- **3a. Pasó la hora límite y la licencia incluye hoy:** el sistema no la registra para hoy y ofrece registrarla desde mañana. Para el día de hoy, si los padres hacen llegar la licencia al profesor, este corrige la falta (CU-20, 2b).
- **3b. Licencia para días futuros:** no depende de la hora límite y se puede registrar en cualquier momento.
- **4a. Ya había faltas registradas en esas fechas:** el sistema ofrece convertirlas en licencia como una corrección (CU-20).

**Postcondiciones**
- Las clases cubiertas por la licencia no generan aviso de falta.

```mermaid
flowchart LR
    REG["👤 Regente"]
    subgraph asistencia
        CU21(["CU-21 Registrar una licencia"])
        CU19(["CU-19 Registrar la asistencia"])
        CU20(["CU-20 Corregir asistencia"])
        CU39(["CU-39 Faltantes del primer periodo"])
    end
    subgraph configuracion
        HL[["Hora límite de licencias"]]
    end
    REG --> CU21
    CU21 -.->|consulta| HL
    CU19 -.->|precarga licencias| CU21
    CU39 -.->|precarga licencias| CU21
    CU20 -.->|«extend»| CU21
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor REG as Regente
    participant APP as App / Panel
    participant ASI as asistencia
    participant ACA as academico
    participant CFG as configuracion
    REG->>APP: Busca al alumno
    APP->>ACA: Buscar alumno
    ACA-->>APP: Alumno
    Note over REG: La solicitud llega en persona,<br/>por teléfono o por WhatsApp
    REG->>APP: Fechas, motivo, medio de recepción y respaldo
    APP->>ASI: Registrar licencia
    ASI->>CFG: Hora límite de licencias
    CFG-->>ASI: 08:30
    alt Incluye hoy y ya pasó la hora límite
        ASI-->>APP: Fuera de hora para hoy
        APP-->>REG: ¿Registrar desde mañana?
    else Dentro de la hora o solo días futuros
        ASI->>ASI: Guarda la licencia con la hora de recepción
        ASI->>ASI: Busca faltas ya registradas en esas fechas
        alt Sin faltas previas
            ASI-->>APP: Licencia guardada
            APP-->>REG: Confirmación
        else Con faltas previas
            ASI-->>APP: Licencia guardada y faltas encontradas
            APP-->>REG: ¿Convertir las faltas en licencia?
            REG->>APP: Acepta
            APP->>ASI: Corregir faltas a licencia (CU-20)
        end
    end
```

## CU-39 Relevar la lista de faltantes del primer periodo

**Actor principal:** Regente · **Actores secundarios:** Padre de familia · **Módulo:** `asistencia` · **Fase:** 1

Cada día, en el primer periodo (el primer bloque del horario), la regente recorre los paralelos y registra a los alumnos que faltan (RN-03). Es independiente de la asistencia por materia que toma el profesor. Sirve para avisar a los padres a primera hora y queda en el kardex como "faltante del día".

**Precondiciones**
- Existe el horario del día (CU-11).

**Flujo principal**
1. La regente abre "Faltantes del día" y elige un paralelo.
2. El sistema muestra la lista de alumnos con matrícula abierta, todos como presentes, con las licencias del día ya marcadas (CU-21).
3. La regente marca a los faltantes y guarda.
4. El sistema registra la lista de control del paralelo y publica `FaltanteRegistrado` por cada alumno marcado.
5. `kardex` lo guarda como "faltante del día" y `notificaciones` avisa a los tutores (CU-27).
6. La regente sigue con el siguiente paralelo; el sistema muestra qué paralelos faltan relevar.

**Flujos alternativos**
- **3a. El alumno llega después:** la regente corrige la marca (CU-20) y los padres reciben el aviso de corrección (CU-28).
- **3b. Un profesor marca presente al alumno (corrección automática):** cuando un profesor registra su lista (CU-19) y marca presente a un alumno que figuraba como faltante del día, el sistema corrige solo el estado general del alumno en el día. El registro original no se borra: la corrección queda en el histórico con la hora, la materia y el profesor que lo registró presente. `kardex` anota el cambio y los padres reciben el aviso de corrección (CU-28). *Propuesta:* si el profesor lo marca con atraso, el faltante pasa a atraso.
- **4a. La lista de ese paralelo ya fue relevada hoy:** el sistema no permite repetirla; los cambios se hacen con CU-20.
- **6a. Consultar el histórico en la app móvil:** la regente ve en la app los faltantes de cada paralelo con su estado actual. Al tocar uno, ve su histórico: la marca original, cada corrección (manual o automática), quién o qué lista la originó, y la hora.

**Postcondiciones**
- El faltante del día queda en el kardex, separado de las faltas por materia. Los avisos de faltas por materia del mismo día se agrupan con este primer aviso en un resumen (CU-27).
- El estado general del alumno en el día es la marca vigente del faltante, que puede haber sido corregida. Su histórico se conserva completo y se puede ver desde la app móvil, por la regente (6a) y por los padres (CU-29).

```mermaid
flowchart LR
    REG["👤 Regente"]
    subgraph asistencia
        CU39(["CU-39 Lista de faltantes del primer periodo"])
        CU21(["CU-21 Licencias"])
        CU20(["CU-20 Corregir asistencia"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU27(["CU-27 Aviso inmediato"])
    end
    CU19(["CU-19 Registrar la asistencia (profesor)"])
    REG --> CU39
    CU39 -.->|precarga| CU21
    CU20 -.->|«extend»| CU39
    CU19 -.->|corrige el faltante si está presente| CU39
    CU39 -.->|FaltanteRegistrado| KAR
    CU39 -.->|FaltanteRegistrado| CU27
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor REG as Regente
    participant APP as App / Panel
    participant ASI as asistencia
    participant ACA as academico
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    REG->>APP: Faltantes del día, elige un paralelo
    APP->>ASI: Abrir lista de control del paralelo
    ASI->>ACA: Alumnos con matrícula abierta y primer bloque del día
    ACA-->>ASI: Alumnos y bloque
    ASI->>ASI: Precarga licencias del día (CU-21)
    alt Lista no relevada hoy
        ASI-->>APP: Alumnos como presentes, licencias marcadas
        REG->>APP: Marca faltantes y guarda
        APP->>ASI: Registrar lista de control
        ASI->>ASI: Guarda con autor y hora
        ASI->>BUS: FaltanteRegistrado por alumno
        ASI-->>APP: Lista guardada y paralelos pendientes
        APP-->>REG: Siguiente paralelo
        par Entrega del evento
            BUS->>KAR: Guarda el faltante del día
        and
            BUS->>NOT: Aviso inmediato (CU-27)
        end
    else Ya relevada
        ASI-->>APP: La lista ya fue relevada
        APP-->>REG: Usar corrección (CU-20)
    end
```

**Diagrama de secuencia: corrección automática e histórico**

```mermaid
sequenceDiagram
    autonumber
    actor PRO as Profesor
    actor REG as Regente
    participant APP as App móvil
    participant ASI as asistencia
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    PRO->>APP: Guarda su lista con el alumno presente (CU-19)
    APP->>ASI: Registrar asistencia
    ASI->>ASI: Busca un faltante del alumno hoy en su paralelo
    opt Figuraba como faltante
        ASI->>ASI: Cambia la marca vigente a presente
        ASI->>ASI: Guarda la corrección automática con la lista de origen
        ASI->>BUS: AsistenciaCorregida
        par Entrega del evento
            BUS->>KAR: Anota el cambio en el faltante del día
        and
            BUS->>NOT: Aviso de corrección a los padres (CU-28)
        end
    end
    REG->>APP: Abre un faltante del día
    APP->>ASI: Histórico del registro
    ASI-->>APP: Marca original y correcciones con hora, autor y lista de origen
    APP-->>REG: Estado actual e histórico
```

---

# Módulo `tareas`

## CU-22 Registrar una tarea no hecha

**Actor principal:** Profesor · **Módulo:** `tareas` · **Fase:** 1

El profesor registra que uno o más alumnos no presentaron una tarea de su materia.

**Precondiciones**
- El profesor está asignado a ese paralelo y materia (CU-10).

**Flujo principal**
1. El profesor elige el paralelo y la materia.
2. Describe la tarea y marca a los alumnos que no la entregaron.
3. El sistema guarda y publica `TareaNoHechaRegistrada` por cada alumno.
4. `kardex` guarda la incidencia y `notificaciones` avisa a los tutores (CU-27).

**Postcondiciones**
- La tarea no hecha queda en el kardex de cada alumno marcado.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph tareas
        CU22(["CU-22 Registrar tarea no hecha"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU27(["CU-27 Aviso inmediato"])
    end
    PRO --> CU22
    CU22 -.->|TareaNoHechaRegistrada| KAR
    CU22 -.->|TareaNoHechaRegistrada| CU27
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PRO as Profesor
    participant APP as App
    participant TAR as tareas
    participant ACA as academico
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    PRO->>APP: Elige paralelo y materia
    APP->>ACA: Alumnos del paralelo
    ACA-->>APP: Alumnos
    PRO->>APP: Describe la tarea y marca alumnos
    APP->>TAR: Registrar tarea no hecha
    TAR->>TAR: Verifica la asignación del profesor y guarda
    TAR->>BUS: TareaNoHechaRegistrada por alumno
    TAR-->>APP: Registro guardado
    APP-->>PRO: Confirmación
    par Entrega del evento
        BUS->>KAR: Guarda la incidencia
    and
        BUS->>NOT: Aviso inmediato (CU-27)
    end
```

## CU-23 Anular una tarea no hecha registrada por error

**Actor principal:** Profesor · **Módulo:** `tareas` · **Fase:** 1

El profesor anula un registro equivocado. No se borra: queda como anulado en el kardex.

**Precondiciones**
- El registro existe y fue hecho por el mismo profesor.

**Flujo principal**
1. El profesor busca el registro.
2. Elige "Anular" e indica el motivo.
3. El sistema marca el registro como anulado, con quién y cuándo.
4. `kardex` anota la anulación y `notificaciones` envía un aviso de corrección (CU-28).

**Postcondiciones**
- El registro deja de contar como incidencia, pero sigue visible como anulado.

*Propuesta:* el diseño no define un evento para la anulación; se sugiere agregar `TareaNoHechaAnulada` al módulo `tareas`.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph tareas
        CU23(["CU-23 Anular tarea no hecha"])
        CU22(["CU-22 Registrar tarea no hecha"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU28(["CU-28 Aviso de corrección"])
    end
    PRO --> CU23
    CU23 -.->|requiere| CU22
    CU23 -.->|TareaNoHechaAnulada *propuesto*| KAR
    CU23 -.->|TareaNoHechaAnulada *propuesto*| CU28
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PRO as Profesor
    participant APP as App
    participant TAR as tareas
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    PRO->>APP: Busca el registro
    APP->>TAR: Consultar tareas no hechas del profesor
    TAR-->>APP: Registros
    PRO->>APP: Anular con motivo
    APP->>TAR: Anular registro
    alt Registro propio
        TAR->>TAR: Marca como anulado con autor y hora
        TAR->>BUS: TareaNoHechaAnulada (propuesto)
        TAR-->>APP: Registro anulado
        APP-->>PRO: Confirmación
        par Entrega del evento
            BUS->>KAR: Anota la anulación
        and
            BUS->>NOT: Aviso de corrección (CU-28)
        end
    else Registro de otro profesor
        TAR-->>APP: Sin permiso
        APP-->>PRO: No puede anularlo
    end
```

---

# Módulo `kardex`

## CU-24 Consultar el kardex de un alumno

**Actor principal:** Dirección · **Módulo:** `kardex` · **Fase:** 1

La dirección ve el historial completo de faltas, atrasos, faltantes del día y tareas no hechas de un alumno, y desde la fase 2 también sus llamadas de atención y felicitaciones. Es la única que puede ver el kardex.

**Flujo principal**
1. La directora busca al alumno por nombre, curso o código de estudiante.
2. El sistema muestra el kardex con totales por tipo y el detalle (fecha, materia, tipo y quién lo registró). Los faltantes del día no tienen materia. Las felicitaciones se muestran aparte de las incidencias y no suman a los totales de faltas.
3. La directora filtra por periodo, tipo o materia.

**Flujos alternativos**
- **2a. Registros corregidos o anulados:** se muestran marcados, con el original y el motivo.
- **3a. Imprimir:** continúa con CU-25.

```mermaid
flowchart LR
    DIR["👤 Dirección"]
    subgraph kardex
        CU24(["CU-24 Consultar el kardex"])
        CU25(["CU-25 Kardex en PDF"])
    end
    subgraph academico
        ALU[["Datos del alumno"]]
    end
    DIR --> CU24
    CU24 -.->|consulta| ALU
    CU25 -.->|«extend»| CU24
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor DIR as Dirección
    participant PAN as Panel web
    participant KAR as kardex
    participant ACA as academico
    DIR->>PAN: Busca al alumno
    PAN->>ACA: Buscar por nombre, curso o código
    ACA-->>PAN: Alumnos encontrados
    DIR->>PAN: Elige al alumno y aplica filtros
    PAN->>KAR: Consultar kardex con filtros
    KAR->>KAR: Verifica rol de dirección
    KAR-->>PAN: Totales y detalle, con corregidos y anulados marcados
    PAN-->>DIR: Kardex del alumno
    opt Imprimir
        DIR->>PAN: Exportar a PDF (CU-25)
    end
```

## CU-25 Imprimir o exportar el kardex a PDF

**Actor principal:** Dirección · **Módulo:** `kardex` · **Fase:** 1

La dirección obtiene el kardex de un alumno en PDF con el membrete del colegio, generado con JasperReports en el worker. El PDF se guarda solo por un tiempo corto para descargarlo; después se borra.

**Precondiciones**
- La directora está viendo un kardex (CU-24).

**Flujo principal**
1. La directora elige "Exportar a PDF" con los filtros actuales.
2. El sistema registra el pedido en estado `EN_PROCESO` y el panel muestra "Generando PDF…".
3. El worker genera el PDF con el nombre, logo y membrete del colegio (CU-15) y lo guarda en el almacenamiento de archivos con un vencimiento (*propuesta:* 1 hora).
4. El pedido pasa a `LISTA` y el sistema entrega un enlace temporal para descargar o imprimir el archivo.
5. Al llegar el vencimiento, el sistema borra el archivo y el pedido pasa a `VENCIDA`.

**Flujos alternativos**
- **3a. Falla la generación:** el pedido pasa a `FALLIDA`, el sistema muestra un error y permite reintentar con un pedido nuevo.
- **4a. El PDF venció:** si la directora intenta descargar un PDF `VENCIDA`, el sistema le avisa que ya no está disponible y le ofrece generarlo de nuevo. El nuevo PDF refleja el kardex de ese momento, con las correcciones que hubo desde el anterior.

**Postcondiciones**
- Queda en `auditoria` quién exportó el kardex y con qué filtros.
- El registro del pedido (`exportacion_kardex`) se conserva aunque el archivo se borre.

**Estados del pedido**

```mermaid
stateDiagram-v2
    [*] --> EN_PROCESO: directora pide el PDF
    EN_PROCESO --> LISTA: worker genera y guarda el PDF
    EN_PROCESO --> FALLIDA: falla la generación (3a)
    LISTA --> VENCIDA: pasa el vencimiento y se borra el archivo
    FALLIDA --> [*]
    VENCIDA --> [*]
```

```mermaid
flowchart LR
    DIR["👤 Dirección"]
    subgraph kardex
        CU25(["CU-25 Kardex en PDF"])
        CU24(["CU-24 Consultar el kardex"])
    end
    subgraph configuracion
        CU15(["CU-15 Datos del colegio"])
    end
    W[["Worker · JasperReports"]]
    DIR --> CU25
    CU25 -.->|«extend»| CU24
    CU25 -.->|usa membrete| CU15
    CU25 -.->|se ejecuta en| W
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor DIR as Dirección
    participant PAN as Panel web
    participant API as API · kardex
    participant W as Worker · JasperReports
    participant CFG as configuracion
    participant ALM as Almacenamiento de archivos
    DIR->>PAN: Exportar a PDF con los filtros actuales
    PAN->>API: POST /kardex/alumnos/{codigo}/pdf
    API->>API: Registra el pedido EN_PROCESO y la auditoría
    API-->>PAN: 202 con el id del pedido
    API->>W: Encola la generación
    W->>CFG: Nombre, logo y membrete del colegio
    CFG-->>W: Datos del colegio
    W->>W: Genera el PDF
    alt Generación correcta
        W->>ALM: Guarda el PDF
        W->>W: Pedido LISTA con vencimiento
    else Falla la generación
        W->>W: Pedido FALLIDA con el error
    end
    loop Mientras está EN_PROCESO
        PAN->>API: GET /kardex/exportaciones/{id}
        API-->>PAN: Estado del pedido
    end
    alt LISTA
        API-->>PAN: Enlace temporal de descarga
        PAN->>ALM: Descarga con el enlace
        PAN-->>DIR: Descarga o impresión
    else FALLIDA
        PAN-->>DIR: Error y opción de reintentar
    end
    Note over W,ALM: Al vencer, una tarea programada del worker borra el archivo y el pedido pasa a VENCIDA
    opt La directora vuelve a descargar después del vencimiento
        PAN->>API: GET /kardex/exportaciones/{id}
        API-->>PAN: VENCIDA
        PAN-->>DIR: Ya no está disponible, ofrece generarlo de nuevo
    end
```

---

# Módulo `notificaciones`

## CU-26 Registrar el celular para recibir avisos

**Actor principal:** Padre de familia · **Actor secundario:** Servicio push · **Módulo:** `notificaciones` · **Fase:** 1

La app registra el celular del tutor para que le lleguen los avisos push.

**Precondiciones**
- El tutor tiene la cuenta activa (CU-06).

**Flujo principal**
1. La app pide permiso para mostrar notificaciones.
2. El tutor acepta.
3. La app obtiene el identificador del dispositivo del servicio push y lo envía al servidor.
4. El sistema asocia el dispositivo con el tutor.

**Flujos alternativos**
- **2a. El tutor no da permiso:** recibe los avisos solo por correo y en la lista de CU-29.
- **4a. Varios celulares:** un tutor puede tener más de un dispositivo registrado.

**Postcondiciones**
- Los avisos de sus hijos llegan a ese celular.

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    PUSH["📱 Servicio push"]
    subgraph notificaciones
        CU26(["CU-26 Registrar el celular"])
    end
    PAD --> CU26
    CU26 --> PUSH
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant PUSH as Servicio push
    participant NOT as notificaciones
    APP-->>PAD: Pide permiso para notificaciones
    alt Acepta
        PAD->>APP: Permitir
        APP->>PUSH: Obtener identificador del dispositivo
        PUSH-->>APP: Token del dispositivo
        APP->>NOT: Registrar dispositivo del tutor
        NOT->>NOT: Asocia el dispositivo con el tutor
        NOT-->>APP: Dispositivo registrado
        APP-->>PAD: Recibirá los avisos en este celular
    else No acepta
        PAD->>APP: No permitir
        APP-->>PAD: Recibirá avisos solo por correo y en la app
    end
```

## CU-27 Enviar aviso inmediato de falta, atraso o tarea no hecha

**Actor principal:** Sistema · **Actores secundarios:** Padre de familia, Servicio push, Servidor de correo · **Módulo:** `notificaciones` · **Fase:** 1

Cuando se registra una falta, un atraso, un faltante del día (CU-39) o una tarea no hecha, el sistema avisa a todos los tutores del alumno en menos de un minuto. Si hay varios avisos del mismo alumno el mismo día, los agrupa en un resumen.

**Disparador:** eventos `FaltaRegistrada`, `AtrasoRegistrado`, `FaltanteRegistrado` o `TareaNoHechaRegistrada`.

**Flujo principal**
1. El worker recibe el evento.
2. Consulta a `academico` los tutores vinculados al alumno y, a `identidad`, cuáles tienen la cuenta activa. Los tutores con la cuenta dada de baja (CU-41) no reciben avisos.
3. Revisa si ya hubo avisos de ese alumno ese día.
4. Arma el mensaje (individual, o resumen si corresponde agrupar).
5. Envía el push a los dispositivos de cada tutor y el correo.
6. Guarda el envío en el historial.

**Flujos alternativos**
- **5a. Falla el envío:** se reintenta; el evento queda guardado en el registro de eventos (outbox), así que no se pierde.
- **5b. Tutor sin celular registrado:** recibe solo el correo.

**Postcondiciones**
- Cada tutor tiene el aviso en su celular, en su correo y en CU-29.

```mermaid
flowchart LR
    SIS["⚙️ Sistema (evento)"]
    PAD["👤 Padre de familia"]
    PUSH["📱 Servicio push"]
    MAIL["✉️ Servidor de correo"]
    subgraph notificaciones
        CU27(["CU-27 Aviso inmediato"])
    end
    subgraph academico
        TUT[["Tutores del alumno"]]
    end
    SIS -->|FaltaRegistrada / AtrasoRegistrado / FaltanteRegistrado / TareaNoHechaRegistrada| CU27
    CU27 -.->|consulta| TUT
    CU27 --> PUSH
    CU27 --> MAIL
    PUSH --> PAD
    MAIL --> PAD
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    participant BUS as Registro de eventos
    participant NOT as Worker · notificaciones
    participant ACA as academico
    participant PUSH as Servicio push
    participant MAIL as Servidor de correo
    actor PAD as Padre de familia
    BUS->>NOT: FaltaRegistrada, AtrasoRegistrado, FaltanteRegistrado o TareaNoHechaRegistrada
    NOT->>ACA: Tutores del alumno
    ACA-->>NOT: Tutores vinculados
    NOT->>NOT: Descarta tutores con la cuenta dada de baja
    NOT->>NOT: Revisa avisos del alumno en el día
    alt Primer aviso del día
        NOT->>NOT: Arma mensaje individual
    else Ya hubo avisos hoy
        NOT->>NOT: Arma un resumen agrupado
    end
    loop Por cada tutor
        opt Tiene celular registrado
            NOT->>PUSH: Enviar push
            PUSH-->>PAD: Aviso en el celular
        end
        NOT->>MAIL: Enviar correo
        MAIL-->>PAD: Aviso por correo
    end
    NOT->>NOT: Guarda en el historial de envíos
    Note over BUS,NOT: Si el envío falla, el evento sigue en el<br/>registro de eventos y se reintenta
```

## CU-28 Enviar aviso de corrección

**Actor principal:** Sistema · **Actores secundarios:** Padre de familia, Servicio push, Servidor de correo · **Módulo:** `notificaciones` · **Fase:** 1

Cuando se corrige un registro que ya fue avisado, los tutores reciben un aviso que aclara el cambio.

**Disparador:** evento `AsistenciaCorregida` (y `TareaNoHechaAnulada`, si se adopta la propuesta de CU-23). En la fase 2 también `ObservacionAnulada` (CU-43).

**Flujo principal**
1. El worker recibe el evento.
2. Busca en el historial el aviso original.
3. Arma un mensaje que indica qué cambió. Por ejemplo, "la falta de Matemática fue corregida a presente", o en una corrección automática del faltante del día (CU-39, 3b), "Ana fue registrada presente en Matemática a las 08:00; se corrigió el faltante del día".
4. Lo envía a los mismos tutores por push y correo, y lo guarda en el historial.

**Flujos alternativos**
- **2a. El aviso original no se había enviado todavía:** se actualiza el pendiente y no se envía corrección.

```mermaid
flowchart LR
    SIS["⚙️ Sistema (evento)"]
    PAD["👤 Padre de familia"]
    PUSH["📱 Servicio push"]
    MAIL["✉️ Servidor de correo"]
    subgraph notificaciones
        CU28(["CU-28 Aviso de corrección"])
        HIS[("Historial de envíos")]
    end
    SIS -->|AsistenciaCorregida| CU28
    CU28 -.->|busca aviso original| HIS
    CU28 --> PUSH
    CU28 --> MAIL
    PUSH --> PAD
    MAIL --> PAD
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    participant BUS as Registro de eventos
    participant NOT as Worker · notificaciones
    participant ACA as academico
    participant PUSH as Servicio push
    participant MAIL as Servidor de correo
    actor PAD as Padre de familia
    BUS->>NOT: AsistenciaCorregida, TareaNoHechaAnulada u ObservacionAnulada
    NOT->>NOT: Busca el aviso original en el historial
    alt El aviso original ya se envió
        NOT->>ACA: Tutores del alumno
        ACA-->>NOT: Tutores vinculados
        NOT->>NOT: Arma mensaje indicando qué cambió
        loop Por cada tutor
            NOT->>PUSH: Enviar push
            PUSH-->>PAD: Aviso de corrección
            NOT->>MAIL: Enviar correo
            MAIL-->>PAD: Aviso de corrección
        end
        NOT->>NOT: Guarda en el historial de envíos
    else Aún estaba pendiente
        NOT->>NOT: Actualiza el aviso pendiente, sin enviar corrección
    end
```

## CU-29 Consultar los avisos recibidos de cada hijo

**Actor principal:** Padre de familia · **Módulo:** `notificaciones` · **Fase:** 1

El padre revisa en la app los avisos que recibió, separados por hijo. Como los padres no ven el kardex, es su única forma de revisar lo que ya les llegó.

**Flujo principal**
1. El padre abre "Avisos".
2. Elige a uno de sus hijos.
3. El sistema muestra los avisos de ese hijo, del más reciente al más antiguo, con fecha, tipo y materia.

**Flujos alternativos**
- **2a. Un solo hijo:** se muestran sus avisos directamente.
- **3a. Aviso corregido:** si un aviso fue corregido (por ejemplo, un faltante del día corregido porque un profesor registró al alumno presente, CU-39, 3b), se muestra con su estado actual. Al tocarlo, el padre ve el histórico: la marca original, cada corrección y la hora.

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    subgraph notificaciones
        CU29(["CU-29 Consultar avisos recibidos"])
        HIS[("Historial de envíos")]
    end
    PAD --> CU29
    CU29 -.->|consulta| HIS
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant ACA as academico
    participant NOT as notificaciones
    PAD->>APP: Abre Avisos
    APP->>ACA: Hijos vinculados al tutor
    ACA-->>APP: Hijos
    alt Varios hijos
        APP-->>PAD: Elige un hijo
        PAD->>APP: Selecciona al hijo
    else Un solo hijo
        APP->>APP: Lo selecciona directamente
    end
    APP->>NOT: Historial de avisos del hijo para este tutor
    NOT-->>APP: Avisos del más reciente al más antiguo
    APP-->>PAD: Lista con fecha, tipo, materia y estado actual
    opt Abre un aviso corregido
        PAD->>APP: Ver histórico
        APP->>NOT: Aviso original y sus correcciones
        NOT-->>APP: Histórico con hora y motivo
        APP-->>PAD: Marca original y cada corrección
    end
```

---

# Módulo `comunicados` (fase 2)

## CU-30 Redactar y enviar un comunicado

**Actor principal:** Profesor / Regente / Administrativo · **Módulo:** `comunicados` · **Fase:** 2

El emisor redacta un comunicado y lo envía a los tutores de un alumno, un grupo de alumnos, un curso o un nivel.

**Flujo principal**
1. El emisor elige los destinatarios: alumno, grupo, curso o nivel.
2. El sistema solo ofrece los destinatarios dentro de su alcance (un profesor, sus cursos).
3. El emisor escribe el título y el texto, y adjunta archivos si hace falta.
4. El emisor indica si requiere confirmación de lectura y lo envía.
5. El sistema resuelve los tutores con cuenta activa, guarda el comunicado y publica `ComunicadoPublicado`.

**Flujos alternativos**
- **3a. Comunicado con imágenes (RN-10):** de forma excepcional, el emisor agrega imágenes que la app muestra dentro del comunicado, en el orden en que se cargaron, y no como archivos para descargar. El sistema valida el formato y los límites; si una imagen es muy grande, la reduce. *Propuesta:* hasta 5 imágenes JPG o PNG de 2 MB cada una.
- **4a. Guardar como borrador:** se puede enviar más tarde.

**Postcondiciones**
- Los tutores reciben el aviso (CU-37) y el emisor puede seguir las lecturas (CU-32).

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    REG["👤 Regente"]
    ADM["👤 Administrativo"]
    subgraph comunicados
        CU30(["CU-30 Redactar y enviar comunicado"])
    end
    subgraph academico
        DES[["Alumnos, cursos, niveles y tutores"]]
    end
    subgraph notificaciones
        CU37(["CU-37 Avisos de comunicados"])
    end
    PRO --> CU30
    REG --> CU30
    ADM --> CU30
    CU30 -.->|consulta| DES
    CU30 -.->|ComunicadoPublicado| CU37
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor EMI as Profesor, Regente o Administrativo
    participant APP as App / Panel
    participant COM as comunicados
    participant ACA as academico
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    EMI->>APP: Nuevo comunicado
    APP->>ACA: Destinatarios dentro de su alcance
    ACA-->>APP: Alumnos, cursos y niveles permitidos
    EMI->>APP: Destinatarios, título, texto, adjuntos y confirmación
    opt Comunicado con imágenes (excepcional)
        EMI->>APP: Agrega imágenes
        APP->>COM: Subir imágenes
        COM->>COM: Valida formato, tamaño y cantidad, reduce si hace falta
        COM-->>APP: Imágenes listas
    end
    alt Enviar
        APP->>COM: Publicar comunicado
        COM->>ACA: Resolver tutores de los destinatarios
        ACA-->>COM: Tutores
        COM->>COM: Guarda el comunicado y sus destinatarios
        COM->>BUS: ComunicadoPublicado
        COM-->>APP: Comunicado enviado
        APP-->>EMI: Confirmación
        BUS->>NOT: Avisar a los tutores (CU-37)
    else Guardar borrador
        APP->>COM: Guardar borrador
        COM-->>APP: Borrador guardado
    end
```

## CU-31 Leer y confirmar un comunicado

**Actor principal:** Padre de familia · **Módulo:** `comunicados` · **Fase:** 2

El tutor lee un comunicado y confirma que lo leyó.

**Flujo principal**
1. El tutor abre el comunicado desde el aviso o desde la lista de comunicados.
2. El sistema lo muestra con sus adjuntos. Si tiene imágenes, las muestra dentro del texto y el tutor puede ampliarlas.
3. El tutor toca "Confirmar lectura".
4. El sistema guarda la confirmación con fecha y hora.

**Flujos alternativos**
- **3a. No requiere confirmación:** el sistema registra solo que fue abierto.

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    subgraph comunicados
        CU31(["CU-31 Leer y confirmar"])
        CU32(["CU-32 Consultar quién leyó"])
    end
    PAD --> CU31
    CU32 -.->|consulta confirmaciones| CU31
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant COM as comunicados
    PAD->>APP: Abre el comunicado desde el aviso o la lista
    APP->>COM: Obtener comunicado
    COM->>COM: Registra que fue abierto
    COM-->>APP: Texto, imágenes y adjuntos
    APP-->>PAD: Muestra el comunicado
    opt Requiere confirmación
        PAD->>APP: Confirmar lectura
        APP->>COM: Confirmar lectura
        COM->>COM: Guarda confirmación con fecha y hora
        COM-->>APP: Lectura confirmada
        APP-->>PAD: Marcado como leído
    end
```

## CU-32 Consultar quién leyó un comunicado

**Actor principal:** Emisor / Dirección · **Módulo:** `comunicados` · **Fase:** 2

El emisor del comunicado, o la dirección, ve qué tutores lo leyeron y cuáles no.

**Flujo principal**
1. El usuario abre un comunicado enviado.
2. El sistema muestra el total de destinatarios, confirmados y pendientes.
3. El usuario ve el detalle por tutor y alumno, con la fecha de confirmación.

**Flujos alternativos**
- **3a. Reenviar a pendientes:** *Propuesta:* volver a avisar solo a quienes no confirmaron.

```mermaid
flowchart LR
    EMI["👤 Emisor"]
    DIR["👤 Dirección"]
    subgraph comunicados
        CU32(["CU-32 Consultar quién leyó"])
        CU31(["CU-31 Leer y confirmar"])
    end
    EMI --> CU32
    DIR --> CU32
    CU32 -.->|consulta| CU31
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Emisor o Dirección
    participant APP as App / Panel
    participant COM as comunicados
    participant NOT as notificaciones
    U->>APP: Abre un comunicado enviado
    APP->>COM: Estado de lectura
    COM->>COM: Verifica que sea el emisor o la dirección
    COM-->>APP: Totales, confirmados y pendientes
    APP-->>U: Resumen de lectura
    U->>APP: Ver detalle
    APP->>COM: Detalle por tutor y alumno
    COM-->>APP: Lista con fecha de confirmación
    APP-->>U: Detalle
    opt Reenviar a pendientes (propuesta)
        U->>APP: Reenviar
        APP->>COM: Reenviar a tutores sin confirmar
        COM->>NOT: Avisar solo a los pendientes
    end
```

---

# Módulo `observaciones` (fase 2)

Las llamadas de atención y las felicitaciones completan los cuatro tipos de registro del alumno, junto con la asistencia y las tareas no hechas (RN-11). Funcionan igual que las tareas no hechas: se registran, los padres reciben el aviso y quedan en el kardex.

## CU-42 Registrar una llamada de atención o una felicitación

**Actor principal:** Profesor / Regente · **Módulo:** `observaciones` · **Fase:** 2

El profesor registra una llamada de atención o una felicitación para uno o más alumnos de su materia. *Propuesta:* la regente también puede registrarlas, para cualquier alumno del colegio.

**Precondiciones**
- El profesor está asignado al paralelo del alumno (CU-10).

**Flujo principal**
1. El usuario elige el paralelo y, si es profesor, la materia.
2. Elige el tipo: llamada de atención o felicitación.
3. Escribe la descripción y marca a los alumnos.
4. El sistema guarda y publica `LlamadaAtencionRegistrada` o `FelicitacionRegistrada` por cada alumno.
5. `kardex` guarda el registro y `notificaciones` avisa a los tutores (CU-37).

**Flujos alternativos**
- **3a. Citar a los padres:** después de una llamada de atención, el profesor puede programar una entrevista (CU-33).

**Postcondiciones**
- El registro queda en el kardex de cada alumno marcado. Las felicitaciones se muestran aparte de las incidencias.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    REG["👤 Regente"]
    subgraph observaciones
        CU42(["CU-42 Llamada de atención o felicitación"])
    end
    subgraph reuniones
        CU33(["CU-33 Programar entrevista"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU37(["CU-37 Avisos"])
    end
    PRO --> CU42
    REG --> CU42
    CU33 -.->|«extend»| CU42
    CU42 -.->|LlamadaAtencionRegistrada / FelicitacionRegistrada| KAR
    CU42 -.->|LlamadaAtencionRegistrada / FelicitacionRegistrada| CU37
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Profesor o Regente
    participant APP as App
    participant OBS as observaciones
    participant ACA as academico
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    U->>APP: Elige paralelo y materia
    APP->>ACA: Alumnos del paralelo
    ACA-->>APP: Alumnos
    U->>APP: Tipo, descripción y alumnos marcados
    APP->>OBS: Registrar observación
    OBS->>OBS: Verifica asignación o rol de regente y guarda
    alt Llamada de atención
        OBS->>BUS: LlamadaAtencionRegistrada por alumno
    else Felicitación
        OBS->>BUS: FelicitacionRegistrada por alumno
    end
    OBS-->>APP: Registro guardado
    APP-->>U: Confirmación
    par Entrega del evento
        BUS->>KAR: Guarda el registro
    and
        BUS->>NOT: Aviso a los tutores (CU-37)
    end
```

## CU-43 Anular una llamada de atención o una felicitación

**Actor principal:** Profesor / Regente · **Módulo:** `observaciones` · **Fase:** 2

Quien registró la observación la anula si fue un error. No se borra: queda como anulada en el kardex.

**Precondiciones**
- La observación existe y la registró el mismo usuario.

**Flujo principal**
1. El usuario busca la observación.
2. Elige "Anular" e indica el motivo.
3. El sistema la marca como anulada, con quién y cuándo, y publica `ObservacionAnulada`.
4. `kardex` anota la anulación y `notificaciones` envía un aviso de corrección (CU-28).

**Flujos alternativos**
- **3a. Registro de otro usuario:** el sistema no permite anularlo.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    REG["👤 Regente"]
    subgraph observaciones
        CU43(["CU-43 Anular observación"])
        CU42(["CU-42 Registrar observación"])
    end
    KAR[["kardex"]]
    subgraph notificaciones
        CU28(["CU-28 Aviso de corrección"])
    end
    PRO --> CU43
    REG --> CU43
    CU43 -.->|requiere| CU42
    CU43 -.->|ObservacionAnulada| KAR
    CU43 -.->|ObservacionAnulada| CU28
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor U as Profesor o Regente
    participant APP as App
    participant OBS as observaciones
    participant BUS as Registro de eventos
    participant KAR as kardex
    participant NOT as notificaciones
    U->>APP: Busca la observación
    APP->>OBS: Consultar observaciones del usuario
    OBS-->>APP: Registros
    U->>APP: Anular con motivo
    APP->>OBS: Anular observación
    alt Registro propio
        OBS->>OBS: Marca como anulada con autor y hora
        OBS->>BUS: ObservacionAnulada
        OBS-->>APP: Observación anulada
        APP-->>U: Confirmación
        par Entrega del evento
            BUS->>KAR: Anota la anulación
        and
            BUS->>NOT: Aviso de corrección (CU-28)
        end
    else Registro de otro usuario
        OBS-->>APP: Sin permiso
        APP-->>U: No puede anularlo
    end
```

---

# Módulo `reuniones` (fase 2)

## CU-33 Programar una entrevista con fecha y horario

**Actor principal:** Profesor · **Módulo:** `reuniones` · **Fase:** 2

El profesor cita a los tutores de un alumno a una entrevista en una fecha y hora.

**Precondiciones**
- El alumno pertenece a uno de los cursos del profesor.

**Flujo principal**
1. El profesor elige al alumno.
2. Propone fecha, hora, lugar y motivo.
3. El sistema guarda la entrevista como propuesta y publica `EntrevistaPropuesta`.
4. Los tutores reciben el aviso (CU-37).

**Postcondiciones**
- La entrevista espera la respuesta del tutor (CU-34).

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph reuniones
        CU33(["CU-33 Programar entrevista"])
        CU34(["CU-34 Confirmar o pedir otra fecha"])
    end
    subgraph notificaciones
        CU37(["CU-37 Avisos de entrevistas"])
    end
    PRO --> CU33
    CU33 -.->|EntrevistaPropuesta| CU37
    CU34 -.->|responde a| CU33
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PRO as Profesor
    participant APP as App
    participant REU as reuniones
    participant ACA as academico
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    PRO->>APP: Elige al alumno
    APP->>ACA: Verificar que el alumno esté en sus cursos
    ACA-->>APP: Alumno y tutores
    PRO->>APP: Fecha, hora, lugar y motivo
    APP->>REU: Programar entrevista
    REU->>REU: Guarda la entrevista como propuesta
    REU->>BUS: EntrevistaPropuesta
    REU-->>APP: Entrevista propuesta
    APP-->>PRO: Esperando respuesta del tutor
    BUS->>NOT: Avisar a los tutores (CU-37)
```

## CU-34 Confirmar una entrevista o pedir otra fecha

**Actor principal:** Padre de familia · **Actor secundario:** Profesor · **Módulo:** `reuniones` · **Fase:** 2

El tutor acepta la fecha propuesta o pide otra.

**Precondiciones**
- Hay una entrevista propuesta (CU-33 o CU-36).

**Flujo principal**
1. El tutor abre la entrevista propuesta.
2. Elige "Confirmar".
3. El sistema la marca como confirmada y publica `EntrevistaConfirmada`.
4. El profesor recibe el aviso de confirmación.

**Flujos alternativos**
- **2a. Pedir otra fecha:** el tutor sugiere una fecha o escribe un motivo; el profesor recibe el pedido y propone una nueva fecha (vuelve a CU-33).

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    PRO["👤 Profesor"]
    subgraph reuniones
        CU34(["CU-34 Confirmar o pedir otra fecha"])
        CU33(["CU-33 Programar entrevista"])
    end
    subgraph notificaciones
        CU37(["CU-37 Avisos de entrevistas"])
    end
    PAD --> CU34
    CU34 -.->|requiere| CU33
    CU34 -.->|EntrevistaConfirmada| CU37
    CU37 --> PRO
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant REU as reuniones
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    actor PRO as Profesor
    PAD->>APP: Abre la entrevista propuesta
    APP->>REU: Obtener entrevista
    REU-->>APP: Fecha, hora, lugar y motivo
    alt Confirmar
        PAD->>APP: Confirmar
        APP->>REU: Confirmar entrevista
        REU->>REU: Marca como confirmada
        REU->>BUS: EntrevistaConfirmada
        BUS->>NOT: Avisar al profesor (CU-37)
        NOT-->>PRO: Entrevista confirmada
    else Pedir otra fecha
        PAD->>APP: Fecha sugerida o motivo
        APP->>REU: Pedir otra fecha
        REU->>REU: Marca como reprogramación pedida
        REU->>NOT: Avisar al profesor
        NOT-->>PRO: El tutor pide otra fecha (vuelve a CU-33)
    end
```

## CU-35 Solicitar una reunión

**Actor principal:** Padre de familia · **Actor secundario:** Profesor · **Módulo:** `reuniones` · **Fase:** 2

El tutor pide una reunión a un profesor de su hijo.

**Flujo principal**
1. El tutor elige al hijo y luego a uno de sus profesores.
2. Escribe el motivo y, si quiere, días u horarios de preferencia.
3. El sistema guarda la solicitud y avisa al profesor.

**Postcondiciones**
- El profesor responde con CU-36.

*Propuesta:* el diseño no define un evento para la solicitud; se sugiere `ReunionSolicitada`.

```mermaid
flowchart LR
    PAD["👤 Padre de familia"]
    PRO["👤 Profesor"]
    subgraph reuniones
        CU35(["CU-35 Solicitar reunión"])
        CU36(["CU-36 Responder solicitud"])
    end
    subgraph notificaciones
        CU37(["CU-37 Avisos"])
    end
    PAD --> CU35
    CU35 -.->|ReunionSolicitada *propuesto*| CU37
    CU37 --> PRO
    CU36 -.->|responde a| CU35
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PAD as Padre de familia
    participant APP as App
    participant ACA as academico
    participant REU as reuniones
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    actor PRO as Profesor
    PAD->>APP: Elige al hijo
    APP->>ACA: Profesores del hijo
    ACA-->>APP: Profesores con su materia
    PAD->>APP: Elige profesor, motivo y preferencias
    APP->>REU: Solicitar reunión
    REU->>REU: Guarda la solicitud como pendiente
    REU->>BUS: ReunionSolicitada (propuesto)
    REU-->>APP: Solicitud enviada
    APP-->>PAD: Confirmación
    BUS->>NOT: Avisar al profesor (CU-37)
    NOT-->>PRO: Nueva solicitud de reunión
```

## CU-36 Responder una solicitud de reunión

**Actor principal:** Profesor · **Módulo:** `reuniones` · **Fase:** 2

El profesor responde a la solicitud del tutor proponiendo fecha y horario.

**Precondiciones**
- Existe una solicitud pendiente (CU-35).

**Flujo principal**
1. El profesor abre la solicitud.
2. Propone fecha, hora y lugar.
3. El sistema convierte la solicitud en una entrevista propuesta (como en CU-33) y publica `EntrevistaPropuesta`.
4. El tutor recibe el aviso y responde con CU-34.

**Flujos alternativos**
- **2a. Rechazar la solicitud:** el profesor indica el motivo y el tutor recibe el aviso.

```mermaid
flowchart LR
    PRO["👤 Profesor"]
    subgraph reuniones
        CU36(["CU-36 Responder solicitud"])
        CU35(["CU-35 Solicitar reunión"])
        CU33(["CU-33 Programar entrevista"])
    end
    subgraph notificaciones
        CU37(["CU-37 Avisos de entrevistas"])
    end
    PRO --> CU36
    CU36 -.->|requiere| CU35
    CU36 -.->|«include»| CU33
    CU36 -.->|EntrevistaPropuesta| CU37
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor PRO as Profesor
    participant APP as App
    participant REU as reuniones
    participant BUS as Registro de eventos
    participant NOT as notificaciones
    actor PAD as Padre de familia
    PRO->>APP: Abre la solicitud pendiente
    APP->>REU: Obtener solicitud
    REU-->>APP: Motivo y preferencias del tutor
    alt Proponer fecha
        PRO->>APP: Fecha, hora y lugar
        APP->>REU: Responder con propuesta
        REU->>REU: Convierte la solicitud en entrevista propuesta
        REU->>BUS: EntrevistaPropuesta
        BUS->>NOT: Avisar al tutor (CU-37)
        NOT-->>PAD: Propuesta de entrevista (responde con CU-34)
    else Rechazar
        PRO->>APP: Motivo del rechazo
        APP->>REU: Rechazar solicitud
        REU->>NOT: Avisar al tutor
        NOT-->>PAD: Solicitud rechazada con el motivo
    end
```

---

# Avisos y vista general (fase 2)

## CU-37 Enviar avisos de comunicados y entrevistas

**Actor principal:** Sistema · **Actores secundarios:** Padre de familia, Profesor, Servicio push, Servidor de correo · **Módulo:** `notificaciones` · **Fase:** 2

El sistema avisa a los destinatarios cuando se publica un comunicado, cambia el estado de una entrevista o se registra una llamada de atención o una felicitación.

**Disparador:** eventos `ComunicadoPublicado`, `EntrevistaPropuesta`, `EntrevistaConfirmada`, `LlamadaAtencionRegistrada` y `FelicitacionRegistrada` (y `ReunionSolicitada`, si se adopta la propuesta de CU-35). Además, `CuentaDadaDeBaja` da de baja los dispositivos del tutor y no genera aviso.

**Flujo principal**
1. El worker recibe el evento.
2. Determina los destinatarios: tutores con cuenta activa en comunicados, propuestas, llamadas de atención y felicitaciones; el profesor en confirmaciones y solicitudes. Las llamadas de atención y las felicitaciones se agrupan con los demás avisos del alumno en el día, como en CU-27.
3. Envía push y correo, y guarda el envío en el historial.

**Flujos alternativos**
- **3a. Comunicado masivo (un nivel completo):** el envío se hace por partes en el worker para no afectar la API.
- **3b. Falla el envío:** se reintenta desde el registro de eventos (outbox).

```mermaid
flowchart LR
    SIS["⚙️ Sistema (evento)"]
    PAD["👤 Padre de familia"]
    PRO["👤 Profesor"]
    PUSH["📱 Servicio push"]
    MAIL["✉️ Servidor de correo"]
    subgraph notificaciones
        CU37(["CU-37 Avisos de comunicados y entrevistas"])
    end
    SIS -->|ComunicadoPublicado / EntrevistaPropuesta / EntrevistaConfirmada / LlamadaAtencionRegistrada / FelicitacionRegistrada| CU37
    CU37 --> PUSH
    CU37 --> MAIL
    PUSH --> PAD
    PUSH --> PRO
    MAIL --> PAD
    MAIL --> PRO
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    participant BUS as Registro de eventos
    participant NOT as Worker · notificaciones
    participant ACA as academico
    participant PUSH as Servicio push
    participant MAIL as Servidor de correo
    actor DES as Tutores o Profesor
    BUS->>NOT: ComunicadoPublicado, EntrevistaPropuesta, EntrevistaConfirmada, LlamadaAtencionRegistrada o FelicitacionRegistrada
    alt Comunicado, entrevista propuesta, llamada de atención o felicitación
        NOT->>ACA: Tutores destinatarios
        ACA-->>NOT: Tutores
        NOT->>NOT: Descarta tutores con la cuenta dada de baja
    else Entrevista confirmada o solicitud
        NOT->>ACA: Profesor de la entrevista
        ACA-->>NOT: Profesor
    end
    loop Por lotes de destinatarios
        NOT->>PUSH: Enviar push
        PUSH-->>DES: Aviso en el celular
        NOT->>MAIL: Enviar correo
        MAIL-->>DES: Aviso por correo
    end
    NOT->>NOT: Guarda en el historial de envíos
    Note over BUS,NOT: Los envíos masivos se hacen por lotes en el worker<br/>y los fallidos se reintentan desde el registro de eventos
```

## CU-38 Consultar la vista general del colegio

**Actor principal:** Dirección · **Módulo:** Varios (solo lectura) · **Fase:** 2

La dirección ve toda la información del colegio en un panel, sin poder modificar nada.

**Flujo principal**
1. La directora abre la vista general.
2. El sistema muestra indicadores del día y del periodo: asistencia por curso, faltantes del día relevados por la regente, faltas y atrasos, tareas no hechas, llamadas de atención y felicitaciones, comunicados con su porcentaje de lectura y entrevistas programadas.
3. La directora entra al detalle de un curso, un alumno o un comunicado.
4. Desde un alumno puede abrir su kardex (CU-24).

**Postcondiciones**
- Ningún dato cambia: todas las pantallas de esta vista son de solo lectura.

```mermaid
flowchart LR
    DIR["👤 Dirección"]
    CU38(["CU-38 Vista general del colegio"])
    ACA[["academico"]]
    ASI[["asistencia"]]
    TAR[["tareas"]]
    OBS[["observaciones"]]
    KAR[["kardex"]]
    COM[["comunicados"]]
    REU[["reuniones"]]
    CU24(["CU-24 Consultar el kardex"])
    DIR --> CU38
    CU38 -.->|lectura| ACA
    CU38 -.->|lectura| ASI
    CU38 -.->|lectura| TAR
    CU38 -.->|lectura| OBS
    CU38 -.->|lectura| KAR
    CU38 -.->|lectura| COM
    CU38 -.->|lectura| REU
    CU24 -.->|«extend»| CU38
```

**Diagrama de secuencia**

```mermaid
sequenceDiagram
    autonumber
    actor DIR as Dirección
    participant PAN as Panel web
    participant ACA as academico
    participant ASI as asistencia
    participant TAR as tareas
    participant OBS as observaciones
    participant COM as comunicados
    participant REU as reuniones
    participant KAR as kardex
    DIR->>PAN: Abre la vista general
    par Indicadores en solo lectura
        PAN->>ASI: Asistencia y faltantes del día y del periodo por curso
        ASI-->>PAN: Indicadores de asistencia
    and
        PAN->>TAR: Tareas no hechas del periodo
        TAR-->>PAN: Totales
    and
        PAN->>OBS: Llamadas de atención y felicitaciones del periodo
        OBS-->>PAN: Totales
    and
        PAN->>COM: Comunicados y porcentaje de lectura
        COM-->>PAN: Resumen de comunicados
    and
        PAN->>REU: Entrevistas programadas
        REU-->>PAN: Agenda de entrevistas
    end
    PAN-->>DIR: Panel con indicadores
    DIR->>PAN: Entra al detalle de un curso
    PAN->>ACA: Alumnos del curso
    ACA-->>PAN: Alumnos
    opt Ver el kardex de un alumno
        DIR->>PAN: Abre el kardex
        PAN->>KAR: Consultar kardex (CU-24)
        KAR-->>PAN: Kardex del alumno
    end
    Note over PAN,KAR: Ninguna pantalla de esta vista permite modificar datos
```

---

## Propuestas para confirmar

Estos puntos no estaban en el diseño y aparecieron al detallar los casos:

- [ ] **CU-02:** dar de baja el dispositivo para los avisos push al cerrar sesión.
- [ ] **CU-19:** permitir pasar lista sin conexión y enviarla al recuperarla.
- [ ] **CU-20:** definir un plazo para que el profesor corrija; después, solo el regente.
- [ ] **CU-25:** el PDF del kardex queda disponible 1 hora para descargar; después se borra y el pedido pasa a `VENCIDA`.
- [ ] **CU-23:** agregar el evento `TareaNoHechaAnulada` al módulo `tareas` para que `kardex` y `notificaciones` se enteren de la anulación.
- [ ] **CU-32:** reenviar el comunicado solo a los tutores que no lo confirmaron.
- [ ] **CU-35:** agregar el evento `ReunionSolicitada` al módulo `reuniones` para avisar al profesor.
- [ ] **CU-01:** al alcanzar el máximo de dispositivos, permitir cerrar la sesión de otro dispositivo para ingresar en el actual. El máximo por defecto sería 3.
- [ ] **CU-13:** 20 filas por página en la tabla de tutores, ordenadas por apellido.
- [ ] **CU-30:** límites para las imágenes de un comunicado: hasta 5, JPG o PNG, de 2 MB cada una.
- [ ] **CU-42:** que la regente también pueda registrar llamadas de atención y felicitaciones.

## Preguntas abiertas por las reglas nuevas

- [x] **CU-21:** las licencias llegan en persona, por llamada telefónica o por chat de WhatsApp, nunca desde la app del padre. La regente las registra indicando el medio.
- [ ] **CU-30:** ¿quién puede enviar comunicados con imágenes? ¿Cualquier emisor o solo con autorización de la dirección?
- [x] **CU-39:** si la regente marca a un alumno como faltante y luego un profesor lo marca presente, el estado general se corrige solo, se guarda el histórico y se puede ver desde la app móvil (CU-39, 3b y 6a; CU-29, 3a).
- [ ] **CU-39, 3b:** si el profesor marca al alumno con atraso, ¿el faltante pasa a atraso (*propuesta*) o a presente?
- [x] **CU-12:** el código del alumno se guarda como `long`, lo entrega el colegio y nunca cambia.
- [ ] **CU-44:** ¿quién ve el reporte de sesiones y accesos: el administrativo, la dirección o el soporte técnico de la empresa desarrolladora? ¿En qué fase se construye?
- [ ] **CU-01, 1b:** ¿se bloquea de forma temporal una IP con muchos intentos fallidos? ¿Con qué límites?
