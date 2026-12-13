import 'package:material_ui/material_ui.dart';
import 'package:mobile/_import.dart';

/// Painel inicial: estrofe aleatória, atalhos e leituras recentes.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeRandomCard(),
          SizedBox(height: 18),
          HomeCategories(),
          SizedBox(height: 26),
          HomeActivity(),
        ],
      ),
    );
  }
}
