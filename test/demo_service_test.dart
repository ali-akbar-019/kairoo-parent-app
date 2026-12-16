import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kairoo_parent/core/services/demo_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('demo lab loads a repeatable sample dataset and resets it', () async {
    final service = DemoService();
    await service.savePlayroomMessages([{'fromChild': true, 'text': 'old transcript'}]);
    await service.seedDemoData();

    expect(await service.playroomMessages(), isEmpty);
    expect(await service.childProfile(), {'nickname': 'Aisha', 'ageBand': '5–6 years', 'language': 'Both'});
    expect(await service.deviceName(), 'KAIROO');
    expect(await service.volume(), 65);
    expect(await service.dailyLimit(), 60);
    expect(await service.learningTopics(), containsAll(['Stories', 'Mathematics', 'Science', 'Languages']));
    expect(await service.lessonProgress('Stories'), 4);
    expect(await service.lessonProgress('Science'), 2);
    expect(await service.readNotificationIds(), isEmpty);
    expect(await service.notificationPreference(DemoService.notificationLearningKey), isTrue);

    await service.resetDemoData();
    expect((await service.childProfile())['nickname'], 'Aisha'); // documented fallback sample
    expect(await service.lessonProgress('Stories'), 0);
    expect(await service.readNotificationIds(), isEmpty);
  });


  test('playroom transcript persists locally, is bounded, and clears with demo data', () async {
    final service = DemoService();
    await service.savePlayroomMessages([
      {'fromChild': false, 'text': 'Hello from KAIROO'},
      {'fromChild': true, 'text': 'Why do stars shine?'},
    ]);

    expect(await service.playroomMessages(), [
      {'fromChild': false, 'text': 'Hello from KAIROO'},
      {'fromChild': true, 'text': 'Why do stars shine?'},
    ]);

    await service.savePlayroomMessages(List.generate(85, (index) => {
      'fromChild': true,
      'text': 'Message $index',
    }));
    final bounded = await service.playroomMessages();
    expect(bounded, hasLength(80));
    expect(bounded.first['text'], 'Message 5');
    expect(bounded.last['text'], 'Message 84');

    await service.resetDemoData();
    expect(await service.playroomMessages(), isEmpty);
  });

  test('demo preferences persist through the local preferences adapter', () async {
    final service = DemoService();

    await service.setDeviceName('Kairoo at home');
    await service.setMuted(true);
    await service.setVolume(42);
    await service.setDailyLimit(75);
    await service.setListeningEnabled(false);
    await service.setQuietHoursEnabled(true);
    await service.setQuietStart('21:30');
    await service.setQuietEnd('06:45');
    await service.setNotificationPreference(DemoService.notificationLearningKey, false);

    expect(await service.deviceName(), 'Kairoo at home');
    expect(await service.muted(), isTrue);
    expect(await service.volume(), 42);
    expect(await service.dailyLimit(), 75);
    expect(await service.listeningEnabled(), isFalse);
    expect(await service.quietHoursEnabled(), isTrue);
    expect(await service.quietStart(), '21:30');
    expect(await service.quietEnd(), '06:45');
    expect(await service.notificationPreference(DemoService.notificationLearningKey), isFalse);

    expect(await service.readNotificationIds(), isEmpty);
    await service.markNotificationRead('learning-summary-01');
    expect(await service.readNotificationIds(), contains('learning-summary-01'));
    await service.markAllNotificationsRead(['battery-reminder-01', 'connection-unavailable-01']);
    expect(await service.readNotificationIds(), containsAll(['learning-summary-01', 'battery-reminder-01', 'connection-unavailable-01']));
    await service.dismissNotification('learning-summary-01');
    expect(await service.dismissedNotificationIds(), contains('learning-summary-01'));
    await service.clearNotifications(['learning-summary-01', 'battery-reminder-01', 'connection-unavailable-01', 'lesson-milestone-01', 'quiet-hours-01']);
    expect(await service.dismissedNotificationIds(), containsAll(['learning-summary-01', 'battery-reminder-01', 'connection-unavailable-01', 'lesson-milestone-01', 'quiet-hours-01']));
    await service.resetNotificationInbox();
    expect(await service.readNotificationIds(), isEmpty);
    expect(await service.dismissedNotificationIds(), isEmpty);
    await service.setNotificationPreference(DemoService.notificationAchievementsKey, false);
    await service.setNotificationPreference(DemoService.notificationDigestKey, true);
    await service.setNotificationDigestTime('20:00');
    expect(await service.notificationPreference(DemoService.notificationAchievementsKey), isFalse);
    expect(await service.notificationPreference(DemoService.notificationDigestKey), isTrue);
    expect(await service.notificationDigestTime(), '20:00');

    await service.saveChildProfile(nickname: 'Mina', ageBand: '5–6 years', language: 'Urdu');
    final child = await service.childProfile();
    expect(child['nickname'], 'Mina');
    expect(child['ageBand'], '5–6 years');
    expect(child['language'], 'Urdu');

    await service.saveConsent(smartReplies: false, summaries: true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('consent_smart_replies'), isFalse);
    expect(prefs.getBool('consent_summaries'), isTrue);
    expect(prefs.getString('consent_version'), 'kairoo-parent-demo-v1');
    expect(prefs.getString('consent_timestamp'), isNotNull);
    final consent = await service.consentPreferences();
    expect(consent['smartReplies'], isFalse);
    expect(consent['summaries'], isTrue);
    expect(consent['version'], 'kairoo-parent-demo-v1');
    expect(consent['updatedAt'], isNotNull);

    final inventory = await service.localDataInventory();
    expect(inventory['profile'], 0);
    expect(inventory['notificationState'], 0);
    expect(inventory['consentSettings'], 4);
    await service.saveChildProfile(nickname: 'Mina', ageBand: '5–6 years', language: 'Urdu');
    expect((await service.localDataInventory())['profile'], 3);

    await service.saveLearningPlan(topics: ['Science', 'Languages'], focus: 'Vocabulary', difficulty: 'Easier', interests: ['Animals', 'Music']);
    expect(await service.learningTopics(), ['Science', 'Languages']);
    expect(await service.learningFocus(), 'Vocabulary');
    expect(await service.learningDifficulty(), 'Easier');
    expect(await service.learningInterests(), ['Animals', 'Music']);

    expect(await service.lessonProgress('Story Time'), 0);
    await service.saveLessonProgress('Story Time', 3);
    expect(await service.lessonProgress('Story Time'), 3);
    final lessonSnapshot = await service.lessonProgressFor(['Story Time', 'Counting']);
    expect(lessonSnapshot, {'Story Time': 3, 'Counting': 0});
    await service.resetLessonProgress('Story Time');
    expect(await service.lessonProgress('Story Time'), 0);

    await service.markNotificationRead('learning-summary-01');
    await service.dismissNotification('battery-reminder-01');
    await service.clearLocalData();
    expect(await service.readNotificationIds(), isEmpty);
    expect(await service.dismissedNotificationIds(), isEmpty);
  });
}
