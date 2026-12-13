final class StringUtil {
  StringUtil._();

  /// O conteúdo guarda quebras de linha como o texto literal `\n`.
  static String replaceContent(String content) => content.replaceAll('\\n', '\n');

  /// Valor de `person` para as partes lidas pela direção (as restantes são da congregação).
  static const director = 'DIRECTOR';

  static String getPersonLabel(String person) => switch (person) {
    director => 'Direção',
    'CONGREGATION' => 'Congregação',
    'DIRECTOR_CONGREGATION' => 'Direção e congregação',
    _ => '',
  };
}
