import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the parent-only PIN and failed-attempt state in Android secure storage.
/// This is a local safety gate, not a substitute for account authentication.
class ParentGateService {
  static const _pinKey = 'kairoo_parent_gate_pin';
  static const _attemptsKey = 'kairoo_parent_gate_failed_attempts';
  static const _lockUntilKey = 'kairoo_parent_gate_lock_until_ms';
  static const _maxAttempts = 5;
  static const _lockDuration = Duration(seconds: 60);
  static const _storage = FlutterSecureStorage();

  Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
    await _clearFailedAttempts();
  }

  Future<bool> hasPin() async => (await _storage.read(key: _pinKey)) != null;

  Future<Duration> lockoutRemaining() async {
    final raw = await _storage.read(key: _lockUntilKey);
    final until = int.tryParse(raw ?? '');
    if (until == null) return Duration.zero;
    final remaining = DateTime.fromMillisecondsSinceEpoch(until).difference(DateTime.now());
    if (remaining <= Duration.zero) {
      await _clearFailedAttempts();
      return Duration.zero;
    }
    return remaining;
  }

  Future<bool> verifyPin(String candidate) async {
    if (await lockoutRemaining() > Duration.zero) return false;
    final saved = await _storage.read(key: _pinKey);
    if (saved == null || saved != candidate) {
      final raw = await _storage.read(key: _attemptsKey);
      final attempts = (int.tryParse(raw ?? '') ?? 0) + 1;
      if (attempts >= _maxAttempts) {
        final until = DateTime.now().add(_lockDuration).millisecondsSinceEpoch;
        await _storage.write(key: _attemptsKey, value: '0');
        await _storage.write(key: _lockUntilKey, value: '$until');
      } else {
        await _storage.write(key: _attemptsKey, value: '$attempts');
      }
      return false;
    }
    await _clearFailedAttempts();
    return true;
  }

  Future<void> _clearFailedAttempts() async {
    await _storage.delete(key: _attemptsKey);
    await _storage.delete(key: _lockUntilKey);
  }

  Future<void> clearPin() async {
    await _storage.delete(key: _pinKey);
    await _clearFailedAttempts();
  }
}
