import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local simulator only. Replace this adapter with a real robot/backend client
/// once KAIROO's Bluetooth protocol and cloud API are available.
class DemoService {
  static const _muteKey = 'demo_muted';
  static const _volumeKey = 'demo_volume';
  static const _limitKey = 'demo_daily_limit';
  static const _listeningKey = 'demo_listening_enabled';
  static const _quietKey = 'demo_quiet_hours';
  static const _quietStartKey = 'demo_quiet_start';
  static const _quietEndKey = 'demo_quiet_end';
  static const _notifyLearningKey = 'notify_learning';
  static const _notifyDeviceKey = 'notify_device';
  static const _notifyBatteryKey = 'notify_battery';
  static const _notifyQuietKey = 'notify_quiet_delivery';
  static const _notifyAchievementsKey = 'notify_achievements';
  static const _notifyDigestKey = 'notify_daily_digest';
  static const _notifyDigestTimeKey = 'notify_digest_time';
  static const _consentSmartRepliesKey = 'consent_smart_replies';
  static const _consentSummariesKey = 'consent_summaries';
  static const _consentVersionKey = 'consent_version';
  static const _consentTimestampKey = 'consent_timestamp';
  static const _childNameKey = 'child_profile_name';
  static const _childAgeKey = 'child_profile_age';
  static const _childLanguageKey = 'child_profile_language';
  static const _deviceNameKey = 'demo_device_name';
  static const _learningTopicsKey = 'learning_plan_topics';
  static const _learningFocusKey = 'learning_plan_focus';
  static const _learningDifficultyKey = 'learning_plan_difficulty';
  static const _learningInterestsKey = 'learning_plan_interests';
  static const _lessonProgressPrefix = 'lesson_progress_';
  static const _notificationReadKey = 'notification_read_ids';
  static const _notificationDismissedKey = 'notification_dismissed_ids';
  static const _playroomTranscriptKey = 'demo_playroom_transcript';
  static const _personaIndexKey = 'demo_persona_index';
  static const _personaScheduleKey = 'demo_persona_schedule';
  static const _learningPausedKey = 'learning_plan_focus_paused';
  static const _parentNameKey = 'parent_profile_name';
  static const _parentEmailKey = 'parent_profile_email';

  static const notificationLearningKey = _notifyLearningKey;
  static const notificationDeviceKey = _notifyDeviceKey;
  static const notificationBatteryKey = _notifyBatteryKey;
  static const notificationQuietKey = _notifyQuietKey;
  static const notificationAchievementsKey = _notifyAchievementsKey;
  static const notificationDigestKey = _notifyDigestKey;

