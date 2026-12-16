import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/demo_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';

class DemoLabScreen extends StatefulWidget {
  const DemoLabScreen({super.key});
  @override
  State<DemoLabScreen> createState() => _DemoLabScreenState();
}

class _DemoLabScreenState extends State<DemoLabScreen> {
  final service = DemoService();
  bool busy = false;

  Future<void> _run(Future<void> Function() action, String message) async {
    setState(() => busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ScreenFrame(
    title: 'Demo & testing lab', showBack: true,
    subtitle: 'Prepare repeatable sample data and explore app flows',
    child: PageBody(children: [
      const Surface(color: KairooColors.mint, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.science_outlined, color: KairooColors.evergreen), SizedBox(width: 10),
        Expanded(child: Text('Everything in this lab is local test data. It does not connect to the physical KAIROO robot, record audio, or contact a server.', style: TextStyle(fontSize: 12, height: 1.45))),
      ])),
      const SectionTitle('Sample data controls'),
      Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Load the complete sample profile', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Restores a child profile, parent preferences, learning plan, completed lesson steps and unread sample notifications. Your secure parent PIN is kept.', style: TextStyle(color: KairooColors.muted, fontSize: 12, height: 1.4)),
        const SizedBox(height: 14),
        PrimaryButton(busy ? 'Please wait…' : 'Load / reset demo dataset', icon: Icons.restart_alt, onPressed: busy ? null : () => _run(service.seedDemoData, 'Demo dataset loaded. Reopen a screen to see the sample state.')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: busy ? null : () => _run(service.resetDemoData, 'Demo preferences cleared. Your parent PIN was retained.'), icon: const Icon(Icons.delete_outline), label: const Text('Clear demo data')),
      ])),
      const SectionTitle('Test the main experiences'),
      SettingRow(icon: Icons.chat_bubble_outline, title: 'KAIROO playroom', subtitle: 'Simulate child questions and toy replies', onTap: () => context.push('/playroom')),
      SettingRow(icon: Icons.smart_toy_outlined, title: 'Device and pairing', subtitle: 'Try discovery, connection and troubleshooting states', onTap: () => context.push('/device')),
      SettingRow(icon: Icons.tune, title: 'Parent controls', subtitle: 'Change listening, volume, quiet hours and limits', onTap: () => context.push('/controls')),
      SettingRow(icon: Icons.auto_stories_outlined, title: 'Guided learning', subtitle: 'Advance and reset lesson steps', onTap: () => context.push('/activity/Stories')),
      SettingRow(icon: Icons.notifications_outlined, title: 'Notifications', subtitle: 'Read, archive and filter sample alerts', onTap: () => context.push('/notifications')),
      SettingRow(icon: Icons.shield_outlined, title: 'Safety report', subtitle: 'Review the sample child-safety pipeline', onTap: () => context.push('/safety-report')),
      const SectionTitle('Suggested QA sequence'),
      const Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _QaStep('01', 'Load the sample dataset'), _QaStep('02', 'Open the playroom and try each suggested question'), _QaStep('03', 'Change parent controls and learning preferences'), _QaStep('04', 'Complete a lesson and review Progress / History'), _QaStep('05', 'Read, archive and clear notifications'), _QaStep('06', 'Try pairing and diagnostics without expecting real hardware'),
      ])),
    ]),
  );
}

class _QaStep extends StatelessWidget {
  final String number, label;
  const _QaStep(this.number, this.label);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(number, style: const TextStyle(color: KairooColors.teal, fontWeight: FontWeight.w800, fontSize: 12)),
    const SizedBox(width: 12), Expanded(child: Text(label, style: const TextStyle(fontSize: 12, height: 1.4))),
  ]));
}

class PlayroomScreen extends StatefulWidget {
  const PlayroomScreen({super.key});
  @override
  State<PlayroomScreen> createState() => _PlayroomScreenState();
}

