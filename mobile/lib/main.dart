import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/token_storage.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/providers/history_provider.dart';
import 'package:lostfound/providers/items_provider.dart';
import 'package:lostfound/providers/master_data_provider.dart';
import 'package:lostfound/screens/auth/login_screen.dart';
import 'package:lostfound/screens/home_shell.dart';
import 'package:lostfound/services/claim_service.dart';
import 'package:lostfound/services/item_service.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final tokenStorage = TokenStorage();
  final api = ApiClient(tokenStorage);
  final itemService = ItemService(api);
  final claimService = ClaimService(api);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        Provider<ItemService>.value(value: itemService),
        Provider<HistoryProvider>(
          create: (_) => HistoryProvider(itemService, claimService),
          dispose: (_, history) => history.dispose(),
        ),
        Provider<ClaimService>.value(value: claimService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api, tokenStorage)..init(),
        ),
        ChangeNotifierProvider(create: (_) => ItemsProvider(itemService)),
        ChangeNotifierProvider(create: (_) => MasterDataProvider(itemService)),
      ],
      child: const LostFoundApp(),
    ),
  );
}

class LostFoundApp extends StatelessWidget {
  const LostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LostFound',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AuthGate(),
    );
  }
}

/// Memilih layar berdasarkan status login.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthStatus? _previous;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;

    // Saat sesi berakhir, tutup layar yang masih terbuka di atas halaman utama.
    if (_previous == AuthStatus.authenticated &&
        status == AuthStatus.unauthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
      });
    }
    _previous = status;

    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.authenticated:
        return const HomeShell();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