  /// Local-only conversation transcript for the parent-facing playroom simulator.
  /// This is sample text, not a recording or a real AI conversation.
  Future<List<Map<String, Object?>>> playroomTranscript() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_playroomTranscriptKey);
    if (raw == null || raw.isEmpty) return <Map<String, Object?>>[];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((item) => <String, Object?>{
                'fromChild': item['fromChild'] == true,
                'text': item['text']?.toString() ?? '',
              })
          .where((item) => (item['text'] as String).isNotEmpty)
          .toList();
    } on FormatException {
      return <Map<String, Object?>>[];
    } on TypeError {
      return <Map<String, Object?>>[];
    }
  }

  Future<void> savePlayroomTranscript(List<Map<String, Object?>> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final bounded = messages.length > 80 ? messages.sublist(messages.length - 80) : messages;
    await prefs.setString(_playroomTranscriptKey, jsonEncode(bounded));
  }

  Future<void> clearPlayroomTranscript() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_playroomTranscriptKey);
  }


  Future<Map<String, String>> parentProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {'name': prefs.getString(_parentNameKey) ?? '', 'email': prefs.getString(_parentEmailKey) ?? ''};
  }

  Future<void> saveParentProfile({required String name, required String email}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_parentNameKey, name);
    await prefs.setString(_parentEmailKey, email);
  }

  Future<bool> learningFocusPaused() async =>
      (await SharedPreferences.getInstance()).getBool(_learningPausedKey) ?? false;

  Future<void> setLearningFocusPaused(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_learningPausedKey, value);

  Future<int> personaIndex() async =>
      (await SharedPreferences.getInstance()).getInt(_personaIndexKey) ?? 0;

  Future<String> personaSchedule() async =>
      (await SharedPreferences.getInstance()).getString(_personaScheduleKey) ?? 'Any time';

  Future<void> savePersona(int index, String schedule) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_personaIndexKey, index);
    await prefs.setString(_personaScheduleKey, schedule);
  }

  Future<String> deviceName() async =>
      (await SharedPreferences.getInstance()).getString(_deviceNameKey) ?? 'KAIROO';

  Future<void> setDeviceName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deviceNameKey, value.trim());
  }


  Future<List<String>> learningTopics() async =>
      (await SharedPreferences.getInstance()).getStringList(_learningTopicsKey) ??
      <String>['Stories', 'Mathematics'];

  Future<String> learningFocus() async =>
      (await SharedPreferences.getInstance()).getString(_learningFocusKey) ?? 'Counting';

  Future<String> learningDifficulty() async =>
      (await SharedPreferences.getInstance()).getString(_learningDifficultyKey) ?? 'Just right';

  Future<List<String>> learningInterests() async =>
      (await SharedPreferences.getInstance()).getStringList(_learningInterestsKey) ??
      <String>['Animals', 'Space'];

  Future<int> lessonProgress(String lessonTitle) async {
    final key = '$_lessonProgressPrefix${lessonTitle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    return (await SharedPreferences.getInstance()).getInt(key) ?? 0;
  }

  Future<void> saveLessonProgress(String lessonTitle, int completedSteps) async {
    final key = '$_lessonProgressPrefix${lessonTitle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, completedSteps.clamp(0, 4).toInt());
  }

  Future<Map<String, int>> lessonProgressFor(List<String> lessonTitles) async {
    final values = <String, int>{};
    for (final title in lessonTitles) {
      values[title] = await lessonProgress(title);
    }
    return values;
  }

  Future<void> resetLessonProgress(String lessonTitle) async {
    final key = '$_lessonProgressPrefix${lessonTitle.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  Future<void> saveLearningPlan({
    required List<String> topics,
    required String focus,
    required String difficulty,
    required List<String> interests,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_learningTopicsKey, topics);
    await prefs.setString(_learningFocusKey, focus);
    await prefs.setString(_learningDifficultyKey, difficulty);
    await prefs.setStringList(_learningInterestsKey, interests);
  }

  Future<bool> muted() async =>
      (await SharedPreferences.getInstance()).getBool(_muteKey) ?? false;
  Future<int> volume() async =>
      (await SharedPreferences.getInstance()).getInt(_volumeKey) ?? 65;
  Future<int> dailyLimit() async =>
      (await SharedPreferences.getInstance()).getInt(_limitKey) ?? 60;
  Future<bool> listeningEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_listeningKey) ?? true;
  Future<bool> quietHoursEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_quietKey) ?? false;
  Future<String> quietStart() async =>
      (await SharedPreferences.getInstance()).getString(_quietStartKey) ?? '20:00';
  Future<String> quietEnd() async =>
      (await SharedPreferences.getInstance()).getString(_quietEndKey) ?? '07:00';

  Future<bool> notificationPreference(String key, {bool fallback = true}) async =>
      (await SharedPreferences.getInstance()).getBool(key) ?? fallback;

  Future<String> notificationDigestTime() async =>
      (await SharedPreferences.getInstance()).getString(_notifyDigestTimeKey) ?? '18:00';

  Future<void> setNotificationDigestTime(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notifyDigestTimeKey, value);
  }

  Future<void> setMuted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_muteKey, value);
  }

  Future<void> setVolume(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_volumeKey, value);
  }

  Future<void> setDailyLimit(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_limitKey, value);
  }

  Future<void> setListeningEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_listeningKey, value);
  }

  Future<void> setQuietHoursEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_quietKey, value);
  }

  Future<void> setQuietStart(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quietStartKey, value);
  }

  Future<void> setQuietEnd(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quietEndKey, value);
  }

  Future<void> setNotificationPreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<Set<String>> readNotificationIds() async =>
      (await SharedPreferences.getInstance()).getStringList(_notificationReadKey)?.toSet() ?? <String>{};

  Future<Set<String>> dismissedNotificationIds() async =>
      (await SharedPreferences.getInstance()).getStringList(_notificationDismissedKey)?.toSet() ?? <String>{};

  Future<void> markNotificationRead(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_notificationReadKey)?.toSet() ?? <String>{};
    ids.add(id);
    await prefs.setStringList(_notificationReadKey, ids.toList());
  }

  Future<void> markAllNotificationsRead(Iterable<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_notificationReadKey)?.toSet() ?? <String>{};
    saved.addAll(ids);
    await prefs.setStringList(_notificationReadKey, saved.toList());
  }

  Future<void> dismissNotification(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_notificationDismissedKey)?.toSet() ?? <String>{};
    ids.add(id);
    await prefs.setStringList(_notificationDismissedKey, ids.toList());
  }

  Future<void> clearNotifications(Iterable<String> notificationIds) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_notificationDismissedKey)?.toSet() ?? <String>{};
    ids.addAll(notificationIds);
    await prefs.setStringList(_notificationDismissedKey, ids.toList());
  }

  Future<void> resetNotificationInbox() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notificationReadKey);
    await prefs.remove(_notificationDismissedKey);
  }

  Future<void> saveChildProfile({
    required String nickname,
    required String ageBand,
    required String language,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_childNameKey, nickname);
    await prefs.setString(_childAgeKey, ageBand);
    await prefs.setString(_childLanguageKey, language);
  }

  Future<Map<String, String>> childProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nickname': prefs.getString(_childNameKey) ?? 'Aisha',
      'ageBand': prefs.getString(_childAgeKey) ?? '5–6 years',
      'language': prefs.getString(_childLanguageKey) ?? 'Both',
    };
  }

  Future<Map<String, Object?>> consentPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'smartReplies': prefs.getBool(_consentSmartRepliesKey) ?? false,
      'summaries': prefs.getBool(_consentSummariesKey) ?? true,
      'version': prefs.getString(_consentVersionKey) ?? 'Not recorded',
      'updatedAt': prefs.getString(_consentTimestampKey),
    };
  }

  Future<void> updateConsentPreference({
    required bool smartReplies,
    required bool summaries,
  }) => saveConsent(smartReplies: smartReplies, summaries: summaries);

  Future<Map<String, int>> localDataInventory() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    return {
      'profile': keys.where((key) => key.startsWith('child_profile_')).length,
      'preferences': keys.where((key) => key.startsWith('demo_') || key.startsWith('notify_') || key.startsWith('learning_plan_')).length,
      'lessonProgress': keys.where((key) => key.startsWith(_lessonProgressPrefix)).length,
      'notificationState': keys.where((key) => key.startsWith('notification_')).length,
      'playroomTranscript': keys.contains(_playroomTranscriptKey) ? 1 : 0,
      'consentSettings': keys.where((key) => key.startsWith('consent_')).length,
    };
  }

  Future<void> saveConsent({
    required bool smartReplies,
    required bool summaries,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_consentSmartRepliesKey, smartReplies);
    await prefs.setBool(_consentSummariesKey, summaries);
    await prefs.setString(_consentVersionKey, 'kairoo-parent-demo-v1');
    await prefs.setString(
      _consentTimestampKey,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  /// Loads a repeatable, clearly-labelled sample dataset for hands-on QA.
  /// Does not touch the secure parent PIN.
  Future<void> seedDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_childNameKey, 'Aisha');
    await prefs.setString(_childAgeKey, '5–6 years');
    await prefs.setString(_childLanguageKey, 'Both');
    await prefs.setString(_deviceNameKey, 'KAIROO');
    await prefs.setBool(_muteKey, false);
    await prefs.setInt(_volumeKey, 65);
    await prefs.setInt(_limitKey, 60);
    await prefs.setBool(_listeningKey, true);
    await prefs.setBool(_quietKey, true);
    await prefs.setString(_quietStartKey, '20:00');
    await prefs.setString(_quietEndKey, '07:00');
    await prefs.setStringList(_learningTopicsKey, ['Stories', 'Mathematics', 'Science', 'Languages']);
    await prefs.setString(_learningFocusKey, 'Counting');
    await prefs.setString(_learningDifficultyKey, 'Just right');
    await prefs.setBool(_learningPausedKey, false);
    await prefs.setInt(_personaIndexKey, 0);
    await prefs.setString(_personaScheduleKey, 'Any time');
    await prefs.setStringList(_learningInterestsKey, ['Animals', 'Space', 'Dinosaurs']);
    await prefs.setBool(_notifyLearningKey, true);
    await prefs.setBool(_notifyDeviceKey, true);
    await prefs.setBool(_notifyBatteryKey, true);
    await prefs.setBool(_notifyQuietKey, true);
    await prefs.setBool(_notifyAchievementsKey, true);
    await prefs.setBool(_notifyDigestKey, true);
    await prefs.setString(_notifyDigestTimeKey, '18:00');
    await prefs.setBool(_consentSmartRepliesKey, false);
    await prefs.setBool(_consentSummariesKey, true);
    await prefs.setString(_consentVersionKey, 'kairoo-parent-demo-v1');
    await prefs.setString(_consentTimestampKey, DateTime.now().toUtc().toIso8601String());
    await prefs.setStringList(_notificationReadKey, <String>[]);
    await prefs.setStringList(_notificationDismissedKey, <String>[]);
    await prefs.setInt('$_lessonProgressPrefixstories', 4);
    await prefs.setInt('$_lessonProgressPrefixscience', 2);
    await prefs.setInt('$_lessonProgressPrefixmathematics', 3);
    await prefs.setInt('$_lessonProgressPrefixlanguages', 1);
    await prefs.remove(_playroomTranscriptKey);
  }

  /// Removes app demo preferences while retaining the secure parent PIN.
  Future<void> resetDemoData() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith('demo_') || key.startsWith('notify_') ||
          key.startsWith('notification_') || key.startsWith('learning_plan_') ||
          key.startsWith(_lessonProgressPrefix) || key.startsWith('child_profile_') ||
          key.startsWith('consent_') || key == _playroomTranscriptKey || key.startsWith('parent_profile_')) {
        await prefs.remove(key);
      }
    }
  }

  Future<void> clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<void> simulateCommand(String command) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    // No physical robot operation is performed in this demo implementation.
  }
}
