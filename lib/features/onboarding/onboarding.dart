import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../core/services/parent_gate_service.dart';
import '../../core/services/demo_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}
class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = const [
    ('Meet KAIROO', 'A friendly, voice-led learning companion designed for curious young minds.', 'assets/robot/kairoo_front_transparent.png'),
    ('A companion for discovery', 'A warm robot experience that invites children to ask, imagine and explore.', 'assets/illustrations/kairoo_learning_scene.png'),
    ('Learning through conversation', 'Stories, science, numbers and languages brought to life through simple questions.', 'assets/illustrations/kairoo_learning_adventures.png'),
    ('Made for family routines', 'Choose learning preferences, quiet hours and daily limits that suit your home.', 'assets/illustrations/kairoo_pairing.png'),
    ('You stay in control', 'Review privacy choices, protect parent settings and shape how KAIROO fits into the day.', 'assets/robot/kairoo_front_back.png'),
  ];
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final page = _pages[index];
    return Scaffold(
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(children: [
          Row(children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(color: KairooColors.evergreen, borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.toys_outlined, color: KairooColors.turquoise, size: 19),
            ),
            const SizedBox(width: 10),
            const Text('KAIROO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2.4, color: KairooColors.evergreen, fontSize: 13)),
            const Spacer(),
            TextButton(onPressed: () => context.go('/signin'), child: const Text('Skip')),
          ]),
          Expanded(child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Column(key: ValueKey(index), mainAxisAlignment: MainAxisAlignment.center, children: [
              Expanded(child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 16, bottom: 22),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: KairooColors.paleMint, borderRadius: BorderRadius.circular(25)),
                child: Image.asset(page.$3, fit: BoxFit.contain),
              )),
              Text(page.$1, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(page.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: KairooColors.muted)),
              ),
              const SizedBox(height: 18),
            ]),
          )),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 22 : 7, height: 7,
            decoration: BoxDecoration(color: i == index ? KairooColors.teal : KairooColors.line, borderRadius: BorderRadius.circular(8)),
          ))),
          const SizedBox(height: 22),
          PrimaryButton(index == 2 ? 'Get started' : 'Continue', onPressed: () {
            if (index == _pages.length - 1) { context.go('/signin'); } else { setState(() => index++); }
          }),
          const SizedBox(height: 10),
          if (index > 0) TextButton(onPressed: () => setState(() => index--), child: const Text('Back')),
        ]),
      )),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}
class _SignInScreenState extends State<SignInScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool create = false, obscure = true;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  void _continue() {
    if (formKey.currentState?.validate() ?? false) {
      context.go('/parent-profile');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Parent account')),
        body: Form(
          key: formKey,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            const SizedBox(height: 18),
            Text(create ? 'Create your account' : 'Welcome back',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text(
                'This is a local demonstration flow. No account is created or verified with a server.'),
            const SizedBox(height: 26),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email address', prefixIcon: Icon(Icons.mail_outline)),
              validator: (value) {
                final candidate = value?.trim() ?? '';
                if (!candidate.contains('@') || !candidate.contains('.')) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: password,
              obscureText: obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => obscure = !obscure),
                ),
              ),
              validator: (value) => (value?.length ?? 0) < 10
                  ? 'Use at least 10 characters.'
                  : null,
            ),
            if (create) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: confirmPassword,
                obscureText: obscure,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (value) => value != password.text
                    ? 'Your passwords do not match.'
                    : null,
              ),
            ],
            const SizedBox(height: 20),
            PrimaryButton(create ? 'Create demo account' : 'Continue',
                onPressed: _continue),
            TextButton(
                onPressed: () => setState(() => create = !create),
                child: Text(create
                    ? 'I already have an account'
                    : 'Create a parent account')),
            TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: const Text('Forgot password?')),
          ]),
        ),
      );
}

class ParentProfileSetupScreen extends StatefulWidget {
  const ParentProfileSetupScreen({super.key});
  @override
  State<ParentProfileSetupScreen> createState() => _ParentProfileSetupScreenState();
}

