# school_holandes

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Compilar la versión final

```bash
flutter build appbundle \
  --dart-define=API_BASE_URL=https://tu-dominio/api/v1 \
  --dart-define=WEB_BASE_URL=https://tu-dominio \
  --dart-define=USE_REAL_PUSH=true
```

La compilación se detiene si falta `android/key.properties`, `android/app/google-services.json` o alguna de estas variables.
