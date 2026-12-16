import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/parent_gate_service.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

/// Prompts for the locally stored parent PIN before opening sensitive areas.
class ParentGateGuard extends StatefulWidget {
  final Widget child;
  const ParentGateGuard({super.key, required this.child});

  @override
  State<ParentGateGuard> createState() => _ParentGateGuardState();
}

class _ParentGateGuardState extends State<ParentGateGuard> {
  final service = ParentGateService();
  final pin = TextEditingController();
  late final Future<bool> hasPin = service.hasPin();
  bool unlocked = false;
  bool checking = false;
  String? error;
  Timer? lockoutTimer;
  int lockoutSeconds = 0;

  @override
  void dispose() {
    lockoutTimer?.cancel();
    pin.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() {
      checking = true;
      error = null;
    });
    try {
      final valid = await service.verifyPin(pin.text);
      if (!mounted) return;
      if (!valid) {
        final remaining = await service.lockoutRemaining();
        if (!mounted) return;
        if (remaining > Duration.zero) _startLockout(remaining.inSeconds);
      }
      setState(() {
        checking = false;
        unlocked = valid;
        if (!valid && lockoutSeconds == 0) error = 'That PIN did not match. Try again.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        checking = false;
        error = 'Secure storage is unavailable. Please try again.';
      });
    }
  }


  void _startLockout(int seconds) {
    lockoutTimer?.cancel();
    setState(() => lockoutSeconds = seconds);
    lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      setState(() {
        lockoutSeconds = (lockoutSeconds - 1).clamp(0, 60).toInt();
        error = lockoutSeconds > 0
            ? 'Too many attempts. Try again in $lockoutSeconds seconds.'
            : null;
      });
      if (lockoutSeconds == 0) timer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
        future: hasPin,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Parent verification unavailable')),
              body: Center(child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.lock_outline, size: 42, color: KairooColors.muted),
                  const SizedBox(height: 12),
                  const Text('The device secure-storage service could not be reached.'),
                  const SizedBox(height: 16),
                  PrimaryButton('Return home', onPressed: () => context.go('/home')),
                ]),
              )),
            );
          }
          if (snapshot.data != true) {
            return Scaffold(
              appBar: AppBar(title: const Text('Parent access required')),
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.lock_outline, size: 44, color: KairooColors.teal),
                  const SizedBox(height: 14),
                  Text('Set up your parent PIN', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('Create a parent PIN before opening privacy and device controls.', textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  PrimaryButton('Set up PIN', onPressed: () => context.go('/parent-gate')),
                ]),
              ),
            );
          }
          if (unlocked) return widget.child;
          return Scaffold(
            appBar: AppBar(title: const Text('Parent verification')),
            body: ListView(padding: const EdgeInsets.all(24), children: [
              const Icon(Icons.shield_outlined, size: 44, color: KairooColors.teal),
              const SizedBox(height: 14),
              Text('Parent-only area', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text('Enter your parent PIN to continue.'),
              const SizedBox(height: 18),
              TextField(
                controller: pin,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                enabled: !checking && lockoutSeconds == 0,
                decoration: const InputDecoration(labelText: 'Parent PIN'),
                onSubmitted: (_) => _verify(),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: const TextStyle(color: KairooColors.red)),
              ],
              const SizedBox(height: 16),
              PrimaryButton(checking ? 'Checking…' : lockoutSeconds > 0 ? 'Locked · $lockoutSeconds s' : 'Unlock', onPressed: checking || lockoutSeconds > 0 ? null : _verify),
            ]),
          );
        },
      );
}
