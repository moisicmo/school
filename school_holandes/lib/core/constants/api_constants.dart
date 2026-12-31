class ApiConstants {
  const ApiConstants._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);

  static const contentTypeHeader = 'Content-Type';
  static const jsonContentType = 'application/json';
  static const authorizationHeader = 'Authorization';
  static const bearerPrefix = 'Bearer ';

  static const errorCodeKey = 'codigo';
  static const pageParam = 'pagina';
  static const pageSizeParam = 'tamanio';
  static const pageContentKey = 'contenido';
  static const pageNumberKey = 'pagina';
  static const totalPagesKey = 'totalPaginas';
  static const firstPage = 0;
  static const defaultPageSize = 20;

  static const unauthorizedStatus = 401;
  static const forbiddenStatus = 403;
  static const notFoundStatus = 404;
  static const conflictStatus = 409;
  static const tooManyRequestsStatus = 429;

  static const loginEndpoint = '/auth/login';
  static const logoutEndpoint = '/auth/logout';
  static const refreshEndpoint = '/auth/renovar';
  static const authPathPrefix = '/auth/';
  static const pushTokenPrefix = 'fcm:';
  static const profileEndpoint = '/mi/perfil';
  static const childrenEndpoint = '/mi/hijos';

  static String noticeEndpoint(String noticeId) => '/mi/avisos/$noticeId';

  static String markNoticeReadEndpoint(String noticeId) {
    return '/mi/avisos/$noticeId/leido';
  }


  static const activationEndpoint = '/auth/activacion';
  static const recoveryEndpoint = '/auth/recuperacion';
  static const recoveryConfirmEndpoint = '/auth/recuperacion/confirmar';
  static const passwordEndpoint = '/mi/clave';
  static const devicesEndpoint = '/mi/dispositivos';
  static const interviewsEndpoint = '/mi/entrevistas';

  static String confirmInterviewEndpoint(String interviewId) {
    return '/entrevistas/$interviewId/confirmar';
  }

  static String rescheduleInterviewEndpoint(String interviewId) {
    return '/entrevistas/$interviewId/pedir-otra-fecha';
  }

  static const communicationsEndpoint = '/mi/comunicados';

  static String confirmCommunicationEndpoint(String communicationId) {
    return '$communicationsEndpoint/$communicationId/confirmar';
  }

  static String childNoticesEndpoint(int studentCode) {
    return '/mi/hijos/$studentCode/avisos';
  }

  static const assignmentsEndpoint = '/mi/asignaciones';
  static const attendanceListsEndpoint = '/asistencia/listas';
  static const myAttendanceListsEndpoint = '/asistencia/mis-listas';
  static const attendancePreloadEndpoint = '/asistencia/precarga';
  static const missingTasksEndpoint = '/tareas-no-hechas';

  static const dateParam = 'fecha';
  static const typeParam = 'tipo';
  static const scheduleParam = 'horarioClaseId';
  static const subjectAttendanceType = 'MATERIA';
  static const correctionDataPart = 'datos';

  static String attendanceListEndpoint(String listId) {
    return '$attendanceListsEndpoint/$listId';
  }

  static String correctionEndpoint(String recordId) {
    return '/asistencia/registros/$recordId/correcciones';
  }

  static const controlEndpoint = '/asistencia/control';
  static const licensesEndpoint = '/asistencia/licencias';
  static const studentsEndpoint = '/alumnos';
  static const searchParam = 'buscar';
  static const licenseDataPart = 'datos';

  static String convertAbsencesEndpoint(String licenseId) {
    return '$licensesEndpoint/$licenseId/convertir-faltas';
  }
}
