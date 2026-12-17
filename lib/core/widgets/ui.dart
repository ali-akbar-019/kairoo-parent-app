import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ScreenFrame extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final List<Widget> actions;
  final bool showBack;
  const ScreenFrame({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.actions = const [],
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      titleSpacing: showBack ? 0 : 22,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
      actions: actions,
    ),
    body: child,
  );
}

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;
  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 10, 20, 30),
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = constraints.maxWidth > 760
          ? (constraints.maxWidth - 700) / 2
          : padding.left;
      return ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: EdgeInsets.fromLTRB(horizontal, padding.top,
          constraints.maxWidth > 760 ? horizontal : padding.right, padding.bottom),
        children: children.map((w) => Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: w,
        )).toList(),
      );
    },
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  final VoidCallback? onTap;
  const SectionTitle(this.title, {super.key, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
        if (trailing != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: KairooColors.teal,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
            child: Text(trailing!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
      ],
    ),
  );
}

class Surface extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final BorderRadiusGeometry radius;
  final bool emphasized;
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.radius = const BorderRadius.all(Radius.circular(18)),
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? KairooColors.paper,
      borderRadius: radius,
      border: Border.all(color: emphasized ? KairooColors.turquoise.withOpacity(.65) : KairooColors.line),
      boxShadow: emphasized
          ? [BoxShadow(color: KairooColors.evergreen.withOpacity(.055), blurRadius: 18, offset: const Offset(0, 6))]
          : const [],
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
    height: 51,
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 9)],
          Text(label),
        ],
      ),
    ),
  );
}

class StatusDot extends StatelessWidget {
  final String label;
  final bool active;
  const StatusDot(this.label, {super.key, this.active = true});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF78C6A5) : KairooColors.muted.withOpacity(.75),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: 7),
      Flexible(child: Text(label, style: TextStyle(
        fontSize: 11,
        color: active ? KairooColors.evergreen : KairooColors.muted,
        fontWeight: FontWeight.w600,
      ))),
    ],
  );
}

class SettingRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: KairooColors.paper,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: KairooColors.paleMint, borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: KairooColors.evergreen, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: KairooColors.ink)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(fontSize: 11, height: 1.35, color: KairooColors.muted)),
              ],
            )),
            const SizedBox(width: 8),
            trailing ?? const Icon(Icons.chevron_right_rounded, color: KairooColors.muted, size: 20),
          ],
        ),
      ),
    ),
  );
}

void showDemoNotice(BuildContext context, String action) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text('$action is a local demo action. No robot command was sent.'),
  ));
}
