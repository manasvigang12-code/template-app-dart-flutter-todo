import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SilentMentorApp());
}

class SilentMentorApp extends StatelessWidget {
  const SilentMentorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Silent Mentor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF38BDF8),
          secondary: Color(0xFF818CF8),
        ),
      ),
      home: const MentorHomeScreen(),
    );
  }
}

class MentorHomeScreen extends StatefulWidget {
  const MentorHomeScreen({super.key});

  @override
  State<MentorHomeScreen> createState() => _MentorHomeScreenState();
}

class _MentorHomeScreenState extends State<MentorHomeScreen> {
  static const platform = MethodChannel('com.silentmentor.app/guardian');
  bool _isFocusActive = false;
  int _focusMinutes = 25;

  Future<void> _callNative(String method, [Map<String, dynamic>? args]) async {
    try {
      await platform.invokeMethod(method, args);
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Setup needed: ${e.message}')),
      );
    }
  }

  void _toggleFocus() {
    setState(() {
      _isFocusActive = !_isFocusActive;
    });
    if (_isFocusActive) {
      _callNative('startFocusSession', {'minutes': _focusMinutes});
    } else {
      _callNative('stopFocusSession');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Silent Mentor'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isFocusActive ? const Color(0xFF38BDF8) : Colors.white12,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  _isFocusActive ? Icons.shield : Icons.shield_outlined,
                  size: 56,
                  color: _isFocusActive ? const Color(0xFF38BDF8) : Colors.grey,
                ),
                const SizedBox(height: 12),
                Text(
                  _isFocusActive ? 'Focus Shield Active' : 'Shield Paused',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  _isFocusActive
                      ? 'Blocking Shorts, Reels & Status feeds'
                      : 'Tap below to lock distractions',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [25, 45, 60].map((mins) {
                    final selected = _focusMinutes == mins;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: ChoiceChip(
                        label: Text('$mins min'),
                        selected: selected,
                        onSelected: _isFocusActive
                            ? null
                            : (_) => setState(() => _focusMinutes = mins),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _toggleFocus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFocusActive
                          ? Colors.redAccent
                          : const Color(0xFF38BDF8),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _isFocusActive ? 'End Focus Session' : 'Start Focus ($_focusMinutes min)',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Required Android Permissions',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white70),
          ),
          const SizedBox(height: 12),
          _permissionTile(
            icon: Icons.accessibility_new,
            title: '1. Accessibility Service',
            subtitle: 'Detects & closes Shorts, Reels, and Status',
            onTap: () => _callNative('openAccessibilitySettings'),
          ),
          _permissionTile(
            icon: Icons.layers,
            title: '2. Display Over Other Apps',
            subtitle: 'Shows the focus warning card',
            onTap: () => _callNative('openOverlaySettings'),
          ),
          _permissionTile(
            icon: Icons.bar_chart,
            title: '3. Usage Access',
            subtitle: 'Tracks distraction time',
            onTap: () => _callNative('openUsageAccessSettings'),
          ),
        ],
      ),
    );
  }

  Widget _permissionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: const Color(0xFF1E293B),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF38BDF8)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
