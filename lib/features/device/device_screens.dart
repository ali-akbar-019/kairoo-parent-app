import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../core/services/demo_service.dart';
import '../../core/services/parent_gate_service.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key});
  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}
class _DeviceScreenState extends State<DeviceScreen> {
  int view = 0;
  final service = DemoService();
  String deviceName = 'KAIROO';

  @override
  void initState() {
    super.initState();
    _loadDeviceName();
  }

  Future<void> _loadDeviceName() async {
    final value = await service.deviceName();
    if (mounted) setState(() => deviceName = value);
  }

  Future<void> _renameDevice() async {
    final controller = TextEditingController(text: deviceName);
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Name your Kairoo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Device name', hintText: 'e.g. Kairoo at home'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            final name = controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(dialogContext, name);
          }, child: const Text('Save name')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !mounted) return;
    await service.setDeviceName(value);
    if (mounted) setState(() => deviceName = value);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Device label saved on this phone.')));
  }
  final views = const [
    ('Front', 'assets/robot/kairoo_front_transparent.png'),
    ('Product', 'assets/robot/kairoo_front_white_background.png'),
    ('Front + back', 'assets/robot/kairoo_front_back.png'),
    ('Six views', 'assets/robot/kairoo_six_views.png'),
    ('Face detail', 'assets/robot/kairoo_face_closeup.png'),
    ('Device states', 'assets/robot/kairoo_device_states.jpg'),
    ('Assembly', 'assets/robot/kairoo_exploded_view.png'),
  ];
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Your device', subtitle: 'KAIROO · local demonstration',
    actions: [IconButton(onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings_outlined))],
    child: PageBody(children: [
      Container(
        padding: const EdgeInsets.fromLTRB(17, 15, 17, 14),
        decoration: BoxDecoration(
          color: KairooColors.paper,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: KairooColors.line),
        ),
        child: Column(children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(deviceName, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Your KAIROO companion', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
            ])),
            IconButton(
              tooltip: 'Rename device',
              onPressed: _renameDevice,
              style: IconButton.styleFrom(backgroundColor: KairooColors.paleMint, foregroundColor: KairooColors.evergreen),
              icon: const Icon(Icons.edit_outlined, size: 19),
            ),
          ]),
          const SizedBox(height: 8),
          Container(
            height: 248,
            width: double.infinity,
            decoration: BoxDecoration(
              color: KairooColors.ivory,
              borderRadius: BorderRadius.circular(17),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              child: Padding(
                key: ValueKey(view),
                padding: const EdgeInsets.all(9),
                child: Image.asset(views[view].$2, fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 13),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: views.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, i) => ChoiceChip(
                label: Text(views[i].$1),
                selected: view == i,
                onSelected: (_) => setState(() => view = i),
                labelStyle: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: view == i ? Colors.white : KairooColors.muted,
                ),
                selectedColor: KairooColors.evergreen,
                backgroundColor: KairooColors.ivory,
                side: BorderSide(color: view == i ? KairooColors.evergreen : KairooColors.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 7),
              ),
            ),
          ),
        ]),
      ),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Row(children: [StatusDot('Not connected', active: false), Spacer(), Text('Illustrative telemetry', style: TextStyle(color: KairooColors.muted, fontSize: 11))]),
        SizedBox(height: 16),
        Row(children: [Icon(Icons.battery_5_bar, color: KairooColors.teal), SizedBox(width: 10), Expanded(child: Text('Battery level', style: TextStyle(fontWeight: FontWeight.w700))), Text('64%', style: TextStyle(fontWeight: FontWeight.w800))]),
        SizedBox(height: 8), LinearProgressIndicator(value: .64, color: KairooColors.teal, backgroundColor: KairooColors.neutral),
        SizedBox(height: 14),
        Row(children: [Icon(Icons.bolt, color: KairooColors.yellow), SizedBox(width: 10), Expanded(child: Text('Charging state', style: TextStyle(fontWeight: FontWeight.w700))), Text('Not reported', style: TextStyle(color: KairooColors.muted, fontSize: 12))]),
        SizedBox(height: 12),
        Row(children: [Icon(Icons.wifi, color: KairooColors.teal), SizedBox(width: 10), Expanded(child: Text('Wi-Fi', style: TextStyle(fontWeight: FontWeight.w700))), Text('Not configured', style: TextStyle(color: KairooColors.muted, fontSize: 12))]),
        SizedBox(height: 12),
        Row(children: [Icon(Icons.memory, color: KairooColors.teal), SizedBox(width: 10), Expanded(child: Text('Firmware', style: TextStyle(fontWeight: FontWeight.w700))), Text('Version not reported', style: TextStyle(color: KairooColors.muted, fontSize: 12))]),
      ])),
      PrimaryButton('Pair a Kairoo', icon: Icons.bluetooth_searching, onPressed: () => context.push('/pairing')),
      SettingRow(icon: Icons.health_and_safety_outlined, title: 'Device diagnostics', subtitle: 'Check setup readiness and troubleshoot connection issues', onTap: () => context.push('/device-diagnostics')),
      const SectionTitle('Device controls'),
      SettingRow(icon: Icons.volume_up_outlined, title: 'Speaker and microphone', subtitle: 'Volume and listening controls', onTap: () => context.push('/controls')),
      SettingRow(icon: Icons.remove_red_eye_outlined, title: 'LED expressions', subtitle: 'Preview available eye expressions', onTap: () => context.push('/expressions')),
      SettingRow(icon: Icons.info_outline, title: 'Device information', subtitle: 'Hardware identifiers and firmware are not available in demo mode', onTap: () => showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
        title: const Text('Device information'),
        content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          _InfoLine(label: 'Product', value: 'KAIROO educational robot'),
          _InfoLine(label: 'Serial number', value: 'Not supplied'),
          _InfoLine(label: 'Firmware', value: 'Not reported'),
          _InfoLine(label: 'Connection', value: 'Not connected'),
          SizedBox(height: 10),
          Text('These details will be populated by the robot service after hardware integration.', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
      ))),
      SettingRow(icon: Icons.refresh, title: 'Reconnect', subtitle: 'Simulate a reconnection attempt', onTap: () => showDemoNotice(context, 'Reconnect')),
      SettingRow(icon: Icons.restart_alt, title: 'Reset device', subtitle: 'Reset is unavailable without robot integration', onTap: () async {
        final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Reset Kairoo?'), content: const Text('This demo cannot reset physical hardware.'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Continue'))]));
        if (ok == true && context.mounted) showDemoNotice(context, 'Reset');
      }),
    ]),
  );
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  const _InfoLine({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(color: KairooColors.muted, fontSize: 12))),
      const SizedBox(width: 12),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
    ]),
  );
}


