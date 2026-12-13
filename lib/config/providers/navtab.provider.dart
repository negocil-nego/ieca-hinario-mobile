import 'package:flutter/foundation.dart';

/// Abas da navegação inferior, pela ordem em que aparecem.
enum NavTab { home, hymn, litany, psalm, invocation }

class NavTabProvider with ChangeNotifier {
  NavTab _tab = NavTab.home;

  NavTab get tab => _tab;
  int get navIndex => _tab.index;

  void select(NavTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void navToHymn() => select(NavTab.hymn);
  void navToLitany() => select(NavTab.litany);
  void navToPsalm() => select(NavTab.psalm);
  void navToInvocation() => select(NavTab.invocation);
}
