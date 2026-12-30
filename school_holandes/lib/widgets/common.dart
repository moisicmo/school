import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

TextStyle ts(double size, {FontWeight w = FontWeight.w400, Color? c, double? h}) =>
    GoogleFonts.poppins(fontSize: size, fontWeight: w, color: c ?? C.ink, height: h);

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? border;
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.border});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(rCard),
          border: Border.all(color: border ?? C.line),
          boxShadow: const [BoxShadow(color: Color(0x120F2350), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: child,
      );
}

class Tag extends StatelessWidget {
  final Kind kind;
  final String? text;
  const Tag(this.kind, {super.key, this.text});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(7, 3, 10, 3),
        decoration: BoxDecoration(color: kind.soft, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(kind.icon, size: 13, color: kind.fg),
          const SizedBox(width: 4),
          Text(text ?? kind.label, style: ts(12, w: FontWeight.w600, c: kind.fg)),
        ]),
      );
}

class KindDot extends StatelessWidget {
  final Kind kind;
  final double size;
  const KindDot(this.kind, {super.key, this.size = 40});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: kind.soft, shape: BoxShape.circle),
        child: Icon(kind.icon, size: size * .5, color: kind.fg),
      );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final Color? color;
  const PrimaryButton(this.label, {super.key, this.onPressed, this.outlined = false, this.icon, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? C.primary;
    final child = Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[Icon(icon, size: 20, color: outlined ? c : Colors.white), const SizedBox(width: 8)],
      Flexible(child: Text(label, style: ts(16, w: FontWeight.w700, c: outlined ? c : Colors.white), overflow: TextOverflow.ellipsis)),
    ]);
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(side: BorderSide(color: c, width: 1.5), shape: const StadiumBorder()),
              child: child)
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(backgroundColor: c, shape: const StadiumBorder()),
              child: child),
    );
  }
}

class AppField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscure;
  final String? hint;
  final TextInputType? keyboard;
  const AppField(this.label, this.icon, {super.key, this.controller, this.obscure = false, this.hint, this.keyboard});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: ts(13, w: FontWeight.w600)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboard,
          style: ts(15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: ts(15, c: C.muted),
            prefixIcon: Icon(icon, size: 20, color: C.muted),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFC9CCDD), width: 1.5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.primary, width: 2)),
          ),
        ),
      ]);
}

/// Cabecera azul con filo rojo del escudo.
class HomeHeader extends StatelessWidget {
  final Widget child;
  const HomeHeader({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    const r = BorderRadius.vertical(bottom: Radius.circular(32));
    return Container(
      decoration: const BoxDecoration(color: C.escudo, borderRadius: r),
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        decoration: const BoxDecoration(color: C.primary, borderRadius: r),
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 22),
        child: child,
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badge;
  const RoundIconButton(this.icon, this.tooltip, this.onTap, {super.key, this.badge = 0});
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(width: 44, height: 44, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, size: 22, color: C.ink)),
            if (badge > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(color: C.badge, borderRadius: BorderRadius.circular(9)),
                  alignment: Alignment.center,
                  child: Text('$badge', style: ts(11, w: FontWeight.w700, c: Colors.white)),
                ),
              ),
          ]),
        ),
      );
}

class ScreenTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? overline;
  const ScreenTitle(this.title, {super.key, this.subtitle, this.overline});
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 18, 20, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (overline != null) Text(overline!, style: ts(12, w: FontWeight.w700, c: C.primary)),
          Text(title, style: ts(24, w: FontWeight.w700)),
          if (subtitle != null) Text(subtitle!, style: ts(14, c: C.muted)),
        ]),
      );
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 0), child: Text(text, style: ts(12, w: FontWeight.w700, c: C.muted)));
}

class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const AppChip(this.label, this.selected, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? C.primary : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? C.primary : C.lineStrong),
          ),
          child: Text(label, style: ts(14, w: FontWeight.w600, c: selected ? Colors.white : C.ink)),
        ),
      );
}

class NavItem {
  final String label;
  final IconData icon;
  final int badge;
  const NavItem(this.label, this.icon, {this.badge = 0});
}

class FloatingNav extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;
  const FloatingNav({super.key, required this.items, required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Container(
          height: 70,
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [BoxShadow(color: Color(0x290F2350), blurRadius: 26, offset: Offset(0, 8))],
          ),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: () => onTap(i),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Stack(clipBehavior: Clip.none, children: [
                      Container(
                        width: 62,
                        height: 32,
                        decoration: BoxDecoration(color: i == index ? C.primarySoft : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                        child: Icon(items[i].icon, size: 22, color: i == index ? C.primary : C.muted),
                      ),
                      if (items[i].badge > 0 && i != index)
                        Positioned(
                          right: 8,
                          top: -2,
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(color: C.badge, borderRadius: BorderRadius.circular(8)),
                            alignment: Alignment.center,
                            child: Text('${items[i].badge}', style: ts(11, w: FontWeight.w700, c: Colors.white)),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 2),
                    Text(items[i].label, style: ts(11, w: i == index ? FontWeight.w700 : FontWeight.w500, c: i == index ? C.primary : C.muted)),
                  ]),
                ),
              ),
          ]),
        ),
      );
}

/// Pantalla secundaria con flecha para volver.
class SubScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget? bottom;
  const SubScreen({super.key, required this.title, required this.body, this.bottom});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: C.bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 0,
          title: Text(title, style: ts(17, w: FontWeight.w700)),
        ),
        body: SafeArea(top: false, child: body),
        bottomNavigationBar: bottom == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), child: bottom)),
      );
}

void toast(BuildContext c, String msg) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(msg, style: ts(14, c: Colors.white)), behavior: SnackBarBehavior.floating));
