import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'acceso.dart';

class PadreShell extends StatefulWidget {
  const PadreShell({super.key});
  @override
  State<PadreShell> createState() => _PadreShellState();
}

class _PadreShellState extends State<PadreShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      PadreInicio(onAvisos: () => setState(() => tab = 1)),
      const PadreAvisos(),
      const PadreComunicados(),
      const PadreEntrevistas(),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: FloatingNav(
        index: tab,
        onTap: (i) => setState(() => tab = i),
        items: const [
          NavItem('Inicio', Icons.home_outlined),
          NavItem('Avisos', Icons.notifications_none, badge: 2),
          NavItem('Comunicados', Icons.mail_outline, badge: 1),
          NavItem('Entrevistas', Icons.calendar_today_outlined),
        ],
      ),
    );
  }
}

class PadreInicio extends StatefulWidget {
  final VoidCallback onAvisos;
  const PadreInicio({super.key, required this.onAvisos});
  @override
  State<PadreInicio> createState() => _PadreInicioState();
}

class _PadreInicioState extends State<PadreInicio> {
  int hijo = 1;
  static const hijos = [
    ('SG', 'Sofía', '5.º Primaria A', Color(0xFFFCE7F3), Color(0xFF9D174D)),
    ('DG', 'Diego', '1.º Secundaria A', Color(0xFFDBEAFE), Color(0xFF1E40AF)),
  ];
  static const clases = [
    ('08:00', 'Lenguaje', Kind.presente),
    ('08:45', 'Ciencias', Kind.presente),
    ('09:45', 'Matemática', Kind.falta),
    ('10:30', 'Matemática', Kind.falta),
  ];

  @override
  Widget build(BuildContext context) {
    final h = hijos[hijo];
    return ListView(padding: EdgeInsets.zero, children: [
      HomeHeader(
        child: Row(children: [
          Image.asset('assets/escudo.png', height: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('U. E. P. Boliviano Holandes', style: ts(12, c: C.onPrimaryMuted)),
              Text('Hola, Roberto', style: ts(24, w: FontWeight.w700, c: Colors.white)),
            ]),
          ),
          RoundIconButton(Icons.person_outline, 'Mi perfil', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PadrePerfil()))),
          const SizedBox(width: 8),
          RoundIconButton(Icons.notifications_none, 'Avisos, 3 nuevos', widget.onAvisos, badge: 3),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            for (var i = 0; i < hijos.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => hijo = i),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                    decoration: BoxDecoration(
                      color: i == hijo ? C.primarySoft : Colors.white,
                      borderRadius: BorderRadius.circular(rCard),
                      border: Border.all(color: i == hijo ? C.primary : C.lineStrong, width: i == hijo ? 2 : 1.5),
                    ),
                    child: Row(children: [
                      CircleAvatar(radius: 18, backgroundColor: hijos[i].$4, child: Text(hijos[i].$1, style: ts(13, w: FontWeight.w700, c: hijos[i].$5))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(hijos[i].$2, style: ts(15, w: FontWeight.w700)),
                          Text(hijos[i].$3, style: ts(12, c: C.muted), overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ]),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Hoy en clases', style: ts(17, w: FontWeight.w700)),
                Text('vie 11 dic', style: ts(13, c: C.muted)),
              ]),
              for (var i = 0; i < clases.length; i++)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(border: i < clases.length - 1 ? const Border(bottom: BorderSide(color: C.line)) : null),
                  child: Row(children: [
                    SizedBox(width: 56, child: Text(clases[i].$1, style: ts(13, w: FontWeight.w600, c: C.muted))),
                    Expanded(child: Text(clases[i].$2, style: ts(15, w: FontWeight.w600))),
                    Tag(clases[i].$3),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.only(left: 2, bottom: 8), child: Text('Este mes · ${h.$2}', style: ts(15, w: FontWeight.w700))),
          Row(children: [
            _Tile(3, 'Faltas', Kind.falta),
            const SizedBox(width: 10),
            _Tile(1, 'Atraso', Kind.atraso),
            const SizedBox(width: 10),
            _Tile(2, 'Tareas no hechas', Kind.tarea),
          ]),
          const SizedBox(height: 12),
          // El enlace lo configura el colegio: en la app real se lee del servidor.
          InkWell(
            borderRadius: BorderRadius.circular(rCard),
            onTap: () => toast(context, 'Abre la página configurada por el colegio'),
            child: AppCard(
              child: Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.open_in_new, color: C.primary, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Plataforma de calificaciones', style: ts(15, w: FontWeight.w700)),
                    Text('Enlace del colegio', style: ts(13, c: C.muted)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: C.muted),
              ]),
            ),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    ]);
  }
}

