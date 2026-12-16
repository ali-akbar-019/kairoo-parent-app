import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/metric_tile.dart';
import '../../core/services/demo_service.dart';
import '../../models/demo_data.dart';

const robot = 'assets/robot/kairoo_front_transparent.png';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Your family, in sync', subtitle: 'A little progress every day',
    actions: const [_NotificationBell()],
    child: PageBody(children: [
      Surface(color: KairooColors.evergreen, padding: const EdgeInsets.fromLTRB(19, 19, 10, 17), child: Column(children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFF83D2CC), shape: BoxShape.circle)), const SizedBox(width: 7), const Text('YOUR KAIROO COMPANION', style: TextStyle(color: KairooColors.turquoise, fontSize: 9, letterSpacing: 1.35, fontWeight: FontWeight.w800))]),
            const SizedBox(height: 10),
            const Text('Ready for\na curious day?', style: TextStyle(color: Colors.white, fontSize: 24, height: 1.12, letterSpacing: -.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            const StatusDot('Demo mode · toy not connected', active: false),
            const SizedBox(height: 15),
            Row(children: const [Icon(Icons.battery_5_bar, color: KairooColors.turquoise, size: 18), SizedBox(width: 6), Text('64% battery · sample', style: TextStyle(color: Colors.white70, fontSize: 12))]),
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: () => context.go('/device'), icon: const Icon(Icons.arrow_forward_rounded, size: 15), label: const Text('Explore Kairoo'), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38), padding: const EdgeInsets.symmetric(horizontal: 12))),
          ])),
          SizedBox(width: 142, height: 190, child: Image.asset(robot, fit: BoxFit.contain)),
        ]),
      ])),
      Row(children: [
        Expanded(child: _quick(context, Icons.chat_bubble_outline, 'Try playroom', '/playroom')) ,
        const SizedBox(width: 10),
        Expanded(child: _quick(context, Icons.science_outlined, 'Demo lab', '/demo-lab')),
      ]),
      Row(children: [
        Expanded(child: _quick(context, Icons.tune, 'Parent controls', '/controls')),
        const SizedBox(width: 10),
        Expanded(child: _quick(context, Icons.remove_red_eye_outlined, 'Expressions', '/expressions')),
      ]),
      Row(children: [
        Expanded(child: _quick(context, Icons.auto_stories_outlined, 'Learning', '/learn')),
        const SizedBox(width: 10),
        Expanded(child: _quick(context, Icons.insights_outlined, 'Progress', '/progress')),
      ]),
      const SectionTitle('Today at a glance'),
      const Text('Illustrative sample data', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
      Row(children: [
        Expanded(child: MetricTile('17 min', 'Learning time', Icons.schedule)),
        SizedBox(width: 10),
        Expanded(child: MetricTile('2', 'Activities', Icons.auto_awesome)),
      ]),
      SectionTitle('Recent activity', trailing: 'See all', onTap: () => context.push('/history')),
      const Text('Sample sessions', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
      ...demoSessions.take(2).map((s) => _sessionTile(context, s)),
      Surface(child: Row(children: [
        const Icon(Icons.lightbulb_outline, color: KairooColors.teal),
        const SizedBox(width: 12),
        const Expanded(child: Text('Small moments add up. Try a short story or a curious question together today.', style: TextStyle(fontSize: 13))),
        IconButton(onPressed: () => context.push('/learn'), icon: const Icon(Icons.arrow_forward)),
      ])),
      const SectionTitle('A little milestone'),
      InkWell(onTap: () => context.push('/achievements'), child: Surface(child: Row(children: [
        Container(width: 40, height: 40, decoration: BoxDecoration(color: KairooColors.yellow.withOpacity(0.28), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.emoji_events_outlined, color: KairooColors.evergreen)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Curious mind', style: TextStyle(fontWeight: FontWeight.w800)),
          Text('10 questions explored · sample achievement', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
        ])),
        const Icon(Icons.chevron_right, color: KairooColors.muted),
      ]))),
      const SectionTitle('Parent space'),
      SettingRow(icon: Icons.person_outline, title: 'Family profile', subtitle: 'Parent and child details', onTap: () => context.push('/profile')),
      SettingRow(icon: Icons.settings_outlined, title: 'App settings', subtitle: 'Preferences, help and about', onTap: () => context.push('/settings')),
    ]),
  );
}
Widget _quick(BuildContext c, IconData i, String t, String route) => Material(
  color: Colors.white,
  borderRadius: BorderRadius.circular(17),
  child: InkWell(
    borderRadius: BorderRadius.circular(17), onTap: () => c.push(route),
    child: Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 10, 13),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: KairooColors.line)),
      child: Row(children: [
        Container(width: 37, height: 37, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(i, color: KairooColors.evergreen, size: 19)),
        const SizedBox(width: 10),
        Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5, color: KairooColors.ink))),
        const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: KairooColors.muted),
      ]),
    ),
  ),
);
Widget _sessionTile(BuildContext context, DemoSession s) => InkWell(
  borderRadius: BorderRadius.circular(16),
  onTap: () => context.push('/session/${demoSessions.indexOf(s)}'),
  child: Surface(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), child: Row(children: [
    Container(width: 38, height: 38, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.auto_stories_outlined, color: KairooColors.evergreen)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      Text('${s.day} · ${s.category}', style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
    ])),
    Text(s.duration, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
    const SizedBox(width: 4), const Icon(Icons.chevron_right, color: KairooColors.muted, size: 18),
  ])),
);


