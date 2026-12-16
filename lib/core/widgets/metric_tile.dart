import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

class MetricTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const MetricTile(this.value, this.label, this.icon, {super.key});

  @override
  Widget build(BuildContext context) => Surface(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: KairooColors.teal),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: KairooColors.evergreen)),
          Text(label, style: const TextStyle(color: KairooColors.muted, fontSize: 12)),
        ]),
      );
}
