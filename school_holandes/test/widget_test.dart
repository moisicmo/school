import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_holandes/main.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> login(WidgetTester t, String user) async {
    await t.pumpWidget(const MyApp());
    await t.enterText(find.byType(TextField).first, user);
    await t.ensureVisible(find.text('Ingresar'));
    await t.tap(find.text('Ingresar'));
    await t.pumpAndSettle();
  }

  testWidgets('padre recorre sus pestañas', (t) async {
    await login(t, 'rgutierrez');
    expect(find.text('Hola, Roberto'), findsOneWidget);
    for (final tab in ['Avisos', 'Comunicados', 'Entrevistas', 'Inicio']) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
    }
    await t.tap(find.byTooltip('Mi perfil'));
    await t.pumpAndSettle();
    expect(find.text('Mis hijos'), findsOneWidget);
  });

  testWidgets('profesor pasa lista y guarda', (t) async {
    await login(t, 'cmendoza');
    await t.tap(find.text('Pendiente'));
    await t.pumpAndSettle();
    await t.tap(find.text('Guardar lista'));
    await t.pumpAndSettle();
    expect(find.text('Lista guardada'), findsOneWidget);
  });

  testWidgets('regente carga listas y licencias', (t) async {
    await login(t, 'regente');
    expect(find.text('Listas de hoy'), findsOneWidget);
    await t.tap(find.text('Licencias'));
    await t.pumpAndSettle();
    expect(find.text('Nueva licencia'), findsOneWidget);
  });

  testWidgets('recuperar contraseña', (t) async {
    await t.pumpWidget(const MyApp());
    await t.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
    await t.tap(find.text('¿Olvidaste tu contraseña?'));
    await t.pumpAndSettle();
    await t.tap(find.text('Enviar enlace'));
    await t.pumpAndSettle();
    expect(find.textContaining('Si el correo está registrado'), findsOneWidget);
  });
}
