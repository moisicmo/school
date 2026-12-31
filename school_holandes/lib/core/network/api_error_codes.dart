class ApiErrorCodes {
  const ApiErrorCodes._();

  static const invalidCredentials = 'CREDENCIALES_INVALIDAS';
  static const inactiveAccount = 'CUENTA_INACTIVA';
  static const deviceLimit = 'LIMITE_DISPOSITIVOS';
  static const ipBlocked = 'IP_BLOQUEADA';
  static const sessionClosed = 'SESION_CERRADA';
  static const alreadyActive = 'CUENTA_YA_ACTIVA';
  static const emailInUse = 'CORREO_EN_USO';
  static const wrongCurrentPassword = 'CLAVE_ACTUAL_INCORRECTA';
  static const repeatedPassword = 'CLAVE_REPETIDA';
  static const invalidResetToken = 'TOKEN_INVALIDO_O_VENCIDO';
  static const listAlreadyTaken = 'LISTA_YA_TOMADA';
  static const sameMark = 'MISMA_MARCA';
  static const correctionWindowExpired = 'PLAZO_CORRECCION_VENCIDO';
  static const futureDate = 'FECHA_FUTURA';
  static const noStudents = 'SIN_ALUMNOS';
  static const hourLimitExceeded = 'HORA_LIMITE_SUPERADA';
  static const invalidDates = 'FECHAS_INVALIDAS';
  static const overlappingLicense = 'LICENCIA_SUPERPUESTA';
}
