import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ponta a ponta (Android 15+): barras do sistema transparentes, com ícones escuros
  // sobre o fundo branco. Os recuos são tratados por SafeArea, AppBar e NavigationBar.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemBars);

  // Só com o conteúdo no Supabase é preciso esperar pelo cliente antes do primeiro ecrã.
  // Com SQLite (o padrão) inicia-se depois do primeiro quadro, para não atrasar o arranque.
  if (AppEnv.isSupabase) {
    await AppSupabase.init();
  } else {
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(AppSupabase.init().catchError((Object _) {})));
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavTabProvider()),
        ChangeNotifierProvider(create: (_) => SectionProvider()),
      ],
      child: const IecaHinarioApp(),
    ),
  );

  // Respostas aos reportes de erro: só acende um ponto no menu, por isso fica para depois do arranque.
  unawaited(
    Future<void>.delayed(
      const Duration(seconds: 3),
      () => ErrorReportService().refreshUnread(),
    ).catchError((Object _) {}),
  );
}

class IecaHinarioApp extends StatelessWidget {
  const IecaHinarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hinário IECA',
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
    );
  }
}
