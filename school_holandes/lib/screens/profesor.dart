import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'acceso.dart';

const _alumnos = ['Diego Gutiérrez', 'Isabella Condori', 'Joaquín Ríos', 'Lucía López', 'Renata Paz'];

class ProfesorShell extends StatefulWidget {
  const ProfesorShell({super.key});
  @override
  State<ProfesorShell> createState() => _ProfesorShellState();
}

class _ProfesorShellState extends State<ProfesorShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: tab, children: const [ProfesorClases(), ProfesorTareas()]),
        bottomNavigationBar: FloatingNav(
          index: tab,
          onTap: (i) => setState(() => tab = i),
          items: const [NavItem('Clases', Icons.checklist_rounded), NavItem('Tareas', Icons.edit_outlined)],
        ),
      );
}

enum Estado { tomada, pendiente, luego }

class ClaseTile extends StatelessWidget {
  final String hora, titulo, sub;
  final Estado estado;
  final VoidCallback? onTap;
  const ClaseTile(this.hora, this.titulo, this.sub, this.estado, {super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    final tag = switch (estado) {
      Estado.tomada => const Tag(Kind.presente, text: 'Tomada'),
      Estado.pendiente => const Tag(Kind.atraso, text: 'Pendiente'),
      Estado.luego => const Tag(Kind.correccion, text: 'Más tarde'),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(rCard),
        onTap: onTap,
        child: AppCard(
          border: onTap != null ? const Color(0xFFBFCDEC) : null,
          child: Row(children: [
            SizedBox(width: 54, child: Text(hora, style: ts(15, w: FontWeight.w700))),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: ts(15, w: FontWeight.w700)),
                Text(sub, style: ts(13, c: C.muted)),
              ]),
            ),
            tag,
            if (onTap != null) const Icon(Icons.chevron_right, color: C.muted),
          ]),
        ),
      ),
    );
  }
}

class ProfesorClases extends StatelessWidget {
  const ProfesorClases({super.key});
  void _push(BuildContext c, Widget w) => Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));
  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
        HomeHeader(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Carla Mendoza · Profesora', style: ts(12, w: FontWeight.w700, c: C.onPrimaryMuted)),
                Text('Mis clases de hoy', style: ts(24, w: FontWeight.w700, c: Colors.white)),
                Text('viernes 11 de diciembre', style: ts(13, c: C.onPrimaryMuted)),
              ]),
            ),
            RoundIconButton(Icons.person_outline, 'Mi perfil', () => _push(context, const ProfesorPerfil())),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const ClaseTile('08:00', 'Matemática', '1.º Secundaria B', Estado.tomada),
            ClaseTile('09:45', 'Matemática', '1.º Secundaria A', Estado.tomada, onTap: () => _push(context, const CorreccionScreen())),
            ClaseTile('10:30', 'Matemática', '1.º Secundaria A', Estado.pendiente, onTap: () => _push(context, const ListaScreen())),
            const ClaseTile('11:30', 'Matemática', '5.º Primaria A', Estado.luego),
            Padding(
              padding: const EdgeInsets.all(4),
              child: Text('Toca una clase pendiente para pasar lista, o una ya tomada para corregirla.', style: ts(13, c: C.muted, h: 1.5)),
            ),
          ]),
        ),
      ]);
}

// ---------------- Pasar lista ----------------
class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});
  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  static const opciones = [Kind.presente, Kind.falta, Kind.atraso, Kind.licencia];
  final marcas = <Kind>[Kind.falta, Kind.presente, Kind.atraso, Kind.presente, Kind.licencia];
  bool guardada = false;

  int get incidencias => marcas.where((m) => m == Kind.falta || m == Kind.atraso).length;

  @override
  Widget build(BuildContext context) {
    if (guardada) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 88, height: 88, decoration: BoxDecoration(color: Kind.presente.soft, shape: BoxShape.circle), child: Icon(Icons.check_rounded, size: 44, color: Kind.presente.fg)),
              const SizedBox(height: 16),
              Text('Lista guardada', style: ts(24, w: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(incidencias > 0 ? 'Incidencias registradas: $incidencias. Los padres reciben el aviso en su celular.' : 'Todos presentes. No se envían avisos.',
                  textAlign: TextAlign.center, style: ts(15, c: const Color(0xFF3D4258), h: 1.5)),
              const SizedBox(height: 24),
              PrimaryButton('Volver a mis clases', onPressed: () => Navigator.of(context).pop()),
            ]),
          ),
        ),
      );
    }
    return SubScreen(
      title: 'Matemática · 1.º Secundaria A',
      bottom: PrimaryButton('Guardar lista', onPressed: () => setState(() => guardada = true)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 12), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Padding(padding: const EdgeInsets.only(left: 4), child: Text('vie 11 dic · 10:30 – 11:15\nMarca solo faltas y atrasos', style: ts(12, c: C.muted, h: 1.5))),
          TextButton(
            onPressed: () => setState(() {
              for (var i = 0; i < marcas.length; i++) {
                if (marcas[i] != Kind.licencia) marcas[i] = Kind.presente;
              }
            }),
            child: Text('Todos presentes', style: ts(14, w: FontWeight.w700, c: C.primary)),
          ),
        ]),
        const SizedBox(height: 6),
        for (var i = 0; i < _alumnos.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_alumnos[i], style: ts(15, w: FontWeight.w700)),
                  if (i == 4) Text('Licencia vigente', style: ts(12, c: Kind.licencia.fg)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  for (final k in opciones) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => marcas[i] = k),
                        child: Container(
                          height: 44,
                          margin: EdgeInsets.only(right: k == opciones.last ? 0 : 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: marcas[i] == k ? k.soft : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: marcas[i] == k ? k.fg : C.lineStrong, width: 1.5),
                          ),
                          child: Text(k.label, style: ts(12, w: FontWeight.w700, c: marcas[i] == k ? k.fg : C.muted)),
                        ),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ),
      ]),
    );
  }
}

