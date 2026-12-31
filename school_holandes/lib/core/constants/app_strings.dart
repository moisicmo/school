class AppStrings {
  const AppStrings._();

  static const appName = 'Agenda escolar';
  static const schoolName = 'Unidad Educativa Privada Boliviano Holandes';
  static const schoolShortName = 'U. E. P. Boliviano Holandes';
  static const crestLabel = 'Escudo del colegio Boliviano Holandes';

  static const loginTitle = 'Iniciar sesión';
  static const loginSubtitle = 'Ingresa con tu usuario o tu correo.';
  static const usernameLabel = 'Usuario o correo';
  static const passwordLabel = 'Contraseña';
  static const loginButton = 'Ingresar';
  static const notificationsBanner =
      'Los avisos de faltas, atrasos y tareas llegan a este celular en el momento.';
  static const showPassword = 'Mostrar contraseña';
  static const hidePassword = 'Ocultar contraseña';

  static const navHome = 'Inicio';
  static const navNotices = 'Avisos';
  static const navCommunications = 'Comunicados';
  static const navInterviews = 'Entrevistas';
  static const comingSoon = 'Próximamente';

  static const myProfile = 'Mi perfil';
  static const logout = 'Cerrar sesión';

  static const todayInClasses = 'Hoy en clases';
  static const noClassesToday = 'Sin clases hoy';

  static const statusPresent = 'Presente';
  static const statusAbsent = 'Falta';
  static const statusLate = 'Atraso';

  static const noticesTitle = 'Avisos';
  static const noticesSubtitle = 'Lo más reciente primero';
  static const filterAll = 'Todos';
  static const today = 'HOY';
  static const yesterday = 'AYER';
  static const newNotice = '● Nuevo';
  static const noNotices = 'No hay avisos';

  static const communicationsTitle = 'Comunicados';
  static const communicationsSubtitle = 'Del colegio y de los profesores';
  static const noCommunications = 'No hay comunicados';
  static const noPendingCommunications = 'No tienes comunicados sin confirmar';
  static const confirmRead = 'Confirmar que lo leí';
  static const communicationRead = 'Leído';
  static const confirmFailed = 'No se pudo confirmar. Intenta de nuevo.';
  static const yesterdayLower = 'ayer';

  static const firstLoginTitle = 'Primer ingreso';
  static const activateTitle = 'Activa tu cuenta';
  static const activateSubtitle =
      'Confirma tus datos y crea tu propia contraseña.';
  static const activateButton = 'Activar cuenta';
  static const repeatPasswordShortLabel = 'Repite la contraseña';
  static const invalidPhone = 'Escribe un celular válido';
  static const emailInUse = 'Ese correo ya está en uso por otra cuenta';
  static const alreadyActive = 'Esta cuenta ya está activada';
  static const activationExpired =
      'La activación venció. Vuelve a ingresar con tu usuario inicial.';

  static String activateGreeting(String name) =>
      'Hola, $name. Confirma tus datos y crea tu propia contraseña.';

  static const recoveryTitle = 'Recuperar contraseña';
  static const forgotPassword = '¿Olvidaste tu contraseña?';
  static const forgotPasswordQuestion = '¿Olvidaste tu contraseña?';
  static const recoveryBody =
      'Escribe el correo de tu cuenta. Te enviaremos un enlace de un solo '
      'uso, válido por 30 minutos.';
  static const sendLink = 'Enviar enlace';
  static const invalidEmail = 'Escribe un correo válido';
  static const tooManyRequests = 'Demasiados intentos. Intenta más tarde.';
  static const recoverySentTitle = 'Revisa tu correo';
  static const backToLogin = 'Volver al ingreso';

  static String recoverySentBody(String email) =>
      'Si $email corresponde a una cuenta, te enviamos un enlace para crear '
      'una contraseña nueva. Es de un solo uso y vence en 30 minutos.';

  static const currentPasswordLabel = 'Contraseña actual';
  static const newPasswordLabel = 'Nueva contraseña';
  static const repeatPasswordLabel = 'Repite la nueva contraseña';
  static const passwordNeedsDigit = 'Al menos un número';
  static const passwordTooWeak = 'No cumple los requisitos';
  static const passwordsDoNotMatch = 'Las contraseñas no coinciden';
  static const wrongCurrentPassword = 'La contraseña actual es incorrecta';
  static const repeatedPassword =
      'La nueva contraseña debe ser distinta de la actual';
  static const passwordChanged = 'Contraseña actualizada';

  static String passwordMinLength(int length) => 'Mínimo $length caracteres';

  static const notificationsPromptTitle = 'Entérate al momento';
  static const notificationsPromptBody =
      'Activa las notificaciones para recibir en este celular las faltas, '
      'atrasos, tareas no hechas, comunicados y entrevistas de tus hijos.';
  static const allowNotifications = 'Permitir notificaciones';
  static const notNow = 'Ahora no';
  static const notificationsFallback =
      'Sin permiso, los avisos llegan por correo y en la app.';

  static const profileTitle = 'Mi perfil';
  static const guardianRole = 'Padre de familia';
  static const myChildren = 'Mis hijos';
  static const emailLabel = 'Correo';
  static const phoneLabel = 'Celular';
  static const notificationsLabel = 'Notificaciones';
  static const changePassword = 'Cambiar contraseña';
  static const updateRequiredTitle = 'Actualiza la aplicación';
  static const updateRequiredMessage =
      'Hay una versión nueva y necesitas instalarla para continuar.';
  static const updateButton = 'Actualizar';
  static const privacyPolicy = 'Política de privacidad';
  static const deleteAccount = 'Eliminar mi cuenta';

  static const interviewsTitle = 'Entrevistas';
  static const interviewsSubtitle = 'Con los profesores de tus hijos';
  static const interviewsPendingSection = 'POR RESPONDER';
  static const interviewsUpcomingSection = 'PRÓXIMAS';
  static const interviewsPastSection = 'ANTERIORES';
  static const interviewPending = 'Pendiente';
  static const interviewConfirmed = 'Confirmada';
  static const interviewWaiting = 'En espera';
  static const interviewDone = 'Realizada';
  static const interviewRejected = 'Rechazada';
  static const confirmInterview = 'Confirmar';
  static const askAnotherDate = 'Pedir otra fecha';
  static const pickDate = 'Elegir fecha';
  static const pickTime = 'Elegir hora';
  static const noteLabel = 'Nota (opcional)';
  static const sendRequest = 'Enviar pedido';
  static const noInterviews = 'No hay entrevistas';
  static const actionFailed = 'No se pudo completar. Intenta de nuevo.';

  static String aboutStudent(String name) => 'sobre $name';

  static String pendingFilter(int count) => 'Sin confirmar · $count';
  static String communicationFor(String names) => 'Para $names';
  static String todayAt(String time) => 'hoy · $time';
  static const dailySummary = 'Resumen del día';
  static const back = 'Volver';
  static const viewAllNotices = 'Ver todos los avisos';
  static const howWeNotified = 'Cómo te avisamos';
  static const registeredByPrefix = 'Registrada por ';
  static const registeredAtInfix = ' a las ';

  static const loadError ='No se pudo cargar la información';
  static const retry = 'Reintentar';

  static const requiredField = 'Este campo es obligatorio';
  static const invalidCredentials = 'Usuario o contraseña incorrectos';
  static const connectionError = 'No hay conexión con el servidor';
  static const unexpectedError = 'Ocurrió un error inesperado';
  static const inactiveAccount = 'Tu cuenta está desactivada';
  static const deviceLimitReached =
      'Ya tienes la sesión abierta en el máximo de dispositivos';
  static const ipBlocked = 'Demasiados intentos. Intenta más tarde';
  static const activationRequired = 'Tu cuenta aún no está activada';

  static const tagNotice = 'Aviso';
  static const tagAbsence = 'Falta';
  static const tagDelay = 'Atraso';
  static const tagLicense = 'Licencia';
  static const tagMissingDay = 'Faltante del día';
  static const tagMissingTask = 'Tarea no hecha';
  static const tagReprimand = 'Llamada de atención';
  static const tagCongratulation = 'Felicitación';
  static const tagPresent = 'Presente';
  static const tagCorrection = 'Corrección';
  static const tagCommunication = 'Comunicado';
  static const tagInterview = 'Entrevista';
  static const tagObservation = 'Observación';

  static const weekdaysShort = [
    'lun',
    'mar',
    'mié',
    'jue',
    'vie',
    'sáb',
    'dom',
  ];

  static const monthsShort = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static const weekdaysLong = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const monthsLong = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static String longDate(String weekday, int day, String month) {
    return '$weekday $day de $month';
  }

  static String incidents(int count) {
    return count == 1 ? '1 incidencia' : '$count incidencias';
  }

  static String incidentTitle(String status, String subject) {
    return '$status · $subject';
  }

  static String classBlock(String start, String end) {
    return 'Bloque $start – $end';
  }

  static String pushDelivery(String time) {
    return 'Notificación en tu celular · $time';
  }

  static String emailDelivery(String time) => 'Correo enviado · $time';

  static String kardexNote(String name) {
    return 'Las incidencias quedan en el kardex de $name con fecha, materia y '
        'quién las registró. Si el profesor se equivoca, recibirás un aviso de '
        'corrección.';
  }

  static String greeting(String name) => 'Hola, $name';

  static String thisMonth(String name) => 'Este mes · $name';

  static String newNotifications(int count) => 'Avisos, $count nuevos';

  static String absences(int count) => count == 1 ? 'Falta' : 'Faltas';

  static String delays(int count) => count == 1 ? 'Atraso' : 'Atrasos';

  static String pendingTasks(int count) {
    return count == 1 ? 'Tarea no hecha' : 'Tareas no hechas';
  }

  static const teacherRole = 'Docente';
  static const navClasses = 'Clases';
  static const navTasks = 'Tareas';
  static const myClassesToday = 'Mis clases de hoy';
  static const classesHint =
      'Toca una clase pendiente para pasar lista, o una ya tomada para '
      'corregirla.';
  static const classTaken = 'Tomada';
  static const classPending = 'Pendiente';
  static const markPresent = 'Presente';
  static const markAbsent = 'Falta';
  static const markLate = 'Atraso';
  static const markLicense = 'Licencia';
  static const markOnlyAbsences = 'Marca solo faltas y atrasos';
  static const allPresent = 'Todos presentes';
  static const validLicense = 'Licencia vigente';
  static const saveList = 'Guardar lista';
  static const attendanceSaveFailed = 'No se pudo guardar la lista';
  static const listAlreadyTaken = 'Esta lista ya fue tomada';
  static const fixMarkTitle = 'Corregir marca';
  static const reasonRequired = 'Motivo (obligatorio)';
  static const reasonMaxLength = 200;
  static const correctionNote =
      'El registro original no se borra y los padres reciben un aviso de '
      'corrección.';
  static const saveCorrection = 'Guardar corrección';
  static const correctionSaved = 'Corrección guardada';
  static const correctionFailed = 'No se pudo guardar la corrección';
  static const sameMarkError = 'La marca nueva es igual a la actual';
  static const correctionExpired = 'Venció el plazo para corregir esta lista';
  static const licenseMediumLabel = '¿Cómo se avisó la licencia?';
  static const mediumInPerson = 'Presencial';
  static const mediumPhone = 'Teléfono';
  static const mediumWhatsapp = 'WhatsApp';
  static const missingTasksTitle = 'Tareas no hechas';
  static const pickClass = 'Clase';
  static const whichTask = '¿Qué tarea?';
  static const taskDescriptionMaxLength = 300;
  static const whoDidNotDoIt = 'MARCA QUIÉNES NO LA HICIERON';
  static const taskFailed = 'No se pudo registrar la tarea';
  static const taskRegistered = 'Tarea registrada y padres avisados';
  static const mySubjects = 'Mis materias';

  static String classRange(String start, String end) => '$start – $end';

  static String classTitle(String subject, String parallel) {
    return '$subject · $parallel';
  }

  static String attendanceSubtitle(String date, String start, String end) {
    return '$date · ${classRange(start, end)}';
  }

  static String listTakenAt(String time) => 'Lista tomada a las $time';

  static String currentMark(String name, String mark) => '$name · ahora: $mark';

  static String registerAndNotify(int count) => 'Registrar ($count) y avisar';

  static String attendanceSaved(int absences, int delays) {
    return 'Lista guardada · $absences faltas, $delays atrasos';
  }

  static const regentRole = 'Regente';
  static const navLists = 'Listas';
  static const navLicenses = 'Licencias';
  static const listsToday = 'Listas de hoy';
  static const listsTaken = 'Listas tomadas';
  static const pendingStat = 'Pendientes';
  static const pendingGroup = 'PENDIENTES';
  static const takenGroup = 'TOMADAS';
  static const controlPending = 'Lista de faltantes pendiente';
  static const noParallels = 'No hay paralelos para hoy';
  static const newLicense = 'Nueva licencia';
  static const justifyAbsence = 'Justifica una ausencia';
  static const studentLabel = 'Alumno';
  static const pickStudent = 'Elegir alumno';
  static const searchStudent = 'Buscar alumno';
  static const noStudentsFound = 'No se encontraron alumnos';
  static const sinceLabel = 'Desde';
  static const untilLabel = 'Hasta';
  static const reasonLabel = 'Motivo';
  static const licenseMaxLength = 200;
  static const licenseNote =
      'Durante esas fechas el alumno aparece marcado con licencia al pasar '
      'lista.';
  static const receivedVia = '¿Cómo se recibió?';
  static const registerLicense = 'Registrar licencia';
  static const activeGroup = 'VIGENTES';
  static const noActiveLicenses = 'No hay licencias vigentes';
  static const licenseRegistered = 'Licencia registrada';
  static const licenseFailed = 'No se pudo registrar la licencia';
  static const hourLimitExceeded =
      'Pasó la hora límite para licencias de hoy. Regístrala desde mañana.';
  static const invalidDates = 'La fecha final es anterior a la inicial';
  static const overlappingLicense = 'El alumno ya tiene una licencia en esas fechas';
  static const pickStudentFirst = 'Elige un alumno';
  static const convertAbsencesTitle = '¿Convertir faltas?';
  static const convert = 'Convertir';
  static const absencesConverted = 'Faltas convertidas a licencia';
  static const convertFailed = 'No se pudieron convertir las faltas';

  static String absenteeCount(int count) {
    if (count == 0) return 'sin incidencias';
    return count == 1 ? '1 faltante' : '$count faltantes';
  }

  static String convertAbsencesBody(int count) {
    return count == 1
        ? 'El alumno tiene 1 falta en esas fechas. ¿La cambias a licencia?'
        : 'El alumno tiene $count faltas en esas fechas. ¿Las cambias a '
              'licencia?';
  }

  static String licenseLine(String range, String reason) => '$range · $reason';

  static const resetPasswordTitle = 'Nueva contraseña';
  static const resetPasswordHeading = 'Crea tu contraseña nueva';
  static const resetPasswordSubtitle = 'La anterior dejará de funcionar.';
  static const savePassword = 'Guardar contraseña';
  static const resetLinkExpired =
      'El enlace venció o ya fue usado. Pide uno nuevo.';
  static const passwordResetDone =
      'Contraseña actualizada. Ingresa con la nueva.';

  static const sessionExpired = 'Tu sesión venció. Ingresa de nuevo.';

  static const loadMore = 'Ver más';

  static const deviceLimitTitle = 'Límite de dispositivos';
  static const deviceLimitHint = 'Elige una sesión para cerrarla y continuar.';
  static const studentDayUnavailable =
      'El resumen de clases todavía no está disponible.';
  static const correctionsTitle = 'Correcciones';
  static const discardAttendanceTitle = '¿Salir sin guardar?';
  static const discardAttendanceBody = 'Se perderán las marcas de esta lista.';
  static const discard = 'Salir';
  static const keepEditing = 'Seguir';

  static String lastUsed(String when) => 'Último uso: $when';
}