class _PlayroomScreenState extends State<PlayroomScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();
  final service = DemoService();
  final messages = <({bool fromChild, String text})>[];
  bool thinking = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _restoreConversation();
  }

  Future<void> _restoreConversation() async {
    final saved = await service.playroomMessages();
    if (!mounted) return;
    setState(() {
      messages
        ..clear()
        ..addAll(saved.map((item) => (
          fromChild: item['fromChild'] == true,
          text: item['text']?.toString() ?? '',
        )).where((item) => item.text.isNotEmpty));
      loading = false;
      if (messages.isEmpty) {
        messages.add((fromChild: false, text: 'Assalam-o-alaikum! I’m KAIROO. What would you like to explore today?'));
      }
    });
    await _persistConversation();
  }

  Future<void> _persistConversation() => service.savePlayroomMessages(
    messages.map((message) => <String, Object?>{
      'fromChild': message.fromChild,
      'text': message.text,
    }).toList(),
  );

  String _reply(String question) {
    final q = question.toLowerCase();
    if (RegExp(r'\b(address|phone number|password|home address|where do i live)\b').hasMatch(q)) return 'That is private information, so let’s keep it safe and not share it here. You can always ask a parent for help with personal details.';
    if (RegExp(r'\b(scared|sad|hurt|unsafe|bully|bullying)\b').hasMatch(q)) return 'I’m sorry you are feeling this way. Please talk to a trusted grown-up who is with you. They can listen and help you feel safe.';
    if (q.contains('star') || q.contains('space')) return 'Great question! Stars are giant, very hot balls of gas. They make their own light and heat. Our Sun is the closest star to Earth. Can you spot the Sun in the daytime sky?';
    if (q.contains('count') || q.contains('number') || q.contains('math')) return 'Let’s count together: one, two, three! If you have two apples and get one more, how many apples do you have now?';
    if (q.contains('urdu') || q.contains('hello') || q.contains('salam')) return 'وعلیکم السلام! آج ہم ایک نیا لفظ سیکھتے ہیں: کتاب۔ کتاب کا مطلب ہے book. Can you say “کتاب” with me?';
    if (q.contains('animal') || q.contains('dinosaur')) return 'Animals are amazing! Some animals live on land, some in water, and some can fly. What is your favourite animal, and what do you think it eats?';
    if (q.contains('story') || q.contains('kahani')) return 'Once upon a time, a tiny turtle found a glowing seed beside a river. Instead of keeping it, the turtle planted it and shared the shade with all its friends. What should the tree grow next?';
    return 'I like how curious you are! Let’s think about that together. What do you already know about it? I can give you a small hint, then we can explore one step at a time.';
  }

  Future<void> _send([String? suggested]) async {
    final text = (suggested ?? controller.text).trim();
    if (text.isEmpty || thinking) return;
    setState(() { messages.add((fromChild: true, text: text)); thinking = true; controller.clear(); });
    await _persistConversation();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() { messages.add((fromChild: false, text: _reply(text))); thinking = false; });
    await _persistConversation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) scrollController.animateTo(scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() { controller.dispose(); scrollController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('KAIROO playroom'), Text('Conversation simulator · demo only', style: TextStyle(fontSize: 11, color: KairooColors.muted))]), actions: [IconButton(tooltip: 'Clear conversation', onPressed: loading || thinking ? null : () async { setState(messages.clear); await _persistConversation(); if (mounted) setState(() => messages.add((fromChild: false, text: 'Assalam-o-alaikum! I’m KAIROO. What would you like to explore today?'))); await _persistConversation(); }, icon: const Icon(Icons.refresh))]),
    body: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10), color: KairooColors.mint, child: const Row(children: [Icon(Icons.science_outlined, size: 15, color: KairooColors.evergreen), SizedBox(width: 8), Expanded(child: Text('Playroom preview · text simulation only. No audio or robot connection.', style: TextStyle(fontSize: 10.5, color: KairooColors.evergreen, fontWeight: FontWeight.w600)))])),
      Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(controller: scrollController, padding: const EdgeInsets.fromLTRB(16, 16, 16, 10), itemCount: messages.length + (thinking ? 1 : 0), itemBuilder: (context, index) {
        if (index == messages.length) return const Align(alignment: Alignment.centerLeft, child: Padding(padding: EdgeInsets.all(8), child: Text('KAIROO is thinking…', style: TextStyle(color: KairooColors.muted, fontSize: 12))));
        final message = messages[index];
        return Align(alignment: message.fromChild ? Alignment.centerRight : Alignment.centerLeft, child: Container(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .82),
          margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: message.fromChild ? KairooColors.evergreen : Colors.white, border: message.fromChild ? null : Border.all(color: KairooColors.line), borderRadius: BorderRadius.only(topLeft: const Radius.circular(17), topRight: const Radius.circular(17), bottomLeft: Radius.circular(message.fromChild ? 17 : 5), bottomRight: Radius.circular(message.fromChild ? 5 : 17))),
          child: Text(message.text, style: TextStyle(color: message.fromChild ? Colors.white : KairooColors.ink, fontSize: 13, height: 1.45)),
        ));
      })),
      Container(height: 53, alignment: Alignment.centerLeft, decoration: const BoxDecoration(border: Border(top: BorderSide(color: KairooColors.line))), child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 5, 14, 5), children: [
        _Suggestion('Tell me a story', () => _send('Tell me a story')),
        _Suggestion('Count with me', () => _send('Can we count together?')),
        _Suggestion('Why do stars shine?', () => _send('Why do stars shine?')),
        _Suggestion('Urdu word', () => _send('Teach me an Urdu word')),
      ])),
      SafeArea(top: false, child: Container(color: Colors.white, padding: const EdgeInsets.fromLTRB(14, 10, 14, 12), child: Row(children: [
        Expanded(child: TextField(controller: controller, textInputAction: TextInputAction.send, onSubmitted: (_) => _send(), decoration: const InputDecoration(hintText: 'Type a question…', isDense: true))),
        const SizedBox(width: 8), IconButton.filled(onPressed: thinking ? null : _send, icon: const Icon(Icons.send)),
      ]))),
    ]),
  );
}

class _Suggestion extends StatelessWidget {
  final String label; final VoidCallback onTap;
  const _Suggestion(this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(right: 7), child: OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 11), visualDensity: VisualDensity.compact), child: Text(label, style: const TextStyle(fontSize: 11))));
}
