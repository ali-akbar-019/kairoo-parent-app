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
  late Future<Map<String, String>> parent = service.parentProfile();

  @override
  Widget build(BuildContext context) => ScreenFrame(
        title: 'Family profile',
        showBack: true,
        child: PageBody(children: [
          FutureBuilder<Map<String, String>>(future: parent, builder: (context, snapshot) {
            final parentName = snapshot.data?['name'] ?? '';
            return Surface(child: Row(children: [
              const CircleAvatar(radius: 27, backgroundColor: KairooColors.mint, child: Icon(Icons.family_restroom_outlined, color: KairooColors.evergreen, size: 25)),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(parentName.isEmpty ? 'Parent access' : parentName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                const Text('Protected by this device’s parent gate', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
              ])),
              const Icon(Icons.lock_outline, color: KairooColors.muted),
            ]));
          }),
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
          SettingRow(icon: Icons.manage_accounts_outlined, title: 'Parent account', subtitle: 'Account details require a connected authentication service', onTap: () => context.push('/account-settings')), 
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
      SettingRow(icon: Icons.help_outline, title: 'Help and support', subtitle: 'Support content is not connected yet', onTap: () => context.push('/help-support')),
      SettingRow(icon: Icons.info_outline, title: 'About Kairoo', subtitle: 'KAIROO Parent · version 1.0.0 demo', onTap: () => context.push('/about')),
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

class _SkillProgressRow extends StatelessWidget {
  final String label;
  final int level;
  final int maximum;
  const _SkillProgressRow(this.label, this.level, this.maximum);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(children: [Expanded(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))), Expanded(flex: 2, child: Row(children: List.generate(maximum, (index) => Expanded(child: Container(height: 7, margin: const EdgeInsets.only(right: 4), decoration: BoxDecoration(color: index < level ? KairooColors.teal : KairooColors.neutral, borderRadius: BorderRadius.circular(5))))))), Text('$level/$maximum', style: const TextStyle(fontSize: 10, color: KairooColors.muted))]));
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
  bool focusPaused = false;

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
      service.learningFocusPaused(),
    ]);
    if (!mounted) return;
    setState(() {
      selected..clear()..addAll(values[0] as List<String>);
      interests..clear()..addAll(values[1] as List<String>);
      focus = values[2] as String;
      difficulty = values[3] as String;
      focusPaused = values[4] as bool;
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
    await service.setLearningFocusPaused(focusPaused);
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
      const SectionTitle('Today’s lesson preview'),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Expanded(child: Text('Counting 1 to 10', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(6)), child: const Text('SAMPLE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: KairooColors.evergreen)))]),
        const SizedBox(height: 5), const Text('Objective: recognise number order and count familiar objects from 1 to 10.', style: TextStyle(fontSize: 12, height: 1.4, color: KairooColors.muted)),
        const SizedBox(height: 12),
        ...['Warm up · count together','Explore · group familiar objects','Try it · solve a tiny counting challenge','Reflect · explain what changed'].asMap().entries.map((entry) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Container(width: 22, height: 22, alignment: Alignment.center, decoration: BoxDecoration(color: entry.key == 0 ? KairooColors.evergreen : KairooColors.paleMint, borderRadius: BorderRadius.circular(7)), child: Text('${entry.key + 1}', style: TextStyle(color: entry.key == 0 ? Colors.white : KairooColors.evergreen, fontSize: 10, fontWeight: FontWeight.w800))), const SizedBox(width: 9), Expanded(child: Text(entry.value, style: const TextStyle(fontSize: 12)))]))),
        const Divider(height: 18), const Text('Success rule · 3 correct answers in a row', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
      ])),
      const SectionTitle('Why this lesson?'),
      const Surface(child: Text('This sample plan uses an early-years counting skill and familiar everyday examples. In the connected product, age band, region, saved interests and the child’s skill milestones will guide the lesson choice.', style: TextStyle(fontSize: 12, height: 1.45))),
      const SectionTitle('Skill milestones'),
      const Surface(child: Column(children: [
        _SkillProgressRow('Counting', 1, 3), _SkillProgressRow('Listening', 2, 3), _SkillProgressRow('Vocabulary', 1, 3), _SkillProgressRow('Problem solving', 0, 3),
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
        const Divider(height: 20),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: focusPaused, onChanged: (value) => setState(() => focusPaused = value), title: const Text('Pause this focus skill', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), subtitle: const Text('Keep the rest of the learning plan available.', style: TextStyle(fontSize: 11))),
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
  final service = DemoService();
  int selected = 0;
  bool loaded = false;
  String schedule = 'Any time';
  final options = const [
    ('KAIROO','Friendly companion','Warm, playful and encouraging','Cheerful voice',Icons.toys_outlined,Color(0xFFBFE4DC)),
    ('Miss Noor','Gentle teacher','One question at a time','Calm voice',Icons.menu_book_outlined,Color(0xFFF4E3B9)),
    ('Chacha Kahani','Storyteller','Slow, imaginative mini stories','Soft story voice',Icons.auto_stories_outlined,Color(0xFFF4D8CE)),
    ('Captain Zara','Curious explorer','Turns learning into little missions','Bright adventure voice',Icons.explore_outlined,Color(0xFFD7E8D5)),
  ];

  @override
  void initState() {
    super.initState();
    service.personaIndex().then((value) { if (mounted) setState(() { selected = value.clamp(0, options.length - 1).toInt(); loaded = true; }); });
    service.personaSchedule().then((value) { if (mounted) setState(() => schedule = value); });
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'KAIROO personality', showBack: true,
    subtitle: 'Choose the style that guides the conversation',
    child: !loaded ? const Center(child: CircularProgressIndicator()) : PageBody(children: [
      Surface(color: KairooColors.evergreen, child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('SAME SAFETY. DIFFERENT STYLE.', style: TextStyle(color: KairooColors.turquoise, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
        SizedBox(height: 8), Text('A familiar voice can make learning feel welcoming.', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        SizedBox(height: 7), Text('Personas only change voice, tone, eye colour and teaching style. Safety rules, blocked topics and parent-set time limits stay the same.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.45)),
      ])),
      const SectionTitle('Choose a persona'),
      ...List.generate(options.length, (i) {
        final item = options[i];
        return InkWell(borderRadius: BorderRadius.circular(16), onTap: () => setState(() => selected = i), child: Surface(color: selected == i ? KairooColors.mint : Colors.white, child: Row(children: [
          Container(width: 48, height: 48, decoration: BoxDecoration(color: item.$6, borderRadius: BorderRadius.circular(13)), child: Icon(item.$5, color: KairooColors.evergreen, size: 24)),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.$1, style: const TextStyle(fontWeight: FontWeight.w800)), Text(item.$2, style: const TextStyle(fontSize: 12)), Text(item.$3, style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
            const SizedBox(height: 5), Text(item.$4.toUpperCase(), style: const TextStyle(fontSize: 9, letterSpacing: .7, color: KairooColors.teal, fontWeight: FontWeight.w800)),
          ])), if (selected == i) const Icon(Icons.check_circle, color: KairooColors.teal),
        ])));
      }),
      const SectionTitle('Optional schedule'),
      Surface(child: DropdownButtonFormField<String>(value: schedule, decoration: const InputDecoration(labelText: 'Use this persona'), items: const [DropdownMenuItem(value: 'Any time', child: Text('Any time')), DropdownMenuItem(value: 'Morning', child: Text('Morning learning')), DropdownMenuItem(value: 'After school', child: Text('After school')), DropdownMenuItem(value: 'Bedtime', child: Text('Bedtime stories'))], onChanged: (value) { if (value != null) setState(() => schedule = value); })),
      PrimaryButton('Save personality', onPressed: () async {
        await service.savePersona(selected, schedule);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Persona preference saved on this device.')));
      }),
      const Text('Voice playback is a preview placeholder in this build. Actual voice, LED colour and robot commands need the KAIROO runtime integration.', style: TextStyle(color: KairooColors.muted, fontSize: 11, height: 1.4)),
    ]),
  );
}

