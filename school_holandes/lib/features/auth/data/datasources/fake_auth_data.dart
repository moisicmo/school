class FakeAuthData {
  const FakeAuthData._();

  static const username = 'rgutierrez';
  static const password = 'holandes123';
  static const accessToken = 'fake-access-token';
  static const refreshToken = 'fake-refresh-token';
  static const latency = Duration(milliseconds: 600);
  static const accessTokenLifetime = Duration(minutes: 15);

  static const limitedUsername = 'jperez';
  static const openSessionId = 'fake-open-session-1';

  static Map<String, dynamic> deviceLimitProblem(DateTime now) {
    return {
      'codigo': 'LIMITE_DISPOSITIVOS',
      'maximo': 2,
      'sesionesAbiertas': [
        {
          'id': openSessionId,
          'descripcion': 'Samsung Galaxy A15',
          'ultimoUsoEn': now.subtract(const Duration(days: 1)).toIso8601String(),
        },
        {
          'id': 'fake-open-session-2',
          'descripcion': 'Xiaomi Redmi 13',
          'ultimoUsoEn': now.subtract(const Duration(days: 4)).toIso8601String(),
        },
      ],
    };
  }

  static const teacherUsername = 'cmendoza';
  static const regentUsername = 'rchoque';
  static const pendingUsername = 'mlopez';
  static const pendingPassword = 'inicial123';
  static const activationToken = 'fake-activation-token';
  static const resetToken = 'fake-reset-token';

  static Map<String, dynamic> activationPendingResponse(DateTime now) {
    return {
      'tokenAcceso': activationToken,
      'tokenRenovacion': null,
      'expiraEn': now.add(accessTokenLifetime).toIso8601String(),
      'sesionId': null,
      'usuario': {
        'id': 'fake-pending-user-id',
        'nombreCompleto': 'María López',
        'roles': ['PADRE'],
        'estado': 'PENDIENTE_ACTIVACION',
      },
      'requiereActivacion': true,
    };
  }

  static Map<String, dynamic> loginResponse(DateTime now) {
    return {
      'tokenAcceso': accessToken,
      'tokenRenovacion': refreshToken,
      'expiraEn': now.add(accessTokenLifetime).toIso8601String(),
      'sesionId': 'fake-session-id',
      'usuario': {
        'id': 'fake-user-id',
        'nombreCompleto': 'Roberto Gutiérrez',
        'roles': ['PADRE'],
        'estado': 'ACTIVO',
      },
      'requiereActivacion': false,
    };
  }

  static Map<String, dynamic> teacherLoginResponse(DateTime now) {
    return {
      ...loginResponse(now),
      'usuario': {
        'id': 'fake-teacher-id',
        'nombreCompleto': 'Carla Mendoza',
        'roles': ['PROFESOR'],
        'estado': 'ACTIVO',
      },
    };
  }

  static Map<String, dynamic> regentLoginResponse(DateTime now) {
    return {
      ...loginResponse(now),
      'usuario': {
        'id': 'fake-regent-id',
        'nombreCompleto': 'Rosa Choque',
        'roles': ['REGENTE'],
        'estado': 'ACTIVO',
      },
    };
  }
}