class _NotificationBell extends StatefulWidget {
  const _NotificationBell();
  @override
  State<_NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<_NotificationBell> {
  final service = DemoService();
  late Future<int> unreadCount = _loadCount();

  Future<int> _loadCount() async {
    final values = await Future.wait([
      service.readNotificationIds(),
      service.dismissedNotificationIds(),
      service.notificationPreference(DemoService.notificationLearningKey),
      service.notificationPreference(DemoService.notificationDeviceKey),
      service.notificationPreference(DemoService.notificationBatteryKey),
      service.notificationPreference(DemoService.notificationAchievementsKey),
    ]);
    final read = values[0] as Set<String>;
    final dismissed = values[1] as Set<String>;
    final enabled = <String, bool>{
      'learning-summary-01': values[2] as bool,
      'connection-unavailable-01': values[3] as bool,
      'battery-reminder-01': values[4] as bool,
      'lesson-milestone-01': values[5] as bool,
      'quiet-hours-01': true,
    };
    return enabled.entries.where((entry) => entry.value && !read.contains(entry.key) && !dismissed.contains(entry.key)).length;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<int>(
    future: unreadCount,
    builder: (context, snapshot) {
      final count = snapshot.data ?? 0;
      return IconButton(
        tooltip: count == 0 ? 'Notifications' : '$count unread notifications',
        onPressed: () async {
          await context.push('/notifications');
          if (mounted) setState(() => unreadCount = _loadCount());
        },
        icon: Stack(clipBehavior: Clip.none, children: [
          const Icon(Icons.notifications_none),
          if (count > 0) Positioned(right: -5, top: -4, child: Container(
            constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: const BoxDecoration(color: KairooColors.coral, shape: BoxShape.circle),
            child: Text(count > 9 ? '9+' : '$count', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
          )),
        ]),
      );
    },
  );
}

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});
  final categories = const [
    ('Stories', 'Little adventures and imagination', Icons.auto_stories, 'assets/illustrations/kairoo_learning_scene.png'),
    ('Science', 'Discover how the world works', Icons.science_outlined, 'assets/illustrations/kairoo_learning_adventures.png'),
    ('Mathematics', 'Numbers, patterns and shapes', Icons.calculate_outlined, 'assets/illustrations/learning_symbols.jpg'),
    ('Languages', 'Urdu and English practice', Icons.translate, 'assets/illustrations/learning_symbols.jpg'),
    ('General knowledge', 'Big questions, simple answers', Icons.public, 'assets/illustrations/kairoo_learning_scene.png'),
    ('Creative thinking', 'Imagine, invent and explore', Icons.palette_outlined, 'assets/illustrations/kairoo_learning_adventures.png'),
  ];
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Explore learning', subtitle: 'Curiosity starts with one question',
    child: PageBody(children: [
      ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/illustrations/kairoo_learning_adventures.png', height: 175, width: double.infinity, fit: BoxFit.cover)),
      const SectionTitle('Learning worlds'),
      ...categories.map((c) => InkWell(onTap: () => context.push('/activity/${Uri.encodeComponent(c.$1)}'),
        child: Surface(padding: const EdgeInsets.all(12), child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(c.$4, width: 76, height: 70, fit: BoxFit.cover)),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.$1, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4), Text(c.$2, style: const TextStyle(fontSize: 12, color: KairooColors.muted)),
          ])),
          const Icon(Icons.chevron_right, color: KairooColors.muted),
        ])),
      )),
      const SectionTitle('Recently explored'),
      ...demoSessions.take(3).map((s) => _sessionTile(context, s)),
      SettingRow(icon: Icons.calendar_month_outlined, title: 'Learning plan', subtitle: 'A gentle weekly rhythm', onTap: () => context.push('/learning-plan')),
    ]),
  );
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Learning progress', subtitle: 'A sample snapshot for this week',
    child: PageBody(children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: KairooColors.evergreen, borderRadius: BorderRadius.circular(18)), child: Row(children: const [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TOTAL LEARNING TIME', style: TextStyle(color: KairooColors.turquoise, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
          SizedBox(height: 8), Text('1 hr 39 min', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800)),
          Text('Sample data · not live analytics', style: TextStyle(color: Colors.white70, fontSize: 11)),
        ])),
        Icon(Icons.auto_graph, color: KairooColors.turquoise, size: 38),
      ])),
      Row(children: [
        Expanded(child: MetricTile('12', 'Activities', Icons.check_circle_outline)),
        SizedBox(width: 10), Expanded(child: MetricTile('4 days', 'Active this week', Icons.local_fire_department_outlined)),
      ]),
      const SectionTitle('Learning minutes'),
      Surface(padding: const EdgeInsets.fromLTRB(12, 20, 18, 12), child: SizedBox(height: 190, child: BarChart(BarChartData(
        alignment: BarChartAlignment.spaceAround, maxY: 24, minY: 0,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (v) => FlLine(color: KairooColors.line, strokeWidth: 1)),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: KairooColors.muted)))),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, m) => Padding(padding: const EdgeInsets.only(top: 8), child: Text(['M','T','W','T','F','S','S'][v.toInt().clamp(0,6).toInt()], style: const TextStyle(fontSize: 10, color: KairooColors.muted))))),
        ),
        barGroups: List.generate(7, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: weeklyMinutes[i], width: 15, color: KairooColors.teal, borderRadius: BorderRadius.circular(4))])),
      )))),
      const SectionTitle('Topics explored'),
      const Surface(child: Column(children: [
        _TopicBar('Stories', .82, KairooColors.teal),
        _TopicBar('Mathematics', .66, KairooColors.yellow),
        _TopicBar('Science', .48, KairooColors.coral),
        _TopicBar('Languages', .38, KairooColors.evergreen),
      ])),
      SettingRow(icon: Icons.history, title: 'Activity history', subtitle: 'Review recent learning sessions', onTap: () => context.push('/history')),
      SettingRow(icon: Icons.emoji_events_outlined, title: 'Achievements', subtitle: 'Small milestones from sample data', onTap: () => context.push('/achievements')),
    ]),
  );
}
class _TopicBar extends StatelessWidget {
  final String title; final double value; final Color color;
  const _TopicBar(this.title, this.value, this.color);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))), Text('${(value*100).round()}%', style: const TextStyle(color: KairooColors.muted, fontSize: 12))]),
    const SizedBox(height: 7), ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: value, minHeight: 7, color: color, backgroundColor: KairooColors.neutral)),
  ]));
}

