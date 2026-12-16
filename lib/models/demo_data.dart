class DemoSession {
  final String day, time, title, duration, category;
  final bool flagged;
  const DemoSession(this.day, this.time, this.title, this.duration, this.category, {this.flagged = false});
}
const demoSessions = <DemoSession>[
  DemoSession('Today', '10:31', 'The clever little mouse', '11 min', 'Stories', flagged: true),
  DemoSession('Today', '08:05', 'Counting to twenty', '6 min', 'Mathematics'),
  DemoSession('Yesterday', '19:40', 'Why do stars shine?', '15 min', 'Science'),
  DemoSession('Yesterday', '16:10', 'Urdu word practice', '9 min', 'Language'),
  DemoSession('Monday', '18:20', 'Shapes around us', '14 min', 'Mathematics'),
];
const weeklyMinutes = [12.0, 18.0, 9.0, 15.0, 20.0, 11.0, 14.0];
