import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../core/widgets/metric_tile.dart';
import '../../core/services/demo_service.dart';
import '../../models/demo_data.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _ParentNotification {
  final String id;
  final String title;
  final String message;
  final String timestamp;
  final String category;
  final IconData icon;
  final String detail;
  final String actionLabel;
  final String actionRoute;
  final bool urgent;
  const _ParentNotification({
    required this.id, required this.title, required this.message,
    required this.timestamp, required this.category, required this.icon,
    required this.detail, required this.actionLabel, required this.actionRoute,
    this.urgent = false,
  });
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final DemoService service = DemoService();
  String filter = 'All';
  late Future<(Set<String>, Set<String>, Map<String, bool>)> inboxState = _loadState();

  static const notifications = <_ParentNotification>[
    _ParentNotification(
      id: 'learning-summary-01', title: 'Learning summary ready',
      message: 'Your child explored stories and counting today.', timestamp: 'Today · 10:45',
      category: 'Learning', icon: Icons.auto_stories_outlined,
      detail: 'A sample learning summary is available in the activity history. It highlights the topics shown in this demonstration and is not a record from a live robot session.',
      actionLabel: 'View activity history', actionRoute: '/history'),
    _ParentNotification(
      id: 'battery-reminder-01', title: 'Battery reminder',
      message: 'Sample device battery is at 64%.', timestamp: 'Yesterday · 18:20',
      category: 'Device', icon: Icons.battery_5_bar,
      detail: 'This is illustrative device telemetry for the app preview. No physical battery reading is available until the robot hardware connection is integrated.',
      actionLabel: 'Open device details', actionRoute: '/device'),
    _ParentNotification(
      id: 'connection-unavailable-01', title: 'Connection unavailable',
      message: 'KAIROO is not connected in this demo.', timestamp: 'Yesterday · 08:10',
      category: 'Device', icon: Icons.wifi_off_outlined,
      detail: 'The parent app currently demonstrates the pairing journey only. Bluetooth discovery, Wi-Fi provisioning and robot communication still require the device protocol and integration.',
      actionLabel: 'Review pairing', actionRoute: '/pairing'),
    _ParentNotification(
      id: 'lesson-milestone-01', title: 'A learning milestone to celebrate',
      message: 'A sample lesson preview has reached its final step.', timestamp: 'Monday · 16:35',
      category: 'Learning', icon: Icons.flag_outlined,
      detail: 'This milestone reflects locally saved lesson-preview progress. It should be treated as a preview of how progress notifications could work, not as verified child activity.',
      actionLabel: 'View progress', actionRoute: '/progress'),
    _ParentNotification(
      id: 'quiet-hours-01', title: 'Quiet hours preference',
      message: 'Review when non-urgent updates should be delivered.', timestamp: 'Monday · 09:00',
      category: 'Reminder', icon: Icons.nightlight_outlined,
      detail: 'Quiet delivery is currently a saved app preference. Actual push notification scheduling is not configured in this local build.',
      actionLabel: 'Open parent controls', actionRoute: '/controls'),
  ];

  Future<(Set<String>, Set<String>, Map<String, bool>)> _loadState() async {
    final results = await Future.wait([
      service.notificationPreference(DemoService.notificationLearningKey),
      service.notificationPreference(DemoService.notificationDeviceKey),
      service.notificationPreference(DemoService.notificationBatteryKey),
      service.notificationPreference(DemoService.notificationAchievementsKey),
    ]);
    return (
      await service.readNotificationIds(),
      await service.dismissedNotificationIds(),
      {'learning': results[0] as bool, 'device': results[1] as bool, 'battery': results[2] as bool, 'achievements': results[3] as bool},
    );
  }

  void _refresh() => setState(() => inboxState = _loadState());

  Future<void> _markAll(Set<String> visibleIds) async {
    await service.markAllNotificationsRead(visibleIds);
    _refresh();
  }

  Future<void> _openNotification(_ParentNotification item, bool isRead) async {
    if (!isRead) await service.markNotificationRead(item.id);
    if (!mounted) return;
    _refresh();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: KairooColors.line, borderRadius: BorderRadius.circular(8)))),
            const SizedBox(height: 20),
            Row(children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(item.icon, color: KairooColors.evergreen)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.category.toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 1, color: KairooColors.teal, fontWeight: FontWeight.w800)),
                Text(item.timestamp, style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
              ])),
              if (item.urgent) const Icon(Icons.priority_high, color: Colors.deepOrange),
            ]),
            const SizedBox(height: 17),
            Text(item.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: KairooColors.ink)),
            const SizedBox(height: 8),
            Text(item.detail, style: const TextStyle(height: 1.5, fontSize: 13, color: KairooColors.muted)),
            const SizedBox(height: 20),
            PrimaryButton(item.actionLabel, onPressed: () {
              Navigator.of(sheetContext).pop();
              context.push(item.actionRoute);
            }),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () async {
                await service.dismissNotification(item.id);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                _refresh();
              },
              icon: const Icon(Icons.archive_outlined), label: const Text('Archive this notification'),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _clearInbox() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear notification centre?'),
        content: const Text('This hides all current sample notifications from this device. It does not delete learning progress or device settings.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Clear inbox')),
        ],
      ),
    );
    if (confirmed == true) {
      await service.clearNotifications(notifications.map((item) => item.id));
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Notifications', showBack: true,
    actions: [
      TextButton(onPressed: () async {
        final state = await inboxState;
        final ids = notifications.where((n) {
          if (state.$2.contains(n.id)) return false;
          if (n.id == 'learning-summary-01' && !state.$3['learning']!) return false;
          if (n.id == 'lesson-milestone-01' && !state.$3['achievements']!) return false;
          if (n.id == 'battery-reminder-01' && !state.$3['battery']!) return false;
          if (n.id == 'connection-unavailable-01' && !state.$3['device']!) return false;
          return true;
        }).map((n) => n.id);
        await _markAll(ids.toSet());
      }, child: const Text('Read all')),
      IconButton(tooltip: 'Clear inbox', onPressed: _clearInbox, icon: const Icon(Icons.delete_outline)),
    ],
    child: PageBody(children: [
      const Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, color: KairooColors.evergreen, size: 19),
        SizedBox(width: 10),
        Expanded(child: Text('These are locally stored sample alerts. Push notifications and live robot events are not connected in this build.', style: TextStyle(fontSize: 11, height: 1.4))),
      ])),
      FutureBuilder<(Set<String>, Set<String>, Map<String, bool>)>(
        future: inboxState,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Surface(child: Center(child: CircularProgressIndicator()));
          final readIds = snapshot.data!.$1;
          final dismissedIds = snapshot.data!.$2;
          final preferences = snapshot.data!.$3;
          final available = notifications.where((n) {
            if (dismissedIds.contains(n.id)) return false;
            if (n.id == 'learning-summary-01' && preferences['learning'] == false) return false;
            if (n.id == 'lesson-milestone-01' && preferences['achievements'] == false) return false;
            if (n.id == 'battery-reminder-01' && preferences['battery'] == false) return false;
            if (n.id == 'connection-unavailable-01' && preferences['device'] == false) return false;
            return true;
          }).toList();
          final unreadCount = available.where((n) => !readIds.contains(n.id)).length;
          final visible = available.where((n) {
            if (filter == 'Unread' && readIds.contains(n.id)) return false;
            if (filter == 'Learning' && n.category != 'Learning') return false;
            if (filter == 'Device' && n.category != 'Device') return false;
            if (filter == 'Reminders' && n.category != 'Reminder') return false;
            return true;
          }).toList();
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('$unreadCount unread · ${available.length} total', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
              if (available.isNotEmpty) TextButton(onPressed: _clearInbox, child: const Text('Clear all')),
            ]),
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              for (final option in ['All', 'Unread', 'Learning', 'Device', 'Reminders'])
                Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
                  label: Text(option), selected: filter == option,
                  onSelected: (_) => setState(() => filter = option),
                  selectedColor: KairooColors.mint,
                  labelStyle: TextStyle(fontSize: 11, color: filter == option ? KairooColors.evergreen : KairooColors.muted, fontWeight: FontWeight.w700),
                  side: BorderSide(color: filter == option ? KairooColors.teal : KairooColors.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                )),
            ])),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              Surface(child: Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Column(children: [
                const Icon(Icons.notifications_none, size: 34, color: KairooColors.muted),
                const SizedBox(height: 10),
                Text(available.isEmpty ? 'You’re all caught up.' : 'No ${filter.toLowerCase()} notifications', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('New updates will appear here when available.', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
              ]))))
            else
              ...visible.map((item) {
                final isRead = readIds.contains(item.id);
                return Padding(padding: const EdgeInsets.only(bottom: 9), child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => _openNotification(item, isRead),
                  child: Surface(color: isRead ? Colors.white : KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 38, height: 38, decoration: BoxDecoration(color: isRead ? KairooColors.neutral : Colors.white, borderRadius: BorderRadius.circular(11)), child: Icon(item.icon, color: KairooColors.teal, size: 20)),
                    const SizedBox(width: 11),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))),
                        if (!isRead) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.circle, size: 8, color: KairooColors.teal)),
                      ]),
                      const SizedBox(height: 3),
                      Text(item.message, style: const TextStyle(fontSize: 11, height: 1.35, color: KairooColors.muted)),
                      const SizedBox(height: 6),
                      Text('${item.category}  ·  ${item.timestamp}', style: const TextStyle(fontSize: 10, color: KairooColors.muted)),
                    ])),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: KairooColors.muted, size: 18),
                  ])),
                ));
              }),
          ]);
        },
      ),
    ]),
  );
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final service = DemoService();
  late Future<Map<String, String>> profile = service.childProfile();

  @override
  Widget build(BuildContext context) => ScreenFrame(
        title: 'Family profile',
        showBack: true,
        child: PageBody(children: [
          Surface(child: Row(children: [
            const CircleAvatar(radius: 27, backgroundColor: KairooColors.mint, child: Icon(Icons.family_restroom_outlined, color: KairooColors.evergreen, size: 25)),
            const SizedBox(width: 13),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Parent access', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              Text('Protected by this device’s parent gate', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
            ])),
            const Icon(Icons.lock_outline, color: KairooColors.muted),
          ])),
          const SectionTitle('Child profile'),
          FutureBuilder<Map<String, String>>(
            future: profile,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Surface(child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return const Surface(child: Text('Could not load the local child profile.'));
              }
              final data = snapshot.data!;
              final ageBand = data['ageBand'] ?? '';
              final language = data['language'] ?? '';
              final nickname = data['nickname'] ?? 'Child';
              final initial = nickname.isEmpty ? 'C' : nickname.substring(0, 1).toUpperCase();
              return Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CircleAvatar(radius: 24, backgroundColor: const Color(0xFFF8E8C6), child: Text(initial, style: const TextStyle(color: KairooColors.evergreen, fontWeight: FontWeight.w800, fontSize: 18))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(nickname, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text('$ageBand · $language', style: const TextStyle(color: KairooColors.muted, fontSize: 12)),
                  ])),
                  IconButton(tooltip: 'Edit child profile', onPressed: () async {
                    await context.push('/child-edit');
                    if (mounted) setState(() => profile = service.childProfile());
                  }, icon: const Icon(Icons.edit_outlined, color: KairooColors.teal)),
                ]),
                const Divider(height: 22),
                const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.translate_outlined, color: KairooColors.teal, size: 18),
                  SizedBox(width: 9),
                  Expanded(child: Text('Language preference guides the intended learning experience. It does not change safety rules or parent-set limits.', style: TextStyle(fontSize: 11, height: 1.4, color: KairooColors.muted))),
                ]),
              ]));
            },
          ),
          SettingRow(icon: Icons.manage_accounts_outlined, title: 'Parent account', subtitle: 'Account details require a connected authentication service', onTap: () => showDemoNotice(context, 'Parent account management is not connected in this demo')), 
          SettingRow(icon: Icons.child_care_outlined, title: 'Edit child profile', subtitle: 'Nickname, age band and language', onTap: () => context.push('/child-edit')),
          SettingRow(icon: Icons.calendar_month_outlined, title: 'Learning preferences', subtitle: 'Choose topics to revisit this week', onTap: () => context.push('/learning-plan')),
          SettingRow(icon: Icons.logout, title: 'Sign out', subtitle: 'Return to the local sign-in screen', onTap: () => context.go('/signin')),
        ]),
      );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Settings', showBack: true,
    child: PageBody(children: [
      const SectionTitle('App preferences'),
      SettingRow(icon: Icons.notifications_outlined, title: 'Notification preferences', subtitle: 'Choose which updates matter to you', onTap: () => context.push('/notification-settings')),
      SettingRow(icon: Icons.inbox_outlined, title: 'Notification centre', subtitle: 'Review device and learning updates', onTap: () => context.push('/notifications')),
      SettingRow(icon: Icons.shield_outlined, title: 'Privacy centre', subtitle: 'Data, microphone and parent security', onTap: () => context.push('/privacy')),
      SettingRow(icon: Icons.tune, title: 'Parent controls', subtitle: 'Quiet hours and listening preferences', onTap: () => context.push('/controls')),
      SettingRow(icon: Icons.lock_outline, title: 'Change parent PIN', subtitle: 'Update the device-local parent security code', onTap: () => context.push('/change-parent-pin')),
      SettingRow(icon: Icons.face_retouching_natural, title: 'Kairoo’s personality', subtitle: 'Sample voice styles and interaction modes', onTap: () => context.push('/personas')),
      const SectionTitle('Testing'),
      SettingRow(icon: Icons.science_outlined, title: 'Demo & testing lab', subtitle: 'Load sample data and test app experiences', onTap: () => context.push('/demo-lab')),
      SettingRow(icon: Icons.chat_bubble_outline, title: 'KAIROO playroom', subtitle: 'Try the conversation simulator', onTap: () => context.push('/playroom')),
      const SectionTitle('Support'),
      SettingRow(icon: Icons.help_outline, title: 'Help and support', subtitle: 'Support content is not connected yet', onTap: () => showDemoNotice(context, 'Help centre')),
      SettingRow(icon: Icons.info_outline, title: 'About Kairoo', subtitle: 'KAIROO Parent · version 1.0.0 demo', onTap: () => showAboutDialog(context: context, applicationName: 'KAIROO Parent', applicationVersion: '1.0.0 demo')),
    ]),
  );
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final service = DemoService();
  static const trackedLessons = ['Stories', 'Science', 'Mathematics', 'Languages'];
  late Future<Map<String, int>> progress = service.lessonProgressFor(trackedLessons);

  void _refresh() => setState(() { progress = service.lessonProgressFor(trackedLessons); });

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Activity history', showBack: true,
    subtitle: 'A record of learning moments and lesson previews',
    child: PageBody(children: [
      const Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.insights_outlined, color: KairooColors.evergreen), SizedBox(width: 10),
        Expanded(child: Text('Completed steps below are saved on this phone. The dated sessions are illustrative examples, not recorded activity.', style: TextStyle(fontSize: 12, height: 1.4))),
      ])),
      const SectionTitle('Your lesson milestones'),
      FutureBuilder<Map<String, int>>(
        future: progress,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Surface(child: Center(child: CircularProgressIndicator()));
          final values = snapshot.data!;
          final total = values.values.fold<int>(0, (sum, value) => sum + value);
          final completed = values.values.where((value) => value == 4).length;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: MetricTile('$total / 16', 'Steps explored', Icons.flag_outlined)),
              const SizedBox(width: 10),
              Expanded(child: MetricTile('$completed / 4', 'Lessons finished', Icons.check_circle_outline)),
            ]),
            ...trackedLessons.map((title) {
              final count = values[title] ?? 0;
              return Surface(padding: const EdgeInsets.all(13), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800))), Text('$count of 4', style: const TextStyle(fontSize: 11, color: KairooColors.muted))]),
                const SizedBox(height: 8),
                ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: count / 4, minHeight: 7, color: KairooColors.teal, backgroundColor: KairooColors.neutral)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text(count == 4 ? 'Preview completed' : count == 0 ? 'Not started' : 'In progress', style: const TextStyle(fontSize: 11, color: KairooColors.muted))),
                  TextButton(onPressed: () async { await service.resetLessonProgress(title); _refresh(); }, child: const Text('Reset')),
                  TextButton(onPressed: () => context.push('/activity/${Uri.encodeComponent(title)}').then((_) => _refresh()), child: const Text('Open')),
                ]),
              ]));
            }),
          ]);
        },
      ),
      const SectionTitle('Illustrative session history'),
      ...demoSessions.asMap().entries.map((entry) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/session/${entry.key}'),
        child: Surface(child: Row(children: [
          const Icon(Icons.play_circle_outline, color: KairooColors.teal, size: 28), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.value.title, style: const TextStyle(fontWeight: FontWeight.w800)), Text('${entry.value.day} · ${entry.value.time} · ${entry.value.category}', style: const TextStyle(color: KairooColors.muted, fontSize: 11)),
          ])), Text(entry.value.duration, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const Icon(Icons.chevron_right, color: KairooColors.muted),
        ])),
      )),
    ]),
  );
}

