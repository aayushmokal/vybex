import 'package:flutter/material.dart';

void main() => runApp(const VybexApp());

const bg = Color(0xFF090B12);
const panel = Color(0xFF151925);
const accent = Color(0xFF9B7BFF);
const mint = Color(0xFF55E6C1);

class VybexApp extends StatelessWidget {
  const VybexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VYBEX',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: accent, surface: panel),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  final pages = const ['Discover', 'Messages', 'Rooms', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selected,
          children: const [
            DiscoverPage(),
            PlaceholderPage(title: 'Messages', subtitle: 'Your conversations will appear here.'),
            PlaceholderPage(title: 'Live rooms', subtitle: 'Voice hangouts are coming next.'),
            PlaceholderPage(title: 'Your profile', subtitle: 'Make your VYBEX profile yours.'),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        indicatorColor: accent.withValues(alpha: .22),
        selectedIndex: selected,
        onDestinationSelected: (value) => setState(() => selected = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.graphic_eq), selectedIcon: Icon(Icons.graphic_eq), label: 'Rooms'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: accent.withValues(alpha: .18), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.bolt_rounded, color: accent, size: 26),
            ),
            const SizedBox(width: 11),
            const Text('VYBEX', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const Spacer(),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          ],
        ),
        const SizedBox(height: 25),
        const Text('Find your vibe.', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text('Meet people. Talk freely. Have fun.', style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF33245F), Color(0xFF182C43)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Icon(Icons.waves_rounded, color: mint), SizedBox(width: 8), Text('YOUR NEXT HANGOUT', style: TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.bold))]),
              SizedBox(height: 12),
              Text('Good vibes start here.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('Explore communities and meet new friends.', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeading(title: 'People to discover', action: 'See all'),
        const SizedBox(height: 13),
        SizedBox(
          height: 116,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              PersonTile(name: 'Aarav', color: Color(0xFF6C8DFF), online: true),
              PersonTile(name: 'Mira', color: Color(0xFFFF8A9A), online: true),
              PersonTile(name: 'Kabir', color: Color(0xFFFFB45E), online: false),
              PersonTile(name: 'Zoya', color: Color(0xFF57CDB5), online: true),
              PersonTile(name: 'Ishaan', color: Color(0xFFB58AFF), online: false),
            ],
          ),
        ),
        const SizedBox(height: 23),
        const SectionHeading(title: 'Trending hangouts', action: 'Explore'),
        const SizedBox(height: 13),
        const RoomCard(title: 'Late Night Talks', subtitle: 'Chill conversations • 24 people', icon: Icons.nightlight_round, color: Color(0xFF7057C8)),
        const SizedBox(height: 10),
        const RoomCard(title: 'Music & Masti', subtitle: 'Songs, fun and new friends • 18 people', icon: Icons.music_note_rounded, color: Color(0xFFB65C83)),
        const SizedBox(height: 10),
        const RoomCard(title: 'Gaming Squad', subtitle: 'Find your team • 12 people', icon: Icons.sports_esports_rounded, color: Color(0xFF398D83)),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  const SectionHeading({super.key, required this.title, required this.action});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const Spacer(),
      Text(action, style: const TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
    ],
  );
}

class PersonTile extends StatelessWidget {
  final String name;
  final Color color;
  final bool online;
  const PersonTile({super.key, required this.name, required this.color, required this.online});

  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    margin: const EdgeInsets.only(right: 13),
    child: Column(
      children: [
        Stack(children: [
          CircleAvatar(radius: 27, backgroundColor: color.withValues(alpha: .2), child: Text(name[0], style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold))),
          if (online) Positioned(right: 0, bottom: 1, child: Container(width: 12, height: 12, decoration: BoxDecoration(color: mint, shape: BoxShape.circle, border: Border.all(color: bg, width: 2)))),
        ]),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class RoomCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  const RoomCard({super.key, required this.title, required this.subtitle, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white.withValues(alpha: .05))),
    child: Row(children: [
      Container(width: 46, height: 46, decoration: BoxDecoration(color: color.withValues(alpha: .2), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ])),
      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white54),
    ]),
  );
}

class PlaceholderPage extends StatelessWidget {
  final String title;
  final String subtitle;
  const PlaceholderPage({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_awesome, color: accent, size: 42),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
      ]),
    ),
  );
}