class DeviceDiagnosticsScreen extends StatefulWidget {
  const DeviceDiagnosticsScreen({super.key});
  @override
  State<DeviceDiagnosticsScreen> createState() => _DeviceDiagnosticsScreenState();
}

class _DeviceDiagnosticsScreenState extends State<DeviceDiagnosticsScreen> {
  bool running = false;
  bool completed = false;
  DateTime? checkedAt;

  Future<void> _runCheck() async {
    setState(() { running = true; completed = false; });
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    setState(() { running = false; completed = true; checkedAt = DateTime.now(); });
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Device diagnostics',
    subtitle: 'Setup readiness · demonstration mode',
    showBack: true,
    child: PageBody(children: [
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.health_and_safety_outlined, color: KairooColors.evergreen)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('KAIROO is not connected', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            SizedBox(height: 3), Text('Hardware checks are unavailable until a robot service is integrated.', style: TextStyle(fontSize: 12, color: KairooColors.muted, height: 1.4)),
          ])),
        ]),
        const SizedBox(height: 16),
        PrimaryButton(running ? 'Checking setup…' : 'Run setup checks', icon: running ? null : Icons.play_arrow_rounded, onPressed: running ? null : _runCheck),
        if (running) ...[const SizedBox(height: 12), const LinearProgressIndicator()],
        if (completed) ...[
          const SizedBox(height: 12),
          const Text('Review complete. No physical hardware tests were performed.', style: TextStyle(fontSize: 12, color: KairooColors.muted)),
          if (checkedAt != null) Text('Reviewed at ${TimeOfDay.fromDateTime(checkedAt!).format(context)}', style: const TextStyle(fontSize: 11, color: KairooColors.muted)),
        ],
      ])),
      const SectionTitle('Connection readiness'),
      _DiagnosticRow(icon: Icons.bluetooth, title: 'Bluetooth permission', status: 'Not checked', detail: 'Android permission flow is not connected.'),
      _DiagnosticRow(icon: Icons.bluetooth_searching, title: 'Nearby KAIROO discovery', status: 'Unavailable', detail: 'No BLE scan is performed in this build.'),
      _DiagnosticRow(icon: Icons.link, title: 'Robot connection', status: 'Not connected', detail: 'No robot handshake or device acknowledgement.'),
      _DiagnosticRow(icon: Icons.wifi, title: 'Home Wi-Fi provisioning', status: 'Not configured', detail: 'Network details from the pairing walkthrough are not sent or saved.'),
      _DiagnosticRow(icon: Icons.battery_4_bar, title: 'Battery and charging', status: 'No telemetry', detail: 'Battery values shown elsewhere are illustrative only.'),
      _DiagnosticRow(icon: Icons.memory, title: 'Firmware and diagnostics', status: 'Not reported', detail: 'Firmware version and hardware logs are not available.'),
      const SectionTitle('Troubleshooting'),
      _TroubleTile(title: 'KAIROO does not appear during setup', steps: const ['Keep the robot powered on and close to your phone.', 'Check that Bluetooth is enabled on the phone.', 'Allow nearby-device permissions when the Android app requests them.', 'Restart the pairing flow after the real BLE service is installed.']),
      _TroubleTile(title: 'Wi-Fi setup does not complete', steps: const ['Confirm the network name and password with the person managing the router.', 'Check whether the robot supports the selected Wi-Fi band.', 'Keep the robot within reliable router range.', 'Retry provisioning after the robot Wi-Fi adapter is integrated.']),
      _TroubleTile(title: 'Robot does not respond or charge', steps: const ['Use the supplied charging adapter and inspect the connector for visible damage.', 'Allow the device time to charge before retrying.', 'Do not open the robot enclosure or attempt an internal repair.', 'Contact the product support team if the issue continues.']),
      Surface(color: KairooColors.ivory, child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline, color: KairooColors.evergreen, size: 19), SizedBox(width: 10),
        Expanded(child: Text('Demo limitation: this page helps parents understand setup steps. It cannot diagnose the physical robot, read battery health, inspect firmware, or repair a connection.', style: TextStyle(fontSize: 12, height: 1.45))),
      ])),
      OutlinedButton.icon(onPressed: () => context.push('/pairing'), icon: const Icon(Icons.bluetooth_searching), label: const Text('Open pairing walkthrough')),
    ]),
  );
}