class LearningPlanScreen extends StatefulWidget {
  const LearningPlanScreen({super.key});
  @override
  State<LearningPlanScreen> createState() => _LearningPlanScreenState();
}

class _LearningPlanScreenState extends State<LearningPlanScreen> {
  final service = DemoService();
  final selected = <String>{'Stories', 'Mathematics'};
  final interests = <String>{'Animals', 'Space'};
  final choices = const ['Stories', 'Science', 'Mathematics', 'Languages', 'General knowledge', 'Creative thinking'];
  final interestChoices = const ['Animals', 'Space', 'Dinosaurs', 'Nature', 'Music', 'Vehicles', 'Art', 'Everyday life'];
  final focusChoices = const ['Counting', 'Listening', 'Vocabulary', 'Problem solving', 'Curiosity'];
  String focus = 'Counting';
  String difficulty = 'Just right';
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await Future.wait([
      service.learningTopics(),
      service.learningInterests(),
      service.learningFocus(),
      service.learningDifficulty(),
    ]);
    if (!mounted) return;
    setState(() {
      selected..clear()..addAll(values[0] as List<String>);
      interests..clear()..addAll(values[1] as List<String>);
      focus = values[2] as String;
      difficulty = values[3] as String;
      loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => saving = true);
    await service.saveLearningPlan(
      topics: selected.toList(),
      focus: focus,
      difficulty: difficulty,
      interests: interests.toList(),
    );
    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Learning plan saved on this device.')));
  }