class _ParentProfileSetupScreenState extends State<ParentProfileSetupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final service = DemoService();
  bool saving = false;

  @override
  void initState() {
    super.initState();
    service.parentProfile().then((value) {
      if (!mounted) return;
      name.text = value['name'] ?? '';
      email.text = value['email'] ?? '';
    });
  }

  @override
  void dispose() { name.dispose(); email.dispose(); super.dispose(); }

  Future<void> _continue() async {
    if (name.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name to continue.')));
      return;
    }
    setState(() => saving = true);
    await service.saveParentProfile(name: name.text.trim(), email: email.text.trim());
    if (mounted) context.go('/parent-gate');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Parent profile')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      Container(width: 58, height: 58, decoration: BoxDecoration(color: KairooColors.mint, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.family_restroom_outlined, color: KairooColors.evergreen, size: 29)),
      const SizedBox(height: 20), Text('A little about you', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8), const Text('Set up the parent profile used by this local demo. Account verification and cloud profile sync are not connected.'),
      const SizedBox(height: 22),
      TextField(controller: name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Parent name', prefixIcon: Icon(Icons.person_outline))),
      const SizedBox(height: 14),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address (optional)', prefixIcon: Icon(Icons.mail_outline))),
      const SizedBox(height: 22), PrimaryButton(saving ? 'Saving profile…' : 'Continue', onPressed: saving ? null : _continue),
      const SizedBox(height: 8), const Text('Your parent profile stays on this device in the demo build.', style: TextStyle(fontSize: 11, color: KairooColors.muted)),
    ]),
  );
}

class ChildSetupScreen extends StatefulWidget {
  final bool isEditing;
  const ChildSetupScreen({super.key, this.isEditing = false});
  @override
  State<ChildSetupScreen> createState() => _ChildSetupScreenState();
}
class _ChildSetupScreenState extends State<ChildSetupScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(text: 'Aisha');
  String age = '5–6 years';
  String language = 'Both';
  bool saving = false;
  bool loadingProfile = false;
  final service = DemoService();

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      loadingProfile = true;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await service.childProfile();
      if (!mounted) return;
      setState(() {
        name.text = profile['nickname'] ?? name.text;
        age = profile['ageBand'] ?? age;
        language = profile['language'] ?? language;
        loadingProfile = false;
      });
    } catch (_) {
      if (mounted) setState(() => loadingProfile = false);
    }
  }

  Future<void> _finishSetup() async {
    if (saving || loadingProfile || !(formKey.currentState?.validate() ?? false)) return;
    setState(() => saving = true);
    try {
      await service.saveChildProfile(nickname: name.text.trim(), ageBand: age, language: language);
      if (mounted) {
        if (widget.isEditing) {
          context.pop();
        } else {
          context.go('/home');
        }
      }
    } catch (_) {
      if (mounted) showDemoNotice(context, 'Child profile could not be saved locally');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.isEditing ? 'Edit child profile' : 'A little about your child')),
        body: Form(
          key: formKey,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            Text('Personalise learning',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text(
                'Use a nickname rather than a full name. These details are saved locally on this device and are not uploaded to a server.'),
            const SizedBox(height: 24),
            TextFormField(
              controller: name,
              maxLength: 20,
              decoration: const InputDecoration(labelText: 'Child nickname'),
              validator: (value) {
                final candidate = value?.trim() ?? '';
                if (candidate.isEmpty) return 'Add a nickname to continue.';
                if (candidate.length < 2) return 'Use at least 2 characters.';
                if (candidate.contains(' ')) return 'Use a nickname, not a full name.';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: age,
              decoration: const InputDecoration(labelText: 'Age band'),
              items: const ['3–4 years', '5–6 years', '7–8 years']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => age = v ?? age),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: language,
              decoration: const InputDecoration(labelText: 'Learning language', helperText: 'Choose Urdu, English, or a mix of both.'),
              items: const ['Urdu', 'English', 'Both']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) => setState(() => language = v ?? language),
            ),
            const SizedBox(height: 28),
            if (loadingProfile) const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
            PrimaryButton(saving ? 'Saving profile…' : widget.isEditing ? 'Save changes' : 'Finish setup', onPressed: saving || loadingProfile ? null : _finishSetup),
          ]),
        ),
      );
}