class _DiagnosticRow extends StatelessWidget {
  final IconData icon;
  final String title, status, detail;
  const _DiagnosticRow({required this.icon, required this.title, required this.status, required this.detail});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Surface(padding: const EdgeInsets.all(13), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: KairooColors.teal, size: 20), const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3), Text(detail, style: const TextStyle(fontSize: 11, color: KairooColors.muted, height: 1.35)),
      ])),
      const SizedBox(width: 8),
      Text(status, textAlign: TextAlign.end, style: const TextStyle(fontSize: 10, color: KairooColors.muted, fontWeight: FontWeight.w700)),
    ])),
  );
}

class _TroubleTile extends StatelessWidget {
  final String title;
  final List<String> steps;
  const _TroubleTile({required this.title, required this.steps});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8), elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: KairooColors.line)),
    child: ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 14), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      children: [for (var i = 0; i < steps.length; i++) Padding(
        padding: const EdgeInsets.only(top: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${i + 1}.', style: const TextStyle(fontSize: 12, color: KairooColors.evergreen, fontWeight: FontWeight.w800)),
          const SizedBox(width: 9), Expanded(child: Text(steps[i], style: const TextStyle(fontSize: 12, height: 1.4))),
        ]),
      )],
    ),
  );
}

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});
  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  final _networkName = TextEditingController();
  final _networkPassword = TextEditingController();
  int stage = 0;
  bool busy = false;
  bool showPassword = false;
  bool scanFailed = false;
  bool connectFailed = false;
  String? errorMessage;

  static const _steps = [
    'Before you begin',
    'Find your Kairoo',
    'Choose your device',
    'Connect to Kairoo',
    'Home Wi-Fi',
    'Setup walkthrough complete',
  ];

  Future<void> _advance() async {
    if (stage == 4 && _networkName.text.trim().isEmpty) {
      setState(() => errorMessage = 'Enter your Wi-Fi network name to continue.');
      return;
    }
    setState(() { busy = true; errorMessage = null; });
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;
    setState(() {
      busy = false;
      if (stage < _steps.length - 1) stage++;
    });
  }

  Future<void> _retryScan() async {
    setState(() { busy = true; scanFailed = false; errorMessage = null; });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() { busy = false; scanFailed = true; });
  }

  @override
  void dispose() {
    _networkName.dispose();
    _networkPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Connect Kairoo',
    showBack: true,
    subtitle: 'Guided setup · demonstration mode',
    child: PageBody(children: [
      Row(children: [
        for (var i = 0; i < _steps.length; i++) ...[
          Expanded(child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 4,
            decoration: BoxDecoration(
              color: i <= stage ? KairooColors.teal : KairooColors.neutral,
              borderRadius: BorderRadius.circular(4),
            ),
          )),
          if (i != _steps.length - 1) const SizedBox(width: 5),
        ],
      ]),
      const SizedBox(height: 8),
      Text('STEP ${stage + 1} OF ${_steps.length}', style: const TextStyle(color: KairooColors.muted, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
      if (stage == 0) ...[
        Image.asset('assets/illustrations/kairoo_pairing.png', height: 220, fit: BoxFit.contain),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('Keep Kairoo nearby and switched on. In a production build, Android will request nearby-device permission before Bluetooth discovery starts.'),
        const Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SettingRow(icon: Icons.bluetooth, title: 'Bluetooth', subtitle: 'Used to discover and connect to your robot.'),
          Divider(),
          SettingRow(icon: Icons.wifi, title: 'Home Wi-Fi', subtitle: 'Used to configure the robot’s internet connection.'),
        ])),
      ] else if (stage == 1) ...[
        const Icon(Icons.bluetooth_searching, size: 54, color: KairooColors.teal),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('The discovery screen is simulated here. This build does not request Bluetooth permission or scan nearby devices.'),
        Surface(child: Column(children: [
          const Row(children: [StatusDot('Demo device available', active: true), Spacer(), Text('Sample', style: TextStyle(color: KairooColors.muted, fontSize: 11))]),
          const SizedBox(height: 12),
          const Row(children: [Icon(Icons.smart_toy_outlined, color: KairooColors.teal, size: 28), SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('KAIROO-DEMO', style: TextStyle(fontWeight: FontWeight.w800)), Text('Illustrative device · not discovered over Bluetooth', style: TextStyle(fontSize: 11, color: KairooColors.muted))]))]),
          if (scanFailed) const Padding(padding: EdgeInsets.only(top: 12), child: Text('No physical devices were scanned. Check that the robot is powered on when using a future hardware-enabled build.', style: TextStyle(color: KairooColors.coral, fontSize: 12))),
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(onPressed: busy ? null : _retryScan, icon: const Icon(Icons.refresh), label: const Text('Run discovery demo again'))),
        ])),
      ] else if (stage == 2) ...[
        const Icon(Icons.devices_other_outlined, size: 52, color: KairooColors.teal),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('Select the sample device to preview the next setup step. This selection is local to the walkthrough.'),
        Surface(child: Row(children: [
          const Icon(Icons.smart_toy_outlined, size: 32, color: KairooColors.teal),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('KAIROO-DEMO', style: TextStyle(fontWeight: FontWeight.w800)), Text('Sample device', style: TextStyle(color: KairooColors.muted, fontSize: 12))])),
          const Icon(Icons.check_circle, color: KairooColors.teal),
        ])),
      ] else if (stage == 3) ...[
        const Icon(Icons.sync, size: 52, color: KairooColors.teal),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('A real connection needs the KAIROO Bluetooth protocol and Android platform integration. This demo only previews the connection state.'),
        Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const StatusDot('Physical robot not connected', active: false),
          const SizedBox(height: 10),
          const Text('Connection result', style: TextStyle(fontWeight: FontWeight.w800)),
          const Text('No hardware command was sent. Continue to preview Wi-Fi setup.', style: TextStyle(color: KairooColors.muted, fontSize: 12)),
          if (connectFailed) const Text('Demo connection attempt was cancelled. You can continue the walkthrough or reset this state.', style: TextStyle(color: KairooColors.coral, fontSize: 12)),
          Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 8, children: [
            TextButton.icon(onPressed: busy ? null : () => setState(() => connectFailed = true), icon: const Icon(Icons.error_outline), label: const Text('Preview failure')),
            TextButton.icon(onPressed: busy ? null : () => setState(() => connectFailed = false), icon: const Icon(Icons.refresh), label: const Text('Reset state')),
          ])),
        ])),
      ] else if (stage == 4) ...[
        const Icon(Icons.wifi, size: 52, color: KairooColors.teal),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('Enter sample network details to preview the form. They are not transmitted, saved, or sent to a robot.'),
        TextField(controller: _networkName, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Wi-Fi network name', prefixIcon: Icon(Icons.wifi))),
        TextField(controller: _networkPassword, obscureText: !showPassword, decoration: InputDecoration(labelText: 'Wi-Fi password (optional in demo)', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => showPassword = !showPassword), icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility)))),
        if (errorMessage != null) Text(errorMessage!, style: const TextStyle(color: KairooColors.coral, fontSize: 12)),
        const Surface(child: Text('Privacy note: the values entered on this screen remain in this screen’s temporary text fields and are discarded when you leave.', style: TextStyle(fontSize: 12, color: KairooColors.muted))),
      ] else ...[
        const Icon(Icons.check_circle_outline, size: 58, color: KairooColors.teal),
        Text(_steps[stage], style: Theme.of(context).textTheme.headlineMedium),
        const Text('You have completed the guided setup preview. No physical Kairoo was paired and no Wi-Fi settings were applied.'),
        const Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          StatusDot('Walkthrough completed', active: true),
          SizedBox(height: 10),
          StatusDot('Robot connection', active: false),
          SizedBox(height: 10),
          StatusDot('Wi-Fi provisioning', active: false),
        ])),
      ],
      if (busy) const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator())),
      PrimaryButton(stage == _steps.length - 1 ? 'Return to device' : stage == 0 ? 'Continue' : 'Continue demo', onPressed: busy ? null : () {
        if (stage == _steps.length - 1) {
          context.go('/device');
        } else {
          _advance();
        }
      }),
      if (stage > 0 && !busy) TextButton(onPressed: () => setState(() { stage--; errorMessage = null; }), child: const Text('Go back')),
      const Text('Demo mode · Bluetooth discovery, robot communication and Wi-Fi provisioning are not connected.', textAlign: TextAlign.center, style: TextStyle(color: KairooColors.muted, fontSize: 10)),
    ]),
  );
}