  Widget _choiceList(List<String> values, Set<String> chosen) => Wrap(
    spacing: 8, runSpacing: 8,
    children: values.map((value) => FilterChip(
      label: Text(value), selected: chosen.contains(value),
      onSelected: (active) => setState(() { if (active) { chosen.add(value); } else { chosen.remove(value); } }),
      selectedColor: KairooColors.mint, checkmarkColor: KairooColors.evergreen,
      side: BorderSide(color: chosen.contains(value) ? KairooColors.teal : KairooColors.line),
    )).toList(),
  );

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Learning plan', showBack: true,
    subtitle: 'Shape a thoughtful week of discovery',
    child: loading ? const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())) : PageBody(children: [
      Surface(color: KairooColors.evergreen, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('THIS WEEK', style: TextStyle(color: KairooColors.turquoise, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
        SizedBox(height: 9),
        Text('A little structure. Plenty of room for curiosity.', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
        SizedBox(height: 7),
        Text('Choose a few areas to encourage. Kairoo’s real lesson recommendations will require the learning service.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.45)),
      ])),
      const SectionTitle('Learning areas'),
      const Text('Select the topics you would like to revisit.', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
      Surface(child: _choiceList(choices, selected)),
      const SectionTitle('Focus skill'),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Give this week a gentle focus', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: focus, isExpanded: true, decoration: const InputDecoration(labelText: 'Focus skill'), items: focusChoices.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => focus = v); }),
        const SizedBox(height: 14),
        const Text('Activity difficulty', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        SegmentedButton<String>(segments: const [ButtonSegment(value: 'Easier', label: Text('Easier')), ButtonSegment(value: 'Just right', label: Text('Balanced')), ButtonSegment(value: 'Stretch', label: Text('Stretch'))], selected: {difficulty}, onSelectionChanged: (v) => setState(() => difficulty = v.first)),
      ])),
      const SectionTitle('Interests for examples'),
      const Text('Interests can make practice feel familiar. These are saved preferences, not a live AI setting.', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
      Surface(child: _choiceList(interestChoices, interests)),
      Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Icon(Icons.info_outline, color: KairooColors.evergreen), SizedBox(width: 10),
        Expanded(child: Text('Safety rules, daily limits and parent controls remain separate from learning preferences.', style: TextStyle(fontSize: 12, height: 1.4))),
      ])),
      PrimaryButton(saving ? 'Saving…' : 'Save learning plan', onPressed: saving ? null : _save),
    ]),
  );
}

