import 'package:mobile/_import.dart';

/// Título de uma litania, salmo ou invocação: o que os três têm em comum.
abstract interface class TitledItem<T> {
  int get id;
  String get name;
  int get position;
  Section get section;
  bool get isFavorite;

  /// Cópia com o estado local (favorito, histórico) aplicado.
  T withState(UserItemState state);
}
