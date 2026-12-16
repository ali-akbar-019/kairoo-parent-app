import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ScreenFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final bool showBack;
  const ScreenFrame({super.key, required this.title, required this.child, this.subtitle, this.actions = const [], this.showBack = false});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      titleSpacing: showBack ? 0 : 22,
      toolbarHeight: subtitle == null ? 62 : 72,
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ]),
      actions: actions,
    ),
    body: child,
  );
}

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const PageBody({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 30)});
  @override
  Widget build(BuildContext context) => ListView(
    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: padding,
    children: children.map((w) => Padding(padding: const EdgeInsets.only(bottom: 15), child: w)).toList(),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  const SectionTitle(this.title, {super.key, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 3),
    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
      if (trailing != null) TextButton(onPressed: onTap, child: Text(trailing!)),
    ]),
  );
}

class Surface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  const Surface({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: KairooColors.line, width: 1),
      boxShadow: color == KairooColors.evergreen ? const [] : [BoxShadow(color: const Color(0xFF183B32).withOpacity(.035), blurRadius: 16, offset: const Offset(0, 5))],
    ),
    child: child,
  );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const PrimaryButton(this.label, {super.key, this.onPressed, this.icon});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 9)],
        Text(label),
      ]),
    ),
  );
}

class StatusDot extends StatelessWidget {
  final String label;
  final bool active;
  const StatusDot(this.label, {super.key, this.active = true});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 7, height: 7, decoration: BoxDecoration(color: active ? const Color(0xFF66C79C) : KairooColors.muted, shape: BoxShape.circle)),
    const SizedBox(width: 7),
    Text(label, style: TextStyle(fontSize: 11, color: active ? KairooColors.evergreen : KairooColors.muted, fontWeight: FontWeight.w600)),
  ]);
}

class SettingRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const SettingRow({super.key, required this.icon, required this.title, required this.subtitle, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(14), onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: KairooColors.evergreen, size: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: KairooColors.ink)),
          const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 11, height: 1.35, color: KairooColors.muted)),
        ])),
        const SizedBox(width: 8),
        trailing ?? const Icon(Icons.chevron_right, color: KairooColors.muted, size: 20),
      ])),
    ),
  );
}

void showDemoNotice(BuildContext context, String action) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$action is a local demo action. No robot command was sent.')));
}
