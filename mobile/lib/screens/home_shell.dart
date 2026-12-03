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
    setState(() => _index = index);
    if (index == 1) _history.refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DashboardScreen(), HistoryScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