class PersonasScreen extends StatefulWidget {
  const PersonasScreen({super.key});
  @override
  State<PersonasScreen> createState() => _PersonasScreenState();
}
class _PersonasScreenState extends State<PersonasScreen> {
  int selected = 0;
  final options = const [
    ('Friendly bear','Cheerful friend','Playful, short and warm',Color(0xFF5BC0EB)),
    ('Miss Noor','Kind teacher','One question at a time',Color(0xFFEBCB78)),
    ('Chacha Kahani','Storyteller','Slow, tiny stories',Color(0xFFE9A18D)),
    ('Captain Zara','Explorer','Turns tasks into missions',Color(0xFF7AD9B5)),
  ];
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Kairoo’s personality', showBack: true,
    child: PageBody(children: [
      const Text('Choose a style for the demonstration preview. Real voice and personality controls require AI service integration.'),
      ...List.generate(options.length, (i) => InkWell(onTap: () => setState(() => selected = i), child: Surface(color: selected == i ? KairooColors.mint : Colors.white, child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: options[i].$4, borderRadius: BorderRadius.circular(12))),
        const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(options[i].$1, style: const TextStyle(fontWeight: FontWeight.w800)), Text(options[i].$2, style: const TextStyle(fontSize: 12)), Text(options[i].$3, style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
        ])), if (selected == i) const Icon(Icons.check_circle, color: KairooColors.teal),
      ])))),
      PrimaryButton('Save style', onPressed: () => showDemoNotice(context, 'Personality style')),
    ]),
  );
}