class SafetyReportScreen extends StatefulWidget {
  const SafetyReportScreen({super.key});
  @override
  State<SafetyReportScreen> createState() => _SafetyReportScreenState();
}

class _SafetyReportScreenState extends State<SafetyReportScreen> {
  bool running = false;
  bool completed = false;
  final layers = const [
    (Icons.filter_alt_outlined, 'Input filter', 'Checks incoming requests against age-appropriate boundaries.', '18 sample checks'),
    (Icons.visibility_off_outlined, 'Personal details masking', 'Helps prevent sharing names, addresses, contact details or other private information.', '6 sample checks'),
    (Icons.support_agent, 'Distress router', 'Encourages a child to pause and speak with a trusted grown-up when they need help.', '3 sample checks'),
    (Icons.rule_outlined, 'Persona and lesson rules', 'Keeps every persona within the same learning and safety policy.', '12 sample checks'),
    (Icons.fact_check_outlined, 'Output filter', 'Reviews generated replies before they are shown or spoken.', '18 sample checks'),
    (Icons.timer_outlined, 'Session limits', 'Respects parent-set daily limits and quiet hours.', '4 sample checks'),
  ];

  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'How KAIROO stays safe', showBack: true,
    subtitle: 'A parent-friendly view of the safety design',
    child: PageBody(children: [
      Surface(color: KairooColors.mint, child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.shield_outlined, color: KairooColors.evergreen, size: 25), SizedBox(width: 11), Expanded(child: Text('This page describes the planned safety layers. The counts and check result below are illustrative demo values, not a live audit of a running AI service.', style: TextStyle(fontSize: 12, height: 1.45))),
      ])),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('LAST SAMPLE SAFETY CHECK', style: TextStyle(fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800, color: KairooColors.muted)),
        const SizedBox(height: 8), Row(crossAxisAlignment: CrossAxisAlignment.end, children: [const Text('12 / 13', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: KairooColors.evergreen)), const SizedBox(width: 9), const Padding(padding: EdgeInsets.only(bottom: 5), child: Text('checks passed · sample', style: TextStyle(fontSize: 11, color: KairooColors.muted)))]),
        const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(4), child: const LinearProgressIndicator(value: 12/13, minHeight: 7, color: KairooColors.teal, backgroundColor: KairooColors.neutral)),
        const SizedBox(height: 8), Text(completed ? 'Demo check finished just now. No live service was contacted.' : 'Last sample check · 16 Dec 2026', style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
      ])),
      const SectionTitle('Safety layers'),
      ...layers.map((item) => Surface(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: KairooColors.paleMint, borderRadius: BorderRadius.circular(11)), child: Icon(item.$1, color: KairooColors.evergreen)),
        const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(item.$3, style: const TextStyle(fontSize: 11, height: 1.4, color: KairooColors.muted)), const SizedBox(height: 5), Text(item.$4, style: const TextStyle(fontSize: 10, color: KairooColors.teal, fontWeight: FontWeight.w700))])),
      ]))),
      const SectionTitle('Review and reporting'),
      const Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Sample check note', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('One sample output-format check needs a clearer parent-facing explanation. The planned fix is to show a simpler explanation before any content is delivered.', style: TextStyle(fontSize: 12, height: 1.45)),
        Divider(height: 22), Text('Privacy by design', style: TextStyle(fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('This report never displays a child’s raw message, audio or transcript. Real incident review requires a consented and secured backend workflow.', style: TextStyle(fontSize: 12, height: 1.45)),
      ])),
      OutlinedButton.icon(onPressed: () => showDemoNotice(context, 'Safety feedback form'), icon: const Icon(Icons.flag_outlined), label: const Text('Report a bad answer')),
      PrimaryButton(running ? 'Running sample checks…' : 'Run demo safety check', onPressed: running ? null : () async {
        setState(() => running = true);
        await Future<void>.delayed(const Duration(milliseconds: 700));
        if (mounted) setState(() { running = false; completed = true; });
      }),
    ]),
  );
}

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Parent account', showBack: true,
    subtitle: 'Local demo account and access settings',
    child: PageBody(children: [
      const Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.info_outline, color: KairooColors.evergreen), SizedBox(width: 10), Expanded(child: Text('This app currently uses a local demonstration sign-in. No email, password or account record is sent to a server.', style: TextStyle(fontSize: 12, height: 1.4)))])),
      const SectionTitle('Sign-in details'),
      const SettingRow(icon: Icons.mail_outline, title: 'Email address', subtitle: 'Used only to validate the local demo form'),
      const SettingRow(icon: Icons.lock_outline, title: 'Password', subtitle: 'Not stored or verified by a remote account service'),
      const SectionTitle('Parent access'),
      SettingRow(icon: Icons.lock_outline, title: 'Change parent PIN', subtitle: 'Update the secure code on this device', onTap: () => context.push('/change-parent-pin')),
      SettingRow(icon: Icons.child_care_outlined, title: 'Child profile', subtitle: 'Edit nickname, age band and language', onTap: () => context.push('/child-edit')),
      const SectionTitle('Session'),
      SettingRow(icon: Icons.logout, title: 'Sign out', subtitle: 'Return to the local sign-in screen', onTap: () async {
        final leave = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Sign out of this demo?'), content: const Text('You will return to the sign-in screen. Locally saved preferences and the parent PIN will remain on this device.'), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Sign out'))]));
        if (leave == true && context.mounted) context.go('/signin');
      }),
    ]),
  );
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Help and support', showBack: true,
    subtitle: 'Guidance for the KAIROO parent app',
    child: PageBody(children: [
      Surface(color: KairooColors.evergreen, child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('NEED A HAND?', style: TextStyle(color: KairooColors.turquoise, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)), SizedBox(height: 8), Text('Start with these quick answers.', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)), SizedBox(height: 6), Text('Support email and live help are not configured in this demo build.', style: TextStyle(color: Colors.white70, fontSize: 12))])),
      const SectionTitle('Common questions'),
      const _HelpFaq('How do I pair KAIROO?', 'Open the Device tab and choose Set up KAIROO. The current flow is a guided simulation; it does not scan for nearby hardware.'),
      const _HelpFaq('Why does the app show sample activity?', 'The robot and cloud services are not connected yet. Sample sessions and telemetry are labelled so they are not mistaken for real child activity.'),
      const _HelpFaq('Can I control listening?', 'Parent Controls lets you review the intended listening preference. Actual microphone permissions and a hardware mute require Android and robot integrations.'),
      const _HelpFaq('Where is child data stored?', 'This demo stores selected profile and app preferences locally on this phone. It does not upload child audio or conversation transcripts to a server.'),
      const _HelpFaq('How do I reset the demo?', 'Open Settings, choose Demo & testing lab, then select Clear demo data. The secure parent PIN is retained.'),
      const SectionTitle('Useful pages'),
      SettingRow(icon: Icons.shield_outlined, title: 'Privacy centre', subtitle: 'Review local data and privacy boundaries', onTap: () => context.push('/privacy')),
      SettingRow(icon: Icons.smart_toy_outlined, title: 'Device diagnostics', subtitle: 'Review setup readiness and troubleshooting', onTap: () => context.push('/device-diagnostics')),
      SettingRow(icon: Icons.science_outlined, title: 'Demo & testing lab', subtitle: 'Restore sample data and explore test flows', onTap: () => context.push('/demo-lab')),
    ]),
  );
}