// ---------------- Corregir ----------------
class CorreccionScreen extends StatefulWidget {
  const CorreccionScreen({super.key});
  @override
  State<CorreccionScreen> createState() => _CorreccionScreenState();
}

class _CorreccionScreenState extends State<CorreccionScreen> {
  final marcas = <String, Kind>{'Diego Gutiérrez': Kind.falta, 'Isabella Condori': Kind.presente, 'Joaquín Ríos': Kind.presente, 'Lucía López': Kind.presente};

  void _corregir(String nombre) {
    Kind nueva = Kind.presente;
    final motivo = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFC9CCDD), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Text('Corregir marca', style: ts(20, w: FontWeight.w700)),
            Text('$nombre · ahora: ${marcas[nombre]!.label}', style: ts(14, c: C.muted)),
            const SizedBox(height: 14),
            Row(children: [
              for (final k in const [Kind.presente, Kind.atraso, Kind.licencia].where((k) => k != marcas[nombre])) ...[
                Expanded(
                  child: GestureDetector(
                    onTap: () => setM(() => nueva = k),
                    child: Container(
                      height: 48,
                      margin: const EdgeInsets.only(right: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: nueva == k ? k.soft : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: nueva == k ? k.fg : C.lineStrong, width: 1.5)),
                      child: Text(k.label, style: ts(14, w: FontWeight.w700, c: nueva == k ? k.fg : C.muted)),
                    ),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 14),
            AppField('Motivo (obligatorio)', Icons.edit_outlined, controller: motivo, hint: 'Ej.: estaba en clase, marqué mal'),
            const SizedBox(height: 8),
            Text('El registro original no se borra y los padres reciben un aviso de corrección.', style: ts(13, c: C.muted, h: 1.45)),
            const SizedBox(height: 14),
            PrimaryButton('Guardar corrección', onPressed: () {
              if (motivo.text.trim().isEmpty) {
                toast(ctx, 'Escribe el motivo de la corrección.');
                return;
              }
              setState(() => marcas[nombre] = nueva);
              Navigator.of(ctx).pop();
              toast(context, 'Corrección guardada. Se avisa a los padres.');
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SubScreen(
        title: 'Matemática · 1.º Secundaria A',
        body: ListView(padding: const EdgeInsets.all(16), children: [
          Padding(padding: const EdgeInsets.only(left: 4, bottom: 10), child: Text('Lista tomada a las 09:52 · toca un alumno para corregir', style: ts(13, c: C.muted))),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(children: [
              for (final e in marcas.entries)
                InkWell(
                  onTap: () => _corregir(e.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(e.key, style: ts(15, w: FontWeight.w600)),
                      Tag(e.value),
                    ]),
                  ),
                ),
            ]),
          ),
        ]),
      );
}

// ---------------- Tareas no hechas ----------------
class ProfesorTareas extends StatefulWidget {
  const ProfesorTareas({super.key});
  @override
  State<ProfesorTareas> createState() => _ProfesorTareasState();
}

class _ProfesorTareasState extends State<ProfesorTareas> {
  final sel = <bool>[true, false, true, false, false];
  bool registrado = false;
  @override
  Widget build(BuildContext context) {
    final n = sel.where((s) => s).length;
    return ListView(padding: EdgeInsets.zero, children: [
      const ScreenTitle('Tareas no hechas', subtitle: 'Matemática · 1.º Secundaria A', overline: 'Carla Mendoza · Profesora'),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppField('¿Qué tarea?', Icons.edit_outlined, controller: TextEditingController(text: 'Ejercicios de ecuaciones, pág. 84')),
          const SizedBox(height: 14),
          const SectionLabel('MARCA QUIÉNES NO LA HICIERON'),
          const SizedBox(height: 8),
          for (var i = 0; i < _alumnos.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() {
                  sel[i] = !sel[i];
                  registrado = false;
                }),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: sel[i] ? Kind.tarea.soft : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: sel[i] ? Kind.tarea.fg : C.lineStrong, width: 1.5),
                  ),
                  child: Row(children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: sel[i] ? Kind.tarea.fg : Colors.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: sel[i] ? Kind.tarea.fg : C.lineStrong, width: 2)),
                      child: sel[i] ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 12),
                    Text(_alumnos[i], style: ts(15, w: FontWeight.w600)),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton(registrado ? 'Registrado: padres avisados' : 'Registrar ($n) y avisar', onPressed: n == 0 ? null : () => setState(() => registrado = true)),
        ]),
      ),
    ]);
  }
}

class ProfesorPerfil extends StatelessWidget {
  const ProfesorPerfil({super.key});
  @override
  Widget build(BuildContext context) => PerfilScreen(
        iniciales: 'CM',
        nombre: 'Carla Mendoza',
        rol: 'Profesora',
        bloques: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mis materias', style: ts(14, w: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('Matemática', style: ts(14)),
              Text('1.º Secundaria A y B · 5.º Primaria A', style: ts(12, c: C.muted)),
            ]),
          ),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              const PerfilFila(Icons.mail_outline, 'Correo', sub: 'carla.mendoza@colegio.test'),
              PerfilFila(Icons.lock_outline, 'Cambiar contraseña', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CambiarClaveScreen()))),
            ]),
          ),
        ],
      );
}