class SafetyReportScreen extends StatelessWidget {
  const SafetyReportScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Safety activity report', showBack: true,
    child: PageBody(children: [
      Surface(color: KairooColors.mint, child: const Text('Illustrative parent-facing review items. These are not generated from real child conversations or device events.', style: TextStyle(height: 1.45))),
      const SectionTitle('Sample review items'),
      const SettingRow(icon: Icons.flag_outlined, title: 'Parent review example', subtitle: 'A sample interaction could be flagged for a parent to review.'),
      const SettingRow(icon: Icons.lock_outline, title: 'Sensitive topic handling', subtitle: 'Actual safety detection and escalation require backend policy integration.'),
      const SettingRow(icon: Icons.support_agent, title: 'Get support', subtitle: 'Support contact details have not been supplied.'),
    ]),
  );
}


class SessionDetailScreen extends StatelessWidget {
  final int index;
  const SessionDetailScreen({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final session = demoSessions[index.clamp(0, demoSessions.length - 1).toInt()];
    return ScreenFrame(
      title: 'Learning session',
      showBack: true,
      subtitle: 'Illustrative sample activity',
      child: PageBody(children: [
        Surface(color: KairooColors.evergreen, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SESSION SUMMARY', style: TextStyle(color: KairooColors.turquoise, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(session.title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${session.day} · ${session.time}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ])),
        Row(children: [
          Expanded(child: MetricTile(session.duration, 'Time spent', Icons.schedule)),
          const SizedBox(width: 10),
          Expanded(child: MetricTile(session.category, 'Topic', Icons.auto_stories_outlined)),
        ]),
        const SectionTitle('What was explored'),
        const Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('This sample summary shows how a parent could review a completed learning moment.', style: TextStyle(height: 1.45)),
          SizedBox(height: 10),
          Text('• A short introduction to the topic', style: TextStyle(fontSize: 13)),
          SizedBox(height: 6),
          Text('• A guided question and response', style: TextStyle(fontSize: 13)),
          SizedBox(height: 6),
          Text('• A simple idea to revisit together', style: TextStyle(fontSize: 13)),
        ])),
        const Text('No recording or transcript is available in this demo. This session is illustrative sample data, not a real child interaction.', style: TextStyle(color: KairooColors.muted, fontSize: 11, height: 1.4)),
      ]),
    );
  }
}


