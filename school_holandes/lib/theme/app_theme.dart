import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tokens del sistema de diseño "Agenda escolar".
class C {
  static const primary = Color(0xFF1B3C7E);
  static const primarySoft = Color(0xFFE8EEF9);
  static const primaryInk = Color(0xFF12295A);
  static const onPrimaryMuted = Color(0xFFD6E0F5);
  static const escudo = Color(0xFFB42B2F);
  static const bg = Color(0xFFF5F7FB);
  static const surface = Colors.white;
  static const ink = Color(0xFF141C33);
  static const muted = Color(0xFF5B6178);
  static const line = Color(0xFFE9EDF5);
  static const lineStrong = Color(0xFFD5D8E6);
  static const badge = Color(0xFFD92D20);
}

const double rCard = 22;

enum Kind { presente, falta, atraso, licencia, tarea, correccion }

extension KindStyle on Kind {
  Color get fg => const {
        Kind.presente: Color(0xFF166534),
        Kind.falta: Color(0xFFB42318),
        Kind.atraso: Color(0xFF92400E),
        Kind.licencia: Color(0xFF075985),
        Kind.tarea: Color(0xFF5B21B6),
        Kind.correccion: Color(0xFF334155),
      }[this]!;
  Color get soft => const {
        Kind.presente: Color(0xFFDCFCE7),
        Kind.falta: Color(0xFFFDECEA),
        Kind.atraso: Color(0xFFFEF3C7),
        Kind.licencia: Color(0xFFE0F2FE),
        Kind.tarea: Color(0xFFEDE9FE),
        Kind.correccion: Color(0xFFE2E8F0),
      }[this]!;
  IconData get icon => const {
        Kind.presente: Icons.check_rounded,
        Kind.falta: Icons.cancel_outlined,
        Kind.atraso: Icons.schedule_rounded,
        Kind.licencia: Icons.shield_outlined,
        Kind.tarea: Icons.edit_outlined,
        Kind.correccion: Icons.undo_rounded,
      }[this]!;
  String get label => const {
        Kind.presente: 'Presente',
        Kind.falta: 'Falta',
        Kind.atraso: 'Atraso',
        Kind.licencia: 'Licencia',
        Kind.tarea: 'Tarea no hecha',
        Kind.correccion: 'Corrección',
      }[this]!;
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.primary, primary: C.primary, surface: C.surface),
    scaffoldBackgroundColor: C.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(bodyColor: C.ink, displayColor: C.ink),
    splashFactory: InkRipple.splashFactory,
  );
}
