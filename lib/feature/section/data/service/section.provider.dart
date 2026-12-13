import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile/_import.dart';

/// Secção ativa partilhada pela app.
class SectionProvider with ChangeNotifier {
  SectionProvider({SectionService? service}) : _service = service ?? SectionService() {
    unawaited(load());
  }

  final SectionService _service;
  Section? _section;

  Section get section => _section ?? SectionMapper.empty();

  Future<void> load() async {
    final result = await _service.findDefault();
    result.when(
      ok: (section) {
        if (section.id != _section?.id) {
          _section = section;
          notifyListeners();
        }
      },
      error: (_) {},
    );
  }

  Future<void> select(Section section) async {
    await _service.updateDefault(section);
    _section = section;
    notifyListeners();
  }
}