class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final service = DemoService();
  bool learning = true;
  bool device = true;
  bool battery = true;
  bool quietDelivery = false;
  bool achievements = true;
  bool dailyDigest = false;
  String digestTime = '18:00';
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await Future.wait([
      service.notificationPreference(DemoService.notificationLearningKey),
      service.notificationPreference(DemoService.notificationDeviceKey),
      service.notificationPreference(DemoService.notificationBatteryKey),
      service.notificationPreference(DemoService.notificationQuietKey, fallback: false),
      service.notificationPreference(DemoService.notificationAchievementsKey),
      service.notificationPreference(DemoService.notificationDigestKey, fallback: false),
      service.notificationDigestTime(),
    ]);
    if (!mounted) return;
    setState(() {
      learning = values[0] as bool;
      device = values[1] as bool;
      battery = values[2] as bool;
      quietDelivery = values[3] as bool;
      achievements = values[4] as bool;
      dailyDigest = values[5] as bool;
      digestTime = values[6] as String;
      loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      await Future.wait([
        service.setNotificationPreference(DemoService.notificationLearningKey, learning),
        service.setNotificationPreference(DemoService.notificationDeviceKey, device),
        service.setNotificationPreference(DemoService.notificationBatteryKey, battery),
        service.setNotificationPreference(DemoService.notificationQuietKey, quietDelivery),
        service.setNotificationPreference(DemoService.notificationAchievementsKey, achievements),
        service.setNotificationPreference(DemoService.notificationDigestKey, dailyDigest),
        service.setNotificationDigestTime(digestTime),
      ]);
      if (mounted) showDemoNotice(context, 'Notification preferences saved on this device');
    } catch (_) {
      if (mounted) showDemoNotice(context, 'Could not save preferences. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _switch({required String title, required String subtitle, required bool value, required ValueChanged<bool> onChanged}) =>
      SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)), value: value, onChanged: onChanged);

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Notification preferences', showBack: true,
    child: PageBody(children: [
      const Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, color: KairooColors.evergreen), SizedBox(width: 10),
        Expanded(child: Text('These settings control the local notification preview. Push delivery, scheduled digests and real device alerts need a notification service integration.', style: TextStyle(fontSize: 11, height: 1.4))),
      ])),
      if (loading)
        const Surface(child: Center(child: Padding(padding: EdgeInsets.all(22), child: CircularProgressIndicator())))
      else ...[
        const SectionTitle('Learning updates'),
        Surface(child: Column(children: [
          _switch(title: 'Learning summaries', subtitle: 'Session and progress updates', value: learning, onChanged: (v) => setState(() => learning = v)),
          const Divider(height: 1),
          _switch(title: 'Achievements and milestones', subtitle: 'Gentle celebrations of learning progress', value: achievements, onChanged: (v) => setState(() => achievements = v)),
          const Divider(height: 1),
          _switch(title: 'Daily learning digest', subtitle: 'A single daily summary instead of separate updates', value: dailyDigest, onChanged: (v) => setState(() => dailyDigest = v)),
          if (dailyDigest) ...[
            const Divider(height: 1),
            Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(children: [
              const Expanded(child: Text('Preferred digest time', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
              DropdownButton<String>(value: digestTime, underline: const SizedBox.shrink(), items: const [
                DropdownMenuItem(value: '08:00', child: Text('8:00 AM')),
                DropdownMenuItem(value: '12:00', child: Text('12:00 PM')),
                DropdownMenuItem(value: '18:00', child: Text('6:00 PM')),
                DropdownMenuItem(value: '20:00', child: Text('8:00 PM')),
              ], onChanged: (v) { if (v != null) setState(() => digestTime = v); }),
            ])),
          ],
        ])),
        const SectionTitle('Device updates'),
        Surface(child: Column(children: [
          _switch(title: 'Connection status', subtitle: 'Robot connection and availability notices', value: device, onChanged: (v) => setState(() => device = v)),
          const Divider(height: 1),
          _switch(title: 'Battery reminders', subtitle: 'Low-battery alerts when real telemetry is available', value: battery, onChanged: (v) => setState(() => battery = v)),
        ])),
        const SectionTitle('Delivery preferences'),
        Surface(child: Column(children: [
          _switch(title: 'Quiet delivery', subtitle: 'Hold non-urgent updates during quiet hours', value: quietDelivery, onChanged: (v) => setState(() => quietDelivery = v)),
          const Divider(height: 1),
          const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.shield_outlined, color: KairooColors.teal), title: Text('Important safety notices', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), subtitle: Text('Designed to remain enabled. Safety-related information should not be hidden by digest or quiet-delivery settings.', style: TextStyle(fontSize: 11))),
        ])),
        PrimaryButton(saving ? 'Saving…' : 'Save preferences', onPressed: saving ? null : _save),
      ],
    ]),
  );
}