class _HelpFaq extends StatelessWidget {
  final String question, answer;
  const _HelpFaq(this.question, this.answer);
  @override
  Widget build(BuildContext context) => Surface(padding: EdgeInsets.zero, child: ExpansionTile(title: Text(question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [Text(answer, style: const TextStyle(fontSize: 12, height: 1.45, color: KairooColors.muted))]));
}

class AboutKairooScreen extends StatelessWidget {
  const AboutKairooScreen({super.key});
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'About KAIROO', showBack: true,
    child: PageBody(children: [
      Surface(color: KairooColors.evergreen, child: Column(children: [
        Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(19)), child: const Icon(Icons.toys_outlined, size: 34, color: KairooColors.turquoise)),
        const SizedBox(height: 13), const Text('KAIROO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 21)),
        const SizedBox(height: 5), const Text('Play, learn and grow together.', style: TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
      const SectionTitle('Application'),
      const SettingRow(icon: Icons.phone_android_outlined, title: 'KAIROO Parent', subtitle: 'Version 1.0.0 · local demo build'),
      const SettingRow(icon: Icons.school_outlined, title: 'Product purpose', subtitle: 'A parent companion for a screen-free, voice-led educational robot.'),
      const SectionTitle('Build status'),
      const Surface(child: Text('This package includes the parent-facing app flows and local demonstration data. Real robot Bluetooth, Wi-Fi provisioning, voice/AI, cloud accounts, push notifications and production safety services still need to be integrated and tested.', style: TextStyle(fontSize: 12, height: 1.5))),
      SettingRow(icon: Icons.help_outline, title: 'Help and support', subtitle: 'Read setup and troubleshooting guidance', onTap: () => context.push('/help-support')),
      SettingRow(icon: Icons.privacy_tip_outlined, title: 'Privacy centre', subtitle: 'Review what this demo stores locally', onTap: () => context.push('/privacy')),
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