class ExpressionsScreen extends StatefulWidget {
  const ExpressionsScreen({super.key});
  @override
  State<ExpressionsScreen> createState() => _ExpressionsScreenState();
}
class _ExpressionsScreenState extends State<ExpressionsScreen> {
  int selected = 0;
  final expressions = const [
    ('Happy', 'A warm welcome and cheerful moment.', 'assets/expressions/expression_happy.png'),
    ('Curious', 'Ready to explore a new question.', 'assets/expressions/expression_curious.png'),
    ('Thinking', 'Taking a thoughtful pause.', 'assets/expressions/expression_thinking.png'),
    ('Listening', 'Paying attention to a child’s voice.', 'assets/expressions/expression_listening.png'),
    ('Excited', 'Celebrating a little discovery.', 'assets/expressions/expression_excited.png'),
    ('Sleepy', 'Resting during quiet time.', 'assets/expressions/expression_sleepy.png'),
  ];
  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Expressions', showBack: true, subtitle: 'Explore Kairoo’s LED eye artwork',
    child: PageBody(children: [
      Surface(color: KairooColors.evergreen, child: Column(children: [
        const Text('EXPRESSION PREVIEW', style: TextStyle(color: KairooColors.turquoise, letterSpacing: 1.4, fontSize: 10, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(expressions[selected].$3, height: 165, width: double.infinity, fit: BoxFit.contain)),
        const SizedBox(height: 10), Text(expressions[selected].$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
        Text(expressions[selected].$2, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ])),
      const SectionTitle('Choose an expression'),
      GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, childAspectRatio: 2.4, mainAxisSpacing: 9, crossAxisSpacing: 9,
        children: List.generate(expressions.length, (i) => InkWell(onTap: () => setState(() => selected = i), child: Container(
          padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: selected == i ? KairooColors.mint : Colors.white, border: Border.all(color: selected == i ? KairooColors.teal : KairooColors.line), borderRadius: BorderRadius.circular(13)),
          child: Row(children: [Icon(selected == i ? Icons.radio_button_checked : Icons.circle_outlined, size: 17, color: KairooColors.teal), const SizedBox(width: 8), Text(expressions[i].$1, style: const TextStyle(fontWeight: FontWeight.w700))]),
        ))),
      ),
      PrimaryButton('Apply expression', onPressed: () => showDemoNotice(context, 'Expression selection')),
      const Text('The selection updates this preview only. Physical LED control requires the robot communication service.', style: TextStyle(color: KairooColors.muted, fontSize: 11)),
    ]),
  );
}

