final class StringUtil {
  StringUtil._();

  /// O conteúdo guarda quebras de linha como o texto literal `\n`.
  static String replaceContent(String content) => content.replaceAll('\\n', '\n');

  static String getPersonLabel(String person) => switch (person) {
        'DIRECTOR' => 'Direção',
        'CONGREGATION' => 'Congregação',
        'DIRECTOR_CONGREGATION' => 'Direção e congregação',
        _ => '',
      };
}
