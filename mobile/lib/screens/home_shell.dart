import 'package:flutter/material.dart';
import 'package:lostfound/providers/history_provider.dart';
import 'package:lostfound/screens/dashboard/dashboard_screen.dart';
import 'package:lostfound/screens/history/history_screen.dart';
import 'package:lostfound/screens/profile/profile_screen.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late final HistoryProvider _history;

  @override
  void initState() {
    super.initState();
    _history = context.read<HistoryProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _history.refreshAll());
  }

  @override
  void dispose() {
    // Kosongkan riwayat saat keluar agar tidak terlihat oleh akun berikutnya.
    _history.reset();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;

    setState(() => _index = index);
    if (index == 1) _history.refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _FadeIndexedStack(
        index: _index,
        children: const [
          DashboardScreen(),
          HistoryScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Seperti IndexedStack, tetapi perpindahan tab berupa fade dan geser halus.
/// Semua tab tetap hidup sehingga posisi gulir dan datanya tidak hilang.
class _FadeIndexedStack extends StatelessWidget {
  const _FadeIndexedStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          ExcludeSemantics(
            excluding: i != index,
            child: IgnorePointer(
              ignoring: i != index,
              child: AnimatedOpacity(
                opacity: i == index ? 1 : 0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: i == index ? Offset.zero : const Offset(0, 0.015),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: TickerMode(enabled: i == index, child: children[i]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