class ActivityDetailScreen extends StatefulWidget {
  final String title;
  const ActivityDetailScreen({super.key, required this.title});
  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final service = DemoService();
  int completedSteps = 0;
  bool loading = true;
  bool saving = false;

  static const steps = [
    ('Warm up', 'Start with a familiar example and invite your child to share what they already know.', Icons.waving_hand_outlined),
    ('Explore together', 'Use a short question, story or example to introduce the main idea.', Icons.travel_explore_outlined),
    ('Try it', 'Let your child solve a small challenge with hints only when needed.', Icons.psychology_alt_outlined),
    ('Reflect and celebrate', 'Ask what felt easy or surprising, then recognise the effort made.', Icons.celebration_outlined),
  ];

  String get focusSkill {
    final t = widget.title.toLowerCase();
    if (t.contains('math') || t.contains('number')) return 'Early number sense';
    if (t.contains('story') || t.contains('language') || t.contains('word')) return 'Listening and vocabulary';
    if (t.contains('science') || t.contains('nature')) return 'Curiosity and observation';
    return 'Curiosity and clear thinking';
  }

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final value = await service.lessonProgress(widget.title);
    if (mounted) setState(() { completedSteps = value; loading = false; });
  }

  Future<void> _setProgress(int value) async {
    setState(() { saving = true; completedSteps = value.clamp(0, 4).toInt(); });
    await service.saveLessonProgress(widget.title, completedSteps);
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: widget.title,
    showBack: true,
    subtitle: 'Guided lesson preview · parent view',
    child: PageBody(children: [
      ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/illustrations/kairoo_learning_scene.png', height: 190, width: double.infinity, fit: BoxFit.cover)),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('LESSON AT A GLANCE', style: TextStyle(color: KairooColors.teal, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('A small discovery, one step at a time.', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _InfoLine(label: 'Target skill', value: focusSkill),
        _InfoLine(label: 'Objective', value: 'Explore ${widget.title.toLowerCase()} through questions, practice and reflection.'),
        _InfoLine(label: 'Success rule', value: 'Your child can explain or demonstrate one new idea with an age-appropriate prompt.'),
        _InfoLine(label: 'Suggested time', value: '8–12 minutes · illustrative estimate'),
      ])),
      Row(children: [Expanded(child: Text('Lesson steps', style: Theme.of(context).textTheme.titleMedium)), Text('$completedSteps of 4 complete', style: const TextStyle(color: KairooColors.muted, fontSize: 11, fontWeight: FontWeight.w700))]),
      ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: completedSteps / 4, minHeight: 7, color: KairooColors.teal, backgroundColor: KairooColors.neutral)),
      if (loading) const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()))
      else ...[
        for (var i = 0; i < steps.length; i++)
          Surface(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: i < completedSteps ? KairooColors.mint : KairooColors.neutral, borderRadius: BorderRadius.circular(9)), child: Icon(i < completedSteps ? Icons.check : steps[i].$3, color: KairooColors.evergreen, size: 18)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${i + 1}. ${steps[i].$1}', style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(steps[i].$2, style: const TextStyle(fontSize: 12, color: KairooColors.muted))])),
            if (i < completedSteps) const Icon(Icons.check_circle, color: KairooColors.teal, size: 19),
          ])),
      ],
      Surface(color: KairooColors.mint, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.info_outline, color: KairooColors.evergreen, size: 18), SizedBox(width: 8), Text('Why this lesson?', style: TextStyle(fontWeight: FontWeight.w800, color: KairooColors.evergreen))]),
        const SizedBox(height: 7),
        Text('The sequence moves from a familiar idea to guided exploration, a low-pressure attempt and a short reflection. This gives parents a clear view of the intended learning experience without requiring a screen during play.', style: TextStyle(color: KairooColors.evergreen, fontSize: 12, height: 1.45)),
      ])),
      PrimaryButton(saving ? 'Saving…' : completedSteps == 4 ? 'Reset lesson preview' : 'Mark next step complete', icon: completedSteps == 4 ? Icons.restart_alt : Icons.check, onPressed: loading || saving ? null : () => _setProgress(completedSteps == 4 ? 0 : completedSteps + 1)),
      TextButton.icon(onPressed: () => context.push('/learning-plan'), icon: const Icon(Icons.tune), label: const Text('Review parent learning preferences')),
      const Text('Progress is a local preview on this phone. No child session, AI lesson or robot activity is running.', textAlign: TextAlign.center, style: TextStyle(color: KairooColors.muted, fontSize: 10)),
    ]),
  );
}

