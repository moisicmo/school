import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'padre.dart';
import 'profesor.dart';
import 'regente.dart';

const kColegio = 'Unidad Educativa Privada Boliviano Holandes';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final user = TextEditingController(text: 'rgutierrez');
  final pass = TextEditingController(text: '1234');

  void _ingresar() {
    final u = user.text.trim().toLowerCase();
    final Widget? destino = switch (u) {
      'rgutierrez' => const PadreShell(),
      'cmendoza' => const ProfesorShell(),
      'regente' => const RegenteShell(),
      _ => null,
    };
    if (destino == null) {
      toast(context, 'No se pudo iniciar sesión. Revisa tus datos e intenta de nuevo.');
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => destino));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(color: C.escudo),
            padding: const EdgeInsets.only(bottom: 4),
            child: Container(
              width: double.infinity,
              color: C.primary,
              padding: EdgeInsets.fromLTRB(28, MediaQuery.of(context).padding.top + 28, 28, 56),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Image.asset('assets/escudo.png', height: 112),
                const SizedBox(height: 14),
                Text('Agenda escolar', style: ts(28, w: FontWeight.w700, c: Colors.white)),
                const SizedBox(height: 4),
                Text(kColegio, style: ts(15, c: C.onPrimaryMuted)),
              ]),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Iniciar sesiónsdsad', style: ts(22, w: FontWeight.w700)),
                Text('Ingresa con tu usuario o tu correo.', style: ts(14, c: C.muted)),
                const SizedBox(height: 16),
                AppField('Usuario o correo', Icons.person_outline, controller: user),
                const SizedBox(height: 16),
                AppField('Contraseña', Icons.lock_outline, controller: pass, obscure: true),
                const SizedBox(height: 20),
                PrimaryButton('Ingresar', onPressed: _ingresar),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecuperarScreen())),
                    child: Text('¿Olvidaste tu contraseña?', style: ts(14, w: FontWeight.w600, c: C.primary)),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ActivarScreen())),
                    child: Text('Activar mi cuenta', style: ts(14, w: FontWeight.w600, c: C.primary)),
                  ),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  for (final u in const ['rgutierrez', 'cmendoza', 'regente'])
                    ActionChip(label: Text(u, style: ts(12)), onPressed: () => setState(() => user.text = u)),
                ]),
                Text('Cuentas de demostración · contraseña 1234', style: ts(11, c: C.muted)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Icon(Icons.notifications_none, color: C.primaryInk),
                    const SizedBox(width: 12),
                    Expanded(child: Text('Los avisos de faltas, atrasos y tareas llegan a este celular en el momento.', style: ts(13, c: C.primaryInk, h: 1.4))),
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  const _BadgeIcon(this.icon);
  @override
  Widget build(BuildContext context) => Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(24)),
        child: Icon(icon, size: 34, color: C.primary),
      );
}

class _Reglas extends StatelessWidget {
  const _Reglas();
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final t in const ['Mínimo 6 caracteres', 'Al menos un número'])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const Icon(Icons.check_rounded, size: 16, color: Color(0xFF166534)),
              const SizedBox(width: 8),
              Text(t, style: ts(13, c: const Color(0xFF166534))),
            ]),
          ),
      ]);
}

class RecuperarScreen extends StatefulWidget {
  const RecuperarScreen({super.key});
  @override
  State<RecuperarScreen> createState() => _RecuperarScreenState();
}

class _RecuperarScreenState extends State<RecuperarScreen> {
  bool enviado = false;
  @override
  Widget build(BuildContext context) => SubScreen(
        title: 'Recuperar contraseña',
        bottom: PrimaryButton('Enviar enlace', onPressed: () => setState(() => enviado = true)),
        body: ListView(padding: const EdgeInsets.fromLTRB(24, 12, 24, 20), children: [
          const Align(alignment: Alignment.centerLeft, child: _BadgeIcon(Icons.mail_outline)),
          const SizedBox(height: 14),
          Text('¿Olvidaste tu contraseña?', style: ts(24, w: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Escribe el correo de tu cuenta. Te enviaremos un enlace de un solo uso, válido por 30 minutos.', style: ts(14, c: C.muted, h: 1.45)),
          const SizedBox(height: 14),
          AppField('Correo', Icons.mail_outline, controller: TextEditingController(text: 'roberto.gutierrez@correo.test'), keyboard: TextInputType.emailAddress),
          if (enviado) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Kind.presente.soft, borderRadius: BorderRadius.circular(16)),
              child: Text('Si el correo está registrado, recibirás un enlace para restablecer tu contraseña.', style: ts(13, c: Kind.presente.fg, h: 1.45)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NuevaClaveScreen())),
              child: Text('Abrir el enlace del correo (demo)', style: ts(14, w: FontWeight.w600, c: C.primary)),
            ),
          ],
        ]),
      );
}

class NuevaClaveScreen extends StatelessWidget {
  const NuevaClaveScreen({super.key});
  @override
  Widget build(BuildContext context) => SubScreen(
        title: 'Nueva contraseña',
        bottom: PrimaryButton('Guardar contraseña', onPressed: () {
          Navigator.of(context).popUntil((r) => r.isFirst);
          toast(context, 'Contraseña actualizada. Ya puedes iniciar sesión.');
        }),
        body: ListView(padding: const EdgeInsets.fromLTRB(24, 12, 24, 20), children: [
          const Align(alignment: Alignment.centerLeft, child: _BadgeIcon(Icons.lock_outline)),
          const SizedBox(height: 14),
          Text('Crea tu contraseña nueva', style: ts(24, w: FontWeight.w700)),
          Text('La anterior dejará de funcionar.', style: ts(14, c: C.muted)),
          const SizedBox(height: 14),
          const AppField('Nueva contraseña', Icons.lock_outline, obscure: true),
          const SizedBox(height: 14),
          const AppField('Repite la nueva contraseña', Icons.lock_outline, obscure: true),
          const SizedBox(height: 14),
          const _Reglas(),
        ]),
      );
}