/// Sets the device-local parent PIN. This is separate from account authentication.
class ParentGateSetupScreen extends StatefulWidget {
  const ParentGateSetupScreen({super.key});
  @override
  State<ParentGateSetupScreen> createState() => _ParentGateSetupScreenState();
}

class _ParentGateSetupScreenState extends State<ParentGateSetupScreen> {
  final pin = TextEditingController();
  final confirm = TextEditingController();
  String? error;
  bool saving = false;
  final gateService = ParentGateService();

  @override
  void dispose() {
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  bool _validPin(String value) =>
      RegExp(r'^\d{4,6}$').hasMatch(value) &&
      value != '1234' &&
      value.split('').toSet().length > 1;

  Future<void> _continue() async {
    if (saving) return;
    if (!_validPin(pin.text)) {
      setState(() => error = 'Choose 4–6 digits. Avoid 1234 or repeated digits.');
      return;
    }
    if (pin.text != confirm.text) {
      setState(() => error = 'Those PINs do not match. Try again.');
      return;
    }
    setState(() { saving = true; error = null; });
    try {
      await gateService.savePin(pin.text);
      if (mounted) context.go('/consent');
    } catch (_) {
      if (mounted) setState(() => error = 'Could not save the PIN securely. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Protect parent settings')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const Icon(Icons.lock_outline, size: 54, color: KairooColors.teal),
          const SizedBox(height: 18),
          Text('A little parent-only space',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text(
              'Set a parent PIN to protect sensitive settings from little hands. Your PIN is stored using the device’s secure storage. It protects app settings locally, not a cloud account.'),
          const SizedBox(height: 22),
          TextField(
            controller: pin,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Create a 4–6 digit PIN'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: confirm,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Confirm PIN'),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error!, style: const TextStyle(color: KairooColors.red)),
          ],
          const SizedBox(height: 18),
          PrimaryButton(saving ? 'Saving securely…' : 'Continue', onPressed: saving ? null : _continue),
          const SizedBox(height: 10),
          const Text('This keeps little hands out of your settings.',
              textAlign: TextAlign.center,
              style: TextStyle(color: KairooColors.muted, fontSize: 12)),
        ]),
      );
}

class ConsentSetupScreen extends StatefulWidget {
  const ConsentSetupScreen({super.key});
  @override
  State<ConsentSetupScreen> createState() => _ConsentSetupScreenState();
}

class _ConsentSetupScreenState extends State<ConsentSetupScreen> {
  final service = DemoService();
  bool smartReplies = false;
  bool summaries = true;
  bool saving = false;

  Future<void> _saveAndContinue() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await service.saveConsent(smartReplies: smartReplies, summaries: summaries);
      if (mounted) context.go('/child-setup');
    } catch (_) {
      if (mounted) showDemoNotice(context, 'Consent preferences could not be saved');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Privacy choices')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Text('You decide what is shared',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text(
              'Kairoo is designed around parent choice. Review each option in plain language. These switches demonstrate the intended consent experience only; no data service is connected.'),
          const SizedBox(height: 18),
          const _ConsentInfo(
            title: 'Basic profile',
            description:
                'A child nickname, age band and language preference personalise the learning experience.',
            detail: 'What: nickname, age band and language. Why: age-appropriate activities.',
            requiredChoice: true,
          ),
          const SizedBox(height: 12),
          _ConsentInfo(
            title: 'Smart replies',
            description:
                'If enabled in a future connected version, the child’s words may be sent as text to an AI service to generate a reply.',
            detail: 'What: text from a request. Why: answer questions and support conversation.',
            value: smartReplies,
            onChanged: (value) => setState(() => smartReplies = value),
          ),
          const SizedBox(height: 12),
          _ConsentInfo(
            title: 'Learning summaries',
            description:
                'A future connected version may share session topics and duration with the parent account. The supplied product plan proposes a 30-day default retention period.',
            detail: 'What: topic and time summaries, not recordings or transcripts. Why: parent progress insights.',
            value: summaries,
            onChanged: (value) => setState(() => summaries = value),
          ),
          const SizedBox(height: 16),
          PrimaryButton(saving ? 'Saving choices…' : 'I agree and continue', onPressed: saving ? null : _saveAndContinue),
          const SizedBox(height: 8),
          const Text(
              'You can continue with smart replies turned off. This demo does not record or transmit child conversations and does not create a legal consent record.',
              style: TextStyle(color: KairooColors.muted, fontSize: 11, height: 1.4)),
        ]),
      );
}