class _Tile extends StatelessWidget {
  final int n;
  final String label;
  final Kind kind;
  const _Tile(this.n, this.label, this.kind);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: BoxDecoration(color: kind.soft, borderRadius: BorderRadius.circular(rCard)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n', style: ts(28, w: FontWeight.w700, c: kind.fg, h: 1)),
            const SizedBox(height: 6),
            Text(label, style: ts(13, w: FontWeight.w600, c: kind.fg)),
          ]),
        ),
      );
}

// ---------------- Avisos ----------------
class _Aviso {
  final Kind kind;
  final String titulo, texto, hora, hijo;
  final bool nuevo, grupoHoy;
  final String? chip;
  const _Aviso(this.kind, this.titulo, this.texto, this.hora, this.hijo, {this.nuevo = false, this.grupoHoy = false, this.chip});
}

const _avisos = [
  _Aviso(Kind.falta, 'Resumen del día de Diego', '2 incidencias hoy: faltas en Matemática (09:45 y 10:30).', '10:36', 'Diego', nuevo: true, grupoHoy: true, chip: '2 faltas'),
  _Aviso(Kind.correccion, 'Corrección: Sofía', 'La falta del mar 8 dic en Matemática fue corregida a presente.', '08:12', 'Sofía', nuevo: true, grupoHoy: true),
  _Aviso(Kind.tarea, 'Tarea no hecha: Diego', 'Física · Informe de laboratorio no entregado.', '17:40', 'Diego'),
  _Aviso(Kind.atraso, 'Atraso de Sofía', 'Llegó tarde a Inglés (clase de las 08:00).', '08:14', 'Sofía'),
];

class PadreAvisos extends StatefulWidget {
  const PadreAvisos({super.key});
  @override
  State<PadreAvisos> createState() => _PadreAvisosState();
}

class _PadreAvisosState extends State<PadreAvisos> {
  String filtro = 'Todos';
  @override
  Widget build(BuildContext context) {
    final lista = _avisos.where((a) => filtro == 'Todos' || a.hijo == filtro).toList();
    Widget card(_Aviso a) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(rCard),
            onTap: a.chip != null ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AvisoDetalle())) : null,
            child: AppCard(
              border: a.nuevo ? const Color(0xFFBFCDEC) : null,
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                KindDot(a.kind),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(a.titulo, style: ts(15, w: FontWeight.w700))),
                      Text(a.hora, style: ts(12, c: C.muted)),
                    ]),
                    const SizedBox(height: 2),
                    Text(a.texto, style: ts(13.5, c: const Color(0xFF3D4258), h: 1.4)),
                    const SizedBox(height: 8),
                    Row(children: [
                      Tag(a.kind, text: a.chip),
                      if (a.nuevo) ...[const SizedBox(width: 8), Text('● Nuevo', style: ts(12, w: FontWeight.w700, c: C.primary))],
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        );
    return ListView(padding: EdgeInsets.zero, children: [
      const ScreenTitle('Avisos', subtitle: 'Lo más reciente primero'),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            for (final f in const ['Todos', 'Sofía', 'Diego']) ...[AppChip(f, filtro == f, () => setState(() => filtro = f)), const SizedBox(width: 8)],
          ]),
          const SizedBox(height: 10),
          const SectionLabel('HOY'),
          const SizedBox(height: 8),
          ...lista.where((a) => a.grupoHoy).map(card),
          const SectionLabel('AYER'),
          const SizedBox(height: 8),
          ...lista.where((a) => !a.grupoHoy).map(card),
        ]),
      ),
    ]);
  }
}