class ActivarScreen extends StatelessWidget {
  const ActivarScreen({super.key});
  @override
  Widget build(BuildContext context) => SubScreen(
        title: 'Primer ingreso',
        bottom: PrimaryButton('Activar cuenta', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificacionesScreen()))),
        body: ListView(padding: const EdgeInsets.fromLTRB(24, 4, 24, 20), children: [
          Text('Activa tu cuenta', style: ts(24, w: FontWeight.w700)),
          Text('Hola, María. Confirma tus datos y crea tu propia contraseña.', style: ts(14, c: C.muted, h: 1.45)),
          const SizedBox(height: 14),
          AppField('Correo', Icons.mail_outline, controller: TextEditingController(text: 'maria.lopez@correo.test')),
          const SizedBox(height: 12),
          AppField('Celular', Icons.phone_android, controller: TextEditingController(text: '70000000'), keyboard: TextInputType.phone),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('HIJOS VINCULADOS POR EL COLEGIO', style: ts(11, w: FontWeight.w700, c: C.primaryInk)),
              const SizedBox(height: 4),
              Text('Lucía López · 1.º Secundaria A', style: ts(14, w: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 12),
          const AppField('Nueva contraseña', Icons.lock_outline, obscure: true, hint: 'Mínimo 6, con un número'),
          const SizedBox(height: 12),
          const AppField('Repite la contraseña', Icons.lock_outline, obscure: true),
        ]),
      );
}

class NotificacionesScreen extends StatelessWidget {
  const NotificacionesScreen({super.key});
  void _seguir(BuildContext c) => Navigator.of(c).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const PadreShell()), (r) => false);
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Image.asset('assets/escudo.png', height: 128),
                  const SizedBox(height: 16),
                  Text('Entérate al momento', style: ts(24, w: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Text('Activa las notificaciones para recibir en este celular las faltas, atrasos, tareas no hechas, comunicados y entrevistas de tus hijos.',
                      textAlign: TextAlign.center, style: ts(14, c: C.muted, h: 1.55)),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(children: [
                PrimaryButton('Permitir notificaciones', onPressed: () => _seguir(context)),
                TextButton(onPressed: () => _seguir(context), child: Text('Ahora no', style: ts(14, w: FontWeight.w600, c: C.muted))),
                Text('Sin permiso, los avisos llegan por correo y en la app.', style: ts(12, c: C.muted)),
              ]),
            ),
          ]),
        ),
      );
}

class CambiarClaveScreen extends StatelessWidget {
  const CambiarClaveScreen({super.key});
  @override
  Widget build(BuildContext context) => SubScreen(
        title: 'Cambiar contraseña',
        bottom: PrimaryButton('Cambiar contraseña', onPressed: () {
          Navigator.of(context).pop();
          toast(context, 'Contraseña cambiada.');
        }),
        body: ListView(padding: const EdgeInsets.fromLTRB(24, 12, 24, 20), children: const [
          AppField('Contraseña actual', Icons.lock_outline, obscure: true),
          SizedBox(height: 14),
          AppField('Nueva contraseña', Icons.lock_outline, obscure: true),
          SizedBox(height: 14),
          AppField('Repite la nueva contraseña', Icons.lock_outline, obscure: true),
          SizedBox(height: 14),
          _Reglas(),
        ]),
      );
}

/// Perfil genérico para padre, profesor y regente.
class PerfilScreen extends StatelessWidget {
  final String iniciales, nombre, rol;
  final List<Widget> bloques;
  const PerfilScreen({super.key, required this.iniciales, required this.nombre, required this.rol, required this.bloques});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: EdgeInsets.zero, children: [
          HomeHeader(
            child: Column(children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Row(children: [
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.arrow_back, color: Colors.white), tooltip: 'Volver'),
                  Text('Mi perfil', style: ts(17, w: FontWeight.w700, c: Colors.white)),
                ]),
              ),
              CircleAvatar(radius: 40, backgroundColor: Colors.white, child: Text(iniciales, style: ts(26, w: FontWeight.w700, c: C.primary))),
              const SizedBox(height: 8),
              Text(nombre, style: ts(20, w: FontWeight.w700, c: Colors.white)),
              Text(rol, style: ts(13, c: C.onPrimaryMuted)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              ...bloques.expand((b) => [b, const SizedBox(height: 12)]),
              PrimaryButton('Cerrar sesión',
                  outlined: true,
                  icon: Icons.logout,
                  color: C.escudo,
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false)),
            ]),
          ),
        ]),
      );
}

class PerfilFila extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String? sub;
  final VoidCallback? onTap;
  const PerfilFila(this.icon, this.titulo, {super.key, this.sub, this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: C.primarySoft, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: C.primary, size: 20)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: ts(14, w: FontWeight.w600)),
                if (sub != null) Text(sub!, style: ts(12, c: C.muted)),
              ]),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, color: C.muted),
          ]),
        ),
      );
}