class ControlsScreen extends StatefulWidget {
  const ControlsScreen({super.key});
  @override
  State<ControlsScreen> createState() => _ControlsScreenState();
}
class _ControlsScreenState extends State<ControlsScreen> {
  final service = DemoService();
  bool muted = false, listening = true, quiet = false;
  double volume = 65, limit = 60;
  TimeOfDay quietStart = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay quietEnd = const TimeOfDay(hour: 7, minute: 0);
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final m = await service.muted();
    final v = await service.volume();
    final l = await service.dailyLimit();
    final listen = await service.listeningEnabled();
    final q = await service.quietHoursEnabled();
    final start = await service.quietStart();
    final end = await service.quietEnd();
    final startParts = start.split(':');
    final endParts = end.split(':');
    if (mounted) setState(() {
      muted = m; volume = v.toDouble(); limit = l.toDouble(); listening = listen; quiet = q;
      quietStart = TimeOfDay(hour: int.tryParse(startParts.first) ?? 20, minute: int.tryParse(startParts.last) ?? 0);
      quietEnd = TimeOfDay(hour: int.tryParse(endParts.first) ?? 7, minute: int.tryParse(endParts.last) ?? 0);
    });
  }
  Future<void> _pickQuietTime({required bool start}) async {
    final selected = await showTimePicker(context: context, initialTime: start ? quietStart : quietEnd);
    if (selected == null || !mounted) return;
    setState(() { if (start) { quietStart = selected; } else { quietEnd = selected; } });
    final value = '${(selected.hour).toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    if (start) { await service.setQuietStart(value); } else { await service.setQuietEnd(value); }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Parent controls', showBack: true, subtitle: 'Shape a safer, calmer experience',
    child: PageBody(children: [
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Audio and listening', style: Theme.of(context).textTheme.titleMedium),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Microphone enabled'), subtitle: const Text('Local preference only; no hardware permission is changed.'), value: listening, onChanged: (v) async { setState(() => listening = v); await service.setListeningEnabled(v); }),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Mute speaker'), subtitle: const Text('Saved as a local demo preference.'), value: muted, onChanged: (v) async { setState(() => muted = v); await service.setMuted(v); }),
        const Divider(),
        Row(children: [const Expanded(child: Text('Speaker volume')), Text('${volume.round()}%')]),
        Slider(value: volume, min: 0, max: 100, onChanged: (v) => setState(() => volume = v), onChangeEnd: (v) async => service.setVolume(v.round())),
      ])),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Healthy routines', style: Theme.of(context).textTheme.titleMedium),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Quiet hours'), subtitle: const Text('Pause non-essential interactions during this window.'), value: quiet, onChanged: (v) async { setState(() => quiet = v); await service.setQuietHoursEnabled(v); }),
        if (quiet) ...[
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Starts'), trailing: Text(quietStart.format(context)), onTap: () => _pickQuietTime(start: true)),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Ends'), trailing: Text(quietEnd.format(context)), onTap: () => _pickQuietTime(start: false)),
        ],
        const Text('Daily learning limit', style: TextStyle(fontWeight: FontWeight.w700)),
        Slider(value: limit, min: 15, max: 120, divisions: 7, label: '${limit.round()} min', onChanged: (v) => setState(() => limit = v), onChangeEnd: (v) async => service.setDailyLimit(v.round())),
        Text('${limit.round()} minutes per day', style: const TextStyle(color: KairooColors.muted, fontSize: 12)),
      ])),
      const Surface(color: KairooColors.paleMint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.cloud_off_outlined, color: KairooColors.evergreen), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Internet and cloud services', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), SizedBox(height: 3), Text('Not connected in this demo. Network provisioning, cloud processing and account sync will appear here after backend and robot integration.', style: TextStyle(fontSize: 11, height: 1.4, color: KairooColors.muted))])),
      ])),
      SettingRow(icon: Icons.shield_outlined, title: 'Privacy and data', subtitle: 'Understand microphone and information controls', onTap: () => context.push('/privacy')),
      SettingRow(icon: Icons.fact_check_outlined, title: 'Safety activity report', subtitle: 'Review sample parent-facing activity flags', onTap: () => context.push('/safety-report')),
    ]),
  );
}

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final service = DemoService();
  bool smartReplies = false;
  bool summaries = true;
  bool loading = true;
  bool saving = false;
  Map<String, int> inventory = const {};
  String consentUpdated = 'Not recorded';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final values = await service.consentPreferences();
    final counts = await service.localDataInventory();
    if (!mounted) return;
    setState(() {
      smartReplies = values['smartReplies'] as bool;
      summaries = values['summaries'] as bool;
      final updated = values['updatedAt'] as String?;
      consentUpdated = updated == null ? 'Not recorded' : updated;
      inventory = counts;
      loading = false;
    });
  }

  Future<void> _saveConsent({bool? replies, bool? summaryValue}) async {
    final nextReplies = replies ?? smartReplies;
    final nextSummaries = summaryValue ?? summaries;
    setState(() => saving = true);
    try {
      await service.updateConsentPreference(
        smartReplies: nextReplies,
        summaries: nextSummaries,
      );
      if (!mounted) return;
      setState(() {
        smartReplies = nextReplies;
        summaries = nextSummaries;
        consentUpdated = DateTime.now().toUtc().toIso8601String();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Privacy preferences saved on this device')),
      );
    } catch (_) {
      if (mounted) showDemoNotice(context, 'Could not save privacy preferences');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(title: 'Privacy centre', showBack: true,
    child: PageBody(children: [
      Surface(color: KairooColors.mint, child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.shield_outlined, color: KairooColors.evergreen, size: 27), SizedBox(width: 12),
        Expanded(child: Text('Parent-first privacy\nThis build stores demonstration preferences on this device only. It does not record or transmit child conversations, connect to a cloud account, or control the robot microphone.', style: TextStyle(fontWeight: FontWeight.w600, height: 1.45))),
      ])),
      const SectionTitle('Your optional choices'),
      if (loading)
        const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator()))
      else ...[
        Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Smart replies'), subtitle: const Text('Allow child request text to be sent to an AI service in a future connected version.'), value: smartReplies, onChanged: saving ? null : (value) => _saveConsent(replies: value)),
          const Divider(height: 1),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Learning summaries'), subtitle: const Text('Allow learning topics and session duration to appear in a future parent account. No transcripts or recordings.'), value: summaries, onChanged: saving ? null : (value) => _saveConsent(summaryValue: value)),
          if (saving) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text('Last saved: $consentUpdated', style: const TextStyle(color: KairooColors.muted, fontSize: 11)),
          const SizedBox(height: 4),
          const Text('These are local demo preferences, not legal consent or active cloud permissions. You can change them here at any time.', style: TextStyle(color: KairooColors.muted, fontSize: 11, height: 1.4)),
        ])),
      ],
      const SectionTitle('What this demo stores'),
      Surface(child: Column(children: [
        _PrivacyInventoryRow(icon: Icons.child_care_outlined, title: 'Child profile', detail: 'Nickname, age band and language', count: inventory['profile']),
        const Divider(height: 1),
        _PrivacyInventoryRow(icon: Icons.tune, title: 'App preferences', detail: 'Device controls, notifications and learning plan', count: inventory['preferences']),
        const Divider(height: 1),
        _PrivacyInventoryRow(icon: Icons.school_outlined, title: 'Lesson progress', detail: 'Completed steps saved on this device', count: inventory['lessonProgress']),
        const Divider(height: 1),
        _PrivacyInventoryRow(icon: Icons.notifications_outlined, title: 'Notification state', detail: 'Read and archived sample alert IDs', count: inventory['notificationState']),
        const Divider(height: 1),
        _PrivacyInventoryRow(icon: Icons.fact_check_outlined, title: 'Privacy choices', detail: 'Optional settings and their last saved time', count: inventory['consentSettings']),
      ])),
      const SectionTitle('Device and service boundaries'),
      const SettingRow(icon: Icons.mic_none, title: 'Microphone access', subtitle: 'The app preference does not grant Android permission or physically mute KAIROO. A hardware mute control and robot integration are still required.'),
      const SettingRow(icon: Icons.cloud_outlined, title: 'Internet and AI services', subtitle: 'No cloud account, speech recording, AI conversation service or analytics endpoint is connected.'),
      const SettingRow(icon: Icons.history, title: 'Interaction history', subtitle: 'History contains sample entries and locally saved lesson preview progress.'),
      const SettingRow(icon: Icons.verified_user_outlined, title: 'Account security', subtitle: 'Parent sign-in is a local demo. It does not authenticate or protect a server account.'),
      const SectionTitle('Manage your data'),
      SettingRow(icon: Icons.file_download_outlined, title: 'Export family data', subtitle: 'A complete export requires a connected family account', onTap: () => showDemoNotice(context, 'Cloud data export is not available in this demo.')),
      SettingRow(icon: Icons.delete_outline, title: 'Delete local demo data', subtitle: 'Clear the local profile, preferences, lesson progress and parent PIN', onTap: () async {
        final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
          title: const Text('Delete local demo data?'),
          content: const Text('This permanently clears the sample child profile, learning progress, privacy choices, app preferences and local parent PIN from this device. It cannot delete data held by an external service. This demo has no connected cloud account.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Keep data')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete local data')),
          ],
        ));
        if (confirmed == true) {
          await service.clearLocalData();
          await ParentGateService().clearPin();
          if (context.mounted) context.go('/welcome');
        }
      }),
      SettingRow(icon: Icons.lock_outline, title: 'Change parent PIN', subtitle: 'Update the device-local PIN for sensitive settings', onTap: () => context.push('/parent-gate')),
    ]),
  );
}

class _PrivacyInventoryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final int? count;
  const _PrivacyInventoryRow({required this.icon, required this.title, required this.detail, required this.count});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Icon(icon, color: KairooColors.evergreen), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(detail, style: const TextStyle(color: KairooColors.muted, fontSize: 11)),
      ])),
      Text(count == null ? '—' : '$count keys', style: const TextStyle(color: KairooColors.muted, fontSize: 11)),
    ]),
  );
}