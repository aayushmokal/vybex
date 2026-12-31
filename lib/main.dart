import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://cxrrcrbxwjfevxwhedce.supabase.co';
const supabasePublishableKey = 'sb_publishable_GIkVmymzJyVlfqiWTnSpGA_2R_Bw8lt';
const bg = Color(0xFF090B12);
const panel = Color(0xFF151925);
const accent = Color(0xFF9B7BFF);
const mint = Color(0xFF55E6C1);
final supabase = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  runApp(const VybexApp());
}

class VybexApp extends StatelessWidget {
  const VybexApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'VYBEX',
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: accent, surface: panel), useMaterial3: true),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: supabase.auth.onAuthStateChange,
    builder: (context, snapshot) => supabase.auth.currentSession == null
      ? const AuthScreen() : const HomeScreen(),
  );
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final username = TextEditingController();
  bool login = true, busy = false, hide = true;
  @override
  void dispose() { email.dispose(); password.dispose(); username.dispose(); super.dispose(); }

  void message(String value) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }
  Future<void> submit() async {
    if (email.text.trim().isEmpty || password.text.length < 6 ||
        (!login && username.text.trim().isEmpty)) {
      message('Enter email, password (minimum 6 characters) and username for signup.');
      return;
    }
    setState(() => busy = true);
    try {
      if (login) {
        await supabase.auth.signInWithPassword(email: email.text.trim(), password: password.text);
      } else {
        final result = await supabase.auth.signUp(
          email: email.text.trim(), password: password.text,
          data: {'username': username.text.trim()},
        );
        if (result.session == null) message('Account created. Verify your email, then log in.');
      }
    } on AuthException catch (e) {
      message(e.message);
    } catch (_) {
      message('Could not connect. Check your internet and try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget input(TextEditingController c, String label, IconData icon, {bool secret = false, TextInputType? type}) =>
    TextField(controller: c, keyboardType: type, obscureText: secret && hide,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), filled: true,
        fillColor: panel, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        suffixIcon: secret ? IconButton(icon: Icon(hide ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => hide = !hide)) : null));

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(
    child: SingleChildScrollView(padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.bolt_rounded, color: accent, size: 60),
          const SizedBox(height: 12),
          const Text('VYBEX', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4)),
          const SizedBox(height: 8),
          Text(login ? 'Welcome back. Your people are here.' : 'Create your account and find your vibe.',
            textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
          const SizedBox(height: 30),
          if (!login) ...[input(username, 'Username', Icons.person_outline), const SizedBox(height: 14)],
          input(email, 'Email address', Icons.mail_outline, type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          input(password, 'Password', Icons.lock_outline, secret: true),
          const SizedBox(height: 22),
          SizedBox(height: 52, child: FilledButton(
            onPressed: busy ? null : submit,
            style: FilledButton.styleFrom(backgroundColor: accent),
            child: busy ? const CircularProgressIndicator() : Text(login ? 'Log in' : 'Create account'))),
          TextButton(onPressed: busy ? null : () => setState(() => login = !login),
            child: Text(login ? 'New here? Create an account' : 'Already registered? Log in',
              style: const TextStyle(color: mint))),
        ]),
      ),
    ),
  )));

}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int selected = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: selected, children: [
      const DiscoverPage(),
      const PlaceholderPage(title: 'Messages', subtitle: 'Your conversations will appear here.'),
      const PlaceholderPage(title: 'Live rooms', subtitle: 'Voice hangouts are coming next.'),
      const ProfilePage(),
    ])),
    bottomNavigationBar: NavigationBar(backgroundColor: panel,
      indicatorColor: accent.withValues(alpha: .22), selectedIndex: selected,
      onDestinationSelected: (v) => setState(() => selected = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
        NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chats'),
        NavigationDestination(icon: Icon(Icons.graphic_eq), label: 'Rooms'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
      ]),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final name = user?.userMetadata?['username']?.toString();
    return Center(child: Padding(padding: const EdgeInsets.all(28),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 38, backgroundColor: panel,
          child: Icon(Icons.person, color: accent, size: 40)),
        const SizedBox(height: 16),
        Text(name?.isNotEmpty == true ? name! : 'Your VYBEX profile',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(user?.email ?? '', style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: () => supabase.auth.signOut(),
          icon: const Icon(Icons.logout), label: const Text('Log out')),
      ]),
    ));
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('VYBEX', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
    const SizedBox(height: 25),
    const Text('Find your vibe.', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6),
    const Text('Meet people. Talk freely. Have fun.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 22),
    Container(padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF33245F), Color(0xFF182C43)]),
        borderRadius: BorderRadius.circular(22)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('YOUR NEXT HANGOUT', style: TextStyle(color: mint, fontWeight: FontWeight.bold)),
        SizedBox(height: 12), Text('Good vibes start here.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        SizedBox(height: 5), Text('Explore communities and meet new friends.', style: TextStyle(color: Colors.white70)),
      ])),
    const SizedBox(height: 26),
    const Text('People to discover', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 14),
    const Wrap(spacing: 18, children: [
      PersonTile(name: 'Aarav', color: Color(0xFF6C8DFF)),
      PersonTile(name: 'Mira', color: Color(0xFFFF8A9A)),
      PersonTile(name: 'Kabir', color: Color(0xFFFFB45E)),
      PersonTile(name: 'Zoya', color: Color(0xFF57CDB5)),
    ]),
    const SizedBox(height: 25),
    const Text('Trending hangouts', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const RoomCard(title: 'Late Night Talks', subtitle: 'Chill conversations • Join the vibe'),
    const RoomCard(title: 'Music & Masti', subtitle: 'Songs, fun and new friends'),
    const RoomCard(title: 'Gaming Squad', subtitle: 'Find your team'),
  ]);
}

class PersonTile extends StatelessWidget {
  final String name; final Color color;
  const PersonTile({super.key, required this.name, required this.color});
  @override
  Widget build(BuildContext context) => Column(children: [
    CircleAvatar(radius: 27, backgroundColor: color.withValues(alpha: .2),
      child: Text(name[0], style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold))),
    const SizedBox(height: 6), Text(name, style: const TextStyle(fontSize: 12)),
  ]);
}

class RoomCard extends StatelessWidget {
  final String title, subtitle;
  const RoomCard({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      const Icon(Icons.graphic_eq, color: accent, size: 28), const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ])),
      const Icon(Icons.chevron_right, color: Colors.white54),
    ]),
  );
}

class PlaceholderPage extends StatelessWidget {
  final String title, subtitle;
  const PlaceholderPage({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(30),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.auto_awesome, color: accent, size: 42),
      const SizedBox(height: 16), Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
    ]),
  ));
}
