import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'acceso.dart';
import 'profesor.dart';

class RegenteShell extends StatefulWidget {
  const RegenteShell({super.key});
  @override
  State<RegenteShell> createState() => _RegenteShellState();
}

class _RegenteShellState extends State<RegenteShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: tab, children: const [RegenteListas(), RegenteLicencia()]),
        bottomNavigationBar: FloatingNav(
          index: tab,
          onTap: (i) => setState(() => tab = i),
          items: const [NavItem('Listas', Icons.checklist_rounded), NavItem('Licencias', Icons.shield_outlined)],
        ),
      );
}

class RegenteListas extends StatelessWidget {
  const RegenteListas({super.key});

  Widget _stat(int n, String l, Kind k) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: k.soft, borderRadius: BorderRadius.circular(rCard)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n', style: ts(28, w: FontWeight.w700, c: k.fg, h: 1)),
            const SizedBox(height: 6),
            Text(l, style: ts(13, w: FontWeight.w600, c: k.fg)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
        HomeHeader(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Regente', style: ts(12, w: FontWeight.w700, c: C.onPrimaryMuted)),
                Text('Listas de hoy', style: ts(24, w: FontWeight.w700, c: Colors.white)),
                Text('viernes 11 de diciembre · 10:30', style: ts(13, c: C.onPrimaryMuted)),
              ]),
            ),
            RoundIconButton(
              Icons.person_outline,
              'Mi perfil',
              () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PerfilScreen(iniciales: 'RE', nombre: 'Regencia', rol: 'Regente', bloques: [
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(children: [
                      const PerfilFila(Icons.mail_outline, 'Correo', sub: 'regencia@colegio.test'),
                      PerfilFila(Icons.lock_outline, 'Cambiar contraseña', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CambiarClaveScreen()))),
                    ]),
                  ),
                ]),
              )),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [_stat(8, 'Listas tomadas', Kind.presente), const SizedBox(width: 10), _stat(2, 'Pendientes', Kind.atraso)]),
            const SizedBox(height: 12),
            const SectionLabel('PENDIENTES'),
            const SizedBox(height: 8),
            ClaseTile('10:30', '1.º Secundaria A', 'Matemática · Carla Mendoza', Estado.pendiente, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ListaScreen()))),
            const ClaseTile('10:30', '5.º Primaria A', 'Física · Jorge Vargas', Estado.pendiente),
            const SectionLabel('TOMADAS'),
            const SizedBox(height: 8),
            const ClaseTile('09:45', '1.º Secundaria A', 'Matemática · 1 falta', Estado.tomada),
            const ClaseTile('09:45', '1.º Secundaria B', 'Inglés · sin incidencias', Estado.tomada),
          ]),
        ),
      ]);
}

class RegenteLicencia extends StatefulWidget {
  const RegenteLicencia({super.key});
  @override
  State<RegenteLicencia> createState() => _RegenteLicenciaState();
}

class _RegenteLicenciaState extends State<RegenteLicencia> {
  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
        const ScreenTitle('Nueva licencia', subtitle: 'Justifica una ausencia', overline: 'Regente'),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppField('Alumno', Icons.school_outlined, controller: TextEditingController(text: 'Renata Paz · 1.º Secundaria A')),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: AppField('Desde', Icons.calendar_today_outlined, controller: TextEditingController(text: '11/12/2026'))),
                  const SizedBox(width: 10),
                  Expanded(child: AppField('Hasta', Icons.calendar_today_outlined, controller: TextEditingController(text: '14/12/2026'))),
                ]),
                const SizedBox(height: 12),
                AppField('Motivo', Icons.edit_outlined, controller: TextEditingController(text: 'Cita médica')),
                const SizedBox(height: 10),
                Text('Durante esas fechas el alumno aparece marcado con licencia al pasar lista.', style: ts(13, c: C.muted, h: 1.45)),
                const SizedBox(height: 14),
                PrimaryButton('Registrar licencia', onPressed: () => toast(context, 'Licencia registrada.')),
              ]),
            ),
            const SizedBox(height: 12),
            const SectionLabel('VIGENTES'),
            const SizedBox(height: 8),
            AppCard(
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Mateo Flores', style: ts(15, w: FontWeight.w700)),
                    Text('10 – 11 dic · Viaje familiar', style: ts(13, c: C.muted)),
                  ]),
                ),
                const Tag(Kind.licencia),
              ]),
            ),
          ]),
        ),
      ]);
}