class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) => ScreenFrame(
        title: 'Little milestones',
        showBack: true,
        subtitle: 'Illustrative sample achievements',
        child: PageBody(children: [
          Surface(color: KairooColors.mint, child: const Row(children: [
            Icon(Icons.emoji_events_outlined, color: KairooColors.evergreen, size: 30),
            SizedBox(width: 12),
            Expanded(child: Text('Celebrate curiosity, not competition. These sample milestones show how progress can be recognised gently.', style: TextStyle(height: 1.4, fontSize: 13))),
          ])),
          const _AchievementTile(icon: Icons.auto_stories_outlined, title: 'Story explorer', detail: 'Listened to 5 stories', date: 'Sample · This week', color: KairooColors.yellow),
          const _AchievementTile(icon: Icons.calculate_outlined, title: 'Number navigator', detail: 'Practised counting in 3 sessions', date: 'Sample · This week', color: KairooColors.mint),
          const _AchievementTile(icon: Icons.question_answer_outlined, title: 'Curious mind', detail: 'Explored 10 new questions', date: 'Sample · Recently', color: Color(0xFFF7E4DC)),
        ]),
      );
}

class _AchievementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final String date;
  final Color color;
  const _AchievementTile({required this.icon, required this.title, required this.detail, required this.date, required this.color});

  @override
  Widget build(BuildContext context) => Surface(child: Row(children: [
    Container(width: 46, height: 46, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: KairooColors.evergreen)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(detail, style: const TextStyle(fontSize: 12)),
      Text(date, style: const TextStyle(color: KairooColors.muted, fontSize: 10)),
    ])),
    const Icon(Icons.check_circle_outline, color: KairooColors.teal),
  ]));
}
