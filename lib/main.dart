import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Mantém o splash nativo até a splash animada ter as imagens prontas.
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  if (AppEnv.hasSupabaseCredentials) {
    await Supabase.initialize(url: AppEnv.supabaseUrl, publishableKey: AppEnv.supabaseKey);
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
