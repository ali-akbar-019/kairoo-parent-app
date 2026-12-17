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
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Good morning',
    subtitle: 'A little learning goes a long way.',
    actions: const [_NotificationBell()],
    child: PageBody(children: [
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: KairooColors.evergreen,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -34, top: -34,
              child: Container(
                width: 170, height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(.075), width: 24),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 19, 12, 17),
              child: Row(
                children: [
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 6, height: 6, decoration: const BoxDecoration(color: KairooColors.turquoise, shape: BoxShape.circle)),
                        const SizedBox(width: 7),
                        const Text('YOUR FAMILY COMPANION', style: TextStyle(color: KairooColors.turquoise, fontSize: 9, letterSpacing: 1.35, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 11),
                      const Text('Hello, Kairoo.', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -.6)),
                      const SizedBox(height: 6),
                      const Text('Ready for a curious day?', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(9)),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.circle, size: 7, color: KairooColors.yellow),
                          SizedBox(width: 7),
                          Text('Demo mode · robot not connected', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                      const SizedBox(height: 15),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/device'),
                        icon: const Icon(Icons.settings_rounded, size: 15),
                        label: const Text('Device details'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withOpacity(.38)),
                          minimumSize: const Size(0, 39),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  )),
                  SizedBox(
                    width: 132, height: 178,
                    child: Image.asset(robot, fit: BoxFit.contain, alignment: Alignment.center),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Row(children: [
        Expanded(child: _quick(context, Icons.chat_bubble_outline_rounded, 'Try playroom', 'Chat with demo Kairoo', '/playroom')),
        const SizedBox(width: 10),
        Expanded(child: _quick(context, Icons.science_outlined, 'Demo lab', 'Set up test data', '/demo-lab')),
      ]),
      const SectionTitle('Your family at a glance'),
      Row(children: [
        Expanded(child: _statTile('17 min', 'Learning today', Icons.schedule_rounded, KairooColors.paleMint)),
        const SizedBox(width: 10),
        Expanded(child: _statTile('2', 'Activities', Icons.auto_awesome_rounded, const Color(0xFFFAF0D9))),
        const SizedBox(width: 10),
        Expanded(child: _statTile('1', 'New milestone', Icons.emoji_events_outlined, const Color(0xFFF8E9E3))),
      ]),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SectionTitle('Recent activity'),
          TextButton(
            onPressed: () => context.push('/history'),
            child: const Text('View history', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      const Text('Illustrative sample sessions', style: TextStyle(color: KairooColors.muted, fontSize: 10)),
      ...demoSessions.take(3).map((s) => _sessionTile(context, s)),
      const SectionTitle('Keep curiosity growing'),
      Material(
        color: KairooColors.paleMint,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => context.push('/learn'),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.lightbulb_outline_rounded, color: KairooColors.teal)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Explore something new', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: KairooColors.ink)),
                SizedBox(height: 3),
                Text('Stories, science, numbers and more.', style: TextStyle(fontSize: 11, color: KairooColors.muted)),
              ])),
              const Icon(Icons.arrow_forward_rounded, color: KairooColors.evergreen, size: 19),
            ]),
          ),
        ),
      ),
      const SectionTitle('Parent space'),
      SettingRow(icon: Icons.tune_rounded, title: 'Parent controls', subtitle: 'Screen-free time, sound and quiet hours', onTap: () => context.push('/controls')),
      SettingRow(icon: Icons.family_restroom_rounded, title: 'Family profile', subtitle: 'Child profile and language preferences', onTap: () => context.push('/profile')),
      SettingRow(icon: Icons.settings_outlined, title: 'App settings', subtitle: 'Privacy, notifications and support', onTap: () => context.push('/settings')),
    ]),
  );

  Widget _statTile(String value, String label, IconData icon, Color tint) => Container(
      padding: const EdgeInsets.fromLTRB(11, 13, 8, 12),
      decoration: BoxDecoration(color: KairooColors.paper, borderRadius: BorderRadius.circular(16), border: Border.all(color: KairooColors.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 29, height: 29, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(9)), child: Icon(icon, size: 16, color: KairooColors.evergreen)),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: KairooColors.ink)),
        const SizedBox(height: 2),
        Text(label, maxLines: 2, style: const TextStyle(fontSize: 9, height: 1.25, color: KairooColors.muted)),
      ]),
    );
}

Widget _quick(BuildContext c, IconData i, String t, String detail, String route) => Material(
  color: KairooColors.paper,
  borderRadius: BorderRadius.circular(17),
  child: InkWell(
    borderRadius: BorderRadius.circular(17),
    onTap: () => c.push(route),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(width: 39, height: 39, decoration: BoxDecoration(color: KairooColors.paleMint, borderRadius: BorderRadius.circular(12)), child: Icon(i, color: KairooColors.evergreen, size: 20)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: KairooColors.ink)),
          const SizedBox(height: 3),
          Text(detail, style: const TextStyle(fontSize: 9, color: KairooColors.muted)),
        ])),
      ]),
    ),
  ),
);

Widget _sessionTile(BuildContext context, DemoSession s) => Material(
  color: KairooColors.paper,
  borderRadius: BorderRadius.circular(15),
  child: InkWell(
    borderRadius: BorderRadius.circular(15),
    onTap: () => context.push('/session/${demoSessions.indexOf(s)}'),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: KairooColors.paleMint, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.auto_stories_outlined, color: KairooColors.evergreen, size: 19)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: KairooColors.ink)),
          const SizedBox(height: 3),
          Text('${s.day} · ${s.category}', style: const TextStyle(fontSize: 10, color: KairooColors.muted)),
        ])),
        Text(s.duration, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: KairooColors.evergreen)),
        const SizedBox(width: 3),
        const Icon(Icons.chevron_right_rounded, color: KairooColors.muted, size: 18),
      ]),
    ),
  ),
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
      ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Image.asset('assets/illustrations/kairoo_learning_adventures.png', height: 150, fit: BoxFit.cover),
          Container(
            color: KairooColors.evergreen,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('A WORLD OF WONDER', style: TextStyle(color: KairooColors.turquoise, fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
              SizedBox(height: 5),
              Text('Follow their curiosity.', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      ),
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
      Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(color: KairooColors.evergreen, borderRadius: BorderRadius.circular(21)),
        child: Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('THIS WEEK', style: TextStyle(color: KairooColors.turquoise, fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
            SizedBox(height: 9),
            Text('1 hr 39 min', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.7)),
            SizedBox(height: 4),
            Text('Total learning time · sample data', style: TextStyle(color: Colors.white70, fontSize: 10)),
          ])),
          Container(
            width: 51, height: 51,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.10), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.auto_graph_rounded, color: KairooColors.turquoise, size: 26),
          ),
        ]),
      ),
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

