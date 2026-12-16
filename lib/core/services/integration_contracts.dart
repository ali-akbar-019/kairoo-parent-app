/// Future integration boundaries for KAIROO hardware and cloud services.
/// The app currently runs with local demo data; these contracts intentionally
/// contain no Bluetooth, network, microphone or account implementation.

class DeviceSnapshot {
  final String deviceId;
  final String displayName;
  final bool connected;
  final int? batteryPercent;
  final String? firmwareVersion;

  const DeviceSnapshot({
    required this.deviceId,
    required this.displayName,
    required this.connected,
    this.batteryPercent,
    this.firmwareVersion,
  });
}

abstract interface class RobotDiscoveryService {
  Stream<List<DeviceSnapshot>> discoverNearby();
  Future<void> stopDiscovery();
}

abstract interface class RobotConnectionService {
  Future<DeviceSnapshot> connect(String deviceId);
  Future<void> disconnect();
  Future<DeviceSnapshot?> currentDevice();
}

abstract interface class RobotCommandService {
  Future<void> setSpeakerVolume(int volume);
  Future<void> setMicrophoneEnabled(bool enabled);
  Future<void> setLedExpression(String expressionId);
  Future<void> requestReconnection();
  Future<void> resetDevice();
}

abstract interface class WifiProvisioningService {
  Future<void> provision({required String ssid, required String password});
}

class AiReply {
  final String text;
  final String? conversationId;
  const AiReply({required this.text, this.conversationId});
}

abstract interface class AiConversationService {
  Future<AiReply> sendChildText({
    required String text,
    required String locale,
    required String ageBand,
  });
}

abstract interface class LearningAnalyticsService {
  Future<List<Map<String, Object?>>> fetchSessionSummaries();
  Future<Map<String, Object?>> fetchWeeklyProgress();
}

abstract interface class ParentAuthenticationService {
  Future<void> signIn({required String email, required String password});
  Future<void> createAccount({required String email, required String password});
  Future<void> signOut();
}

abstract interface class FamilyCloudStorageService {
  Future<void> saveChildProfile(Map<String, Object?> profile);
  Future<void> updateConsent(Map<String, Object?> consentRecord);
  Future<void> requestDataExport();
  Future<void> requestAccountDeletion();
}