class AvisoDetalle extends StatelessWidget {
  const AvisoDetalle({super.key});
  @override
  Widget build(BuildContext context) {
    Widget inc(String bloque, String reg) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const KindDot(Kind.falta),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Falta · Matemática', style: ts(16, w: FontWeight.w700)),
                  Text('Bloque $bloque', style: ts(13, c: C.muted)),
                ]),
              ]),
              const Divider(height: 24, color: C.line),
              Text.rich(TextSpan(style: ts(13, c: const Color(0xFF3D4258)), children: [
                const TextSpan(text: 'Registrada por '),
                TextSpan(text: 'Carla Mendoza', style: ts(13, w: FontWeight.w700)),
                TextSpan(text: ' a las $reg'),
              ])),
            ]),
          ),
        );
    return SubScreen(
      title: 'Resumen del día',
      bottom: PrimaryButton('Ver todos los avisos', onPressed: () => Navigator.of(context).pop()),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          const CircleAvatar(radius: 24, backgroundColor: Color(0xFFDBEAFE), child: Text('DG', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E40AF)))),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Diego Gutiérrez', style: ts(20, w: FontWeight.w700)),
            Text('viernes 11 de diciembre · 2 incidencias', style: ts(13, c: C.muted)),
          ]),
        ]),
        const SizedBox(height: 14),
        inc('09:45 – 10:30', '09:52'),
        inc('10:30 – 11:15', '10:36'),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cómo te avisamos', style: ts(14, w: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final t in const ['Notificación en tu celular · 10:36', 'Correo enviado · 10:36'])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [const Icon(Icons.check_rounded, size: 18, color: Color(0xFF166534)), const SizedBox(width: 10), Text(t, style: ts(14, c: const Color(0xFF166534)))]),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        Text('Ambas faltas quedan en el kardex de Diego con fecha, materia y quién las registró. Si el profesor se equivoca, recibirás un aviso de corrección.', style: ts(13, c: C.muted, h: 1.5)),
      ]),
    );
  }
}

// ---------------- Comunicados ----------------
class PadreComunicados extends StatefulWidget {
  const PadreComunicados({super.key});
  @override
  State<PadreComunicados> createState() => _PadreComunicadosState();
}

class _PadreComunicadosState extends State<PadreComunicados> {
  bool leido = false;
  bool soloPendientes = true;

  Widget _pill(String t, {bool dir = true}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: dir ? C.primarySoft : Kind.correccion.soft, borderRadius: BorderRadius.circular(99)),
        child: Text(t, style: ts(12, w: FontWeight.w700, c: dir ? C.primary : Kind.correccion.fg)),
      );

  Widget _leido(String titulo, String quien, String cuando, String fecha, {bool dir = true}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_pill(quien, dir: dir), Text(cuando, style: ts(12, c: C.muted))]),
            const SizedBox(height: 8),
            Text(titulo, style: ts(16, w: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(children: [const Icon(Icons.check_rounded, size: 16, color: Color(0xFF166534)), const SizedBox(width: 6), Text(fecha, style: ts(13, w: FontWeight.w600, c: const Color(0xFF166534)))]),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(padding: EdgeInsets.zero, children: [
      const ScreenTitle('Comunicados', subtitle: 'Del colegio y de los profesores'),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            AppChip('Todos', !soloPendientes, () => setState(() => soloPendientes = false)),
            const SizedBox(width: 8),
            AppChip('Sin confirmar · ${leido ? 0 : 1}', soloPendientes, () => setState(() => soloPendientes = true)),
          ]),
          const SizedBox(height: 12),
          if (!(leido && soloPendientes))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                border: leido ? null : const Color(0xFFBFCDEC),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_pill('Dirección · 1.º Secundaria'), Text('hoy · 09:10', style: ts(12, c: C.muted))]),
                  const SizedBox(height: 10),
                  Text('Feria de ciencias 2026', style: ts(18, w: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('El miércoles 16 de diciembre se realizará la feria de ciencias en el patio principal. Los estudiantes deben llegar a las 08:00 con uniforme de gala y su proyecto armado.',
                      style: ts(14, c: const Color(0xFF3D4258), h: 1.5)),
                  const SizedBox(height: 10),
                  Row(children: [
                    const CircleAvatar(radius: 12, backgroundColor: Color(0xFFDBEAFE), child: Text('DG', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF1E40AF)))),
                    const SizedBox(width: 8),
                    Text('Para Diego', style: ts(13, c: C.muted)),
                  ]),
                  const SizedBox(height: 14),
                  if (leido)
                    Row(children: [const Icon(Icons.check_rounded, size: 16, color: Color(0xFF166534)), const SizedBox(width: 6), Text('Leído hoy', style: ts(13, w: FontWeight.w600, c: const Color(0xFF166534)))])
                  else
                    PrimaryButton('Confirmar que lo leí', icon: Icons.check_rounded, onPressed: () => setState(() => leido = true)),
                ]),
              ),
            ),
          if (!soloPendientes) ...[
            _leido('Materiales para el examen final', 'Carla Mendoza · Matemática', 'ayer', 'Leído el 10 dic a las 18:20', dir: false),
            _leido('Horario de la última semana de clases', 'Dirección · Todo el colegio', '7 dic', 'Leído el 7 dic a las 20:05'),
          ],
        ]),
      ),
    ]);
  }
}

// ---------------- Entrevistas ----------------
class PadreEntrevistas extends StatefulWidget {
  const PadreEntrevistas({super.key});
  @override
  State<PadreEntrevistas> createState() => _PadreEntrevistasState();
}

class _PadreEntrevistasState extends State<PadreEntrevistas> {
  String? estado; // confirmada | otra fecha
  @override
  Widget build(BuildContext context) {
    return ListView(padding: EdgeInsets.zero, children: [
      const ScreenTitle('Entrevistas', subtitle: 'Con los profesores de tus hijos'),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionLabel('POR RESPONDER'),
          const SizedBox(height: 8),
          AppCard(
            border: const Color(0xFFBFCDEC),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 22, backgroundColor: Kind.correccion.soft, child: Text('CM', style: ts(14, w: FontWeight.w700, c: Kind.correccion.fg))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Carla Mendoza', style: ts(16, w: FontWeight.w700)),
                    Text('Matemática · sobre Diego', style: ts(13, c: C.muted)),
                  ]),
                ),
                Tag(estado == 'confirmada' ? Kind.presente : Kind.atraso, text: switch (estado) { 'confirmada' => 'Confirmada', 'otra' => 'Otra fecha pedida', _ => 'Pendiente' }),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  width: 76,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    Text('MAR', style: ts(12, w: FontWeight.w700, c: C.primaryInk)),
                    Text('15', style: ts(30, w: FontWeight.w700, c: C.primaryInk, h: 1.05)),
                    Text('DIC', style: ts(12, w: FontWeight.w700, c: C.primaryInk)),
                  ]),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [const Icon(Icons.schedule, size: 18, color: C.muted), const SizedBox(width: 8), Text('15:00', style: ts(14, w: FontWeight.w700))]),
                  const SizedBox(height: 6),
                  Row(children: [const Icon(Icons.place_outlined, size: 18, color: C.muted), const SizedBox(width: 8), Text('Sala de profesores', style: ts(14))]),
                ]),
              ]),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(12)),
                child: Text('Seguimiento de la asistencia de Diego en Matemática.', style: ts(13.5, c: const Color(0xFF3D4258), h: 1.45)),
              ),
              if (estado == null) ...[
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: PrimaryButton('Confirmar', onPressed: () => setState(() => estado = 'confirmada'))),
                  const SizedBox(width: 10),
                  Expanded(child: PrimaryButton('Otra fecha', outlined: true, onPressed: () => setState(() => estado = 'otra'))),
                ]),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          const SectionLabel('PRÓXIMAS'),
          const SizedBox(height: 8),
          AppCard(
            child: Row(children: [
              CircleAvatar(radius: 22, backgroundColor: Kind.correccion.soft, child: Text('JV', style: ts(14, w: FontWeight.w700, c: Kind.correccion.fg))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Jorge Vargas', style: ts(15, w: FontWeight.w700)),
                  Text('Física · sobre Sofía', style: ts(13, c: C.muted)),
                  Text('jue 17 dic · 16:30', style: ts(13, w: FontWeight.w600)),
                ]),
              ),
              const Tag(Kind.presente, text: 'Confirmada'),
            ]),
          ),
          const SizedBox(height: 12),
          const SectionLabel('ANTERIORES'),
          const SizedBox(height: 8),
          AppCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Carla Mendoza · sobre Sofía', style: ts(15, w: FontWeight.w700)),
                  Text('mié 18 nov · 15:30', style: ts(13, c: C.muted)),
                ]),
              ),
              const Tag(Kind.correccion, text: 'Realizada'),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class PadrePerfil extends StatelessWidget {
  const PadrePerfil({super.key});
  @override
  Widget build(BuildContext context) => PerfilScreen(
        iniciales: 'RG',
        nombre: 'Roberto Gutiérrez',
        rol: 'Padre de familia',
        bloques: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mis hijos', style: ts(14, w: FontWeight.w700)),
              const SizedBox(height: 8),
              const PerfilFila(Icons.school_outlined, 'Sofía Gutiérrez', sub: '5.º Primaria A'),
              const PerfilFila(Icons.school_outlined, 'Diego Gutiérrez', sub: '1.º Secundaria A'),
            ]),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              const PerfilFila(Icons.mail_outline, 'Correo', sub: 'roberto.gutierrez@correo.test'),
              const PerfilFila(Icons.phone_android, 'Celular', sub: '70000001'),
              PerfilFila(Icons.notifications_none, 'Notificaciones', sub: 'Activadas en este celular', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificacionesScreen()))),
              PerfilFila(Icons.lock_outline, 'Cambiar contraseña', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CambiarClaveScreen()))),
            ]),
          ),
        ],
      );
}