class _ConsentInfo extends StatelessWidget {
  final String title;
  final String description;
  final String detail;
  final bool requiredChoice;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _ConsentInfo({
    required this.title,
    required this.description,
    required this.detail,
    this.requiredChoice = false,
    this.value = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: KairooColors.line),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800))),
            if (requiredChoice)
              const Text('REQUIRED',
                  style: TextStyle(
                      color: KairooColors.teal,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1)),
            if (!requiredChoice)
              Switch(value: value, onChanged: onChanged),
          ]),
          const SizedBox(height: 5),
          Text(description, style: const TextStyle(fontSize: 13, height: 1.4)),
          const SizedBox(height: 9),
          Text(detail,
              style: const TextStyle(
                  color: KairooColors.muted, fontSize: 11, height: 1.4)),
        ]),
      );
}


class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  String? error;
  bool submitted = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Password recovery')),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          Text('Reset your password',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          const Text('Enter the email address associated with your parent account.'),
          const SizedBox(height: 22),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email address'),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error!, style: const TextStyle(color: KairooColors.red)),
          ],
          if (submitted) ...[
            const SizedBox(height: 14),
            const Surface(child: Text('Demo request recorded locally. No reset email was sent because account services are not connected.')),
          ],
          const SizedBox(height: 20),
          PrimaryButton('Continue', onPressed: () {
            final value = email.text.trim();
            if (!value.contains('@') || !value.contains('.')) {
              setState(() { error = 'Enter a valid email address.'; submitted = false; });
              return;
            }
            setState(() { error = null; submitted = true; });
          }),
        ]),
      );
}

/// Replaces the device-local parent PIN after the route's parent gate succeeds.
class ChangeParentPinScreen extends StatefulWidget {
  const ChangeParentPinScreen({super.key});

  @override
  State<ChangeParentPinScreen> createState() => _ChangeParentPinScreenState();
}

class _ChangeParentPinScreenState extends State<ChangeParentPinScreen> {
  final pin = TextEditingController();
  final confirm = TextEditingController();
  final service = ParentGateService();
  bool saving = false;
  String? error;

  @override
  void dispose() {
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  bool _validPin(String value) =>
      RegExp(r'^\d{4,6}$').hasMatch(value) &&
      value != '1234' &&
      value.split('').toSet().length > 1;

  Future<void> _save() async {
    if (saving) return;
    if (!_validPin(pin.text)) {
      setState(() => error = 'Choose 4–6 digits. Avoid 1234 or repeated digits.');
      return;
    }
    if (pin.text != confirm.text) {
      setState(() => error = 'The new PINs do not match.');
      return;
    }
    setState(() { saving = true; error = null; });
    try {
      await service.savePin(pin.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parent PIN updated securely on this device.')),
        );
        context.pop();
      }
    } catch (_) {
      if (mounted) setState(() => error = 'The PIN could not be updated. Please try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Change parent PIN',
    subtitle: 'Device-local security',
    showBack: true,
    child: PageBody(children: [
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Icon(Icons.lock_outline, color: KairooColors.teal, size: 30),
        SizedBox(height: 12),
        Text('Choose a new parent PIN', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        SizedBox(height: 6),
        Text('You have already passed parent verification. Your new PIN replaces the old one and clears any failed-attempt lockout.', style: TextStyle(fontSize: 12, color: KairooColors.muted, height: 1.45)),
      ])),
      TextField(
        controller: pin,
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 6,
        decoration: const InputDecoration(labelText: 'New 4–6 digit PIN'),
      ),
      TextField(
        controller: confirm,
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 6,
        decoration: const InputDecoration(labelText: 'Confirm new PIN'),
      ),
      if (error != null)
        Text(error!, style: const TextStyle(color: KairooColors.red, fontSize: 12)),
      PrimaryButton(saving ? 'Saving securely…' : 'Update parent PIN', onPressed: saving ? null : _save),
    ]),
  );
}
