enum FormulaTokenType {
  number,
  identifier,
  plus,
  minus,
  multiply,
  divide,
  leftParen,
  rightParen,
  comma,
  colon,
  end,
}

class FormulaToken {
  final FormulaTokenType type;
  final String lexeme;
  final int offset;

  const FormulaToken(this.type, this.lexeme, this.offset);

  double get numberValue => double.parse(lexeme);

  @override
  String toString() => '$type($lexeme)';
}

class FormulaLexer {
  const FormulaLexer();

  List<FormulaToken> tokenize(String input) {
    final source = input.trim().startsWith('=')
        ? input.trim().substring(1)
        : input.trim();
    final tokens = <FormulaToken>[];
    var index = 0;

    while (index < source.length) {
      final character = source[index];
      if (_isWhitespace(character)) {
        index++;
        continue;
      }

      if (_isDigit(character) || character == '.') {
        final start = index;
        index = _readNumber(source, index);
        tokens.add(
          FormulaToken(
            FormulaTokenType.number,
            source.substring(start, index),
            start,
          ),
        );
        continue;
      }

      if (_isLetter(character) || character == '\$' || character == '_') {
        final start = index;
        index++;
        while (index < source.length && _isIdentifierCharacter(source[index])) {
          index++;
        }
        tokens.add(
          FormulaToken(
            FormulaTokenType.identifier,
            source.substring(start, index),
            start,
          ),
        );
        continue;
      }

      final tokenType = switch (character) {
        '+' => FormulaTokenType.plus,
        '-' => FormulaTokenType.minus,
        '*' => FormulaTokenType.multiply,
        '/' => FormulaTokenType.divide,
        '(' => FormulaTokenType.leftParen,
        ')' => FormulaTokenType.rightParen,
        ',' => FormulaTokenType.comma,
        ':' => FormulaTokenType.colon,
        _ => null,
      };
      if (tokenType == null) {
        throw FormulaSyntaxException(
          'رمز غير مدعوم في الصيغة عند الموضع ${index + 1}: $character',
          offset: index,
        );
      }
      tokens.add(FormulaToken(tokenType, character, index));
      index++;
    }

    tokens.add(const FormulaToken(FormulaTokenType.end, '', 0));
    return tokens;
  }

  int _readNumber(String source, int start) {
    var index = start;
    var hasDigits = false;
    while (index < source.length && _isDigit(source[index])) {
      hasDigits = true;
      index++;
    }

    if (index < source.length && source[index] == '.') {
      index++;
      while (index < source.length && _isDigit(source[index])) {
        hasDigits = true;
        index++;
      }
    }

    if (!hasDigits) {
      throw FormulaSyntaxException(
        'رقم غير صالح في الصيغة عند الموضع ${start + 1}.',
        offset: start,
      );
    }

    if (index < source.length &&
        (source[index] == 'e' || source[index] == 'E')) {
      index++;
      if (index < source.length &&
          (source[index] == '+' || source[index] == '-')) {
        index++;
      }
      final exponentStart = index;
      while (index < source.length && _isDigit(source[index])) {
        index++;
      }
      if (exponentStart == index) {
        throw FormulaSyntaxException(
          'أس غير مكتمل في الرقم عند الموضع ${start + 1}.',
          offset: start,
        );
      }
    }
    return index;
  }

  bool _isWhitespace(String value) => value.trim().isEmpty;

  bool _isDigit(String value) =>
      value.codeUnitAt(0) >= 48 && value.codeUnitAt(0) <= 57;

  bool _isLetter(String value) {
    final code = value.toUpperCase().codeUnitAt(0);
    return code >= 65 && code <= 90;
  }

  bool _isIdentifierCharacter(String value) =>
      _isLetter(value) || _isDigit(value) || value == '\$' || value == '_';
}

class FormulaSyntaxException implements Exception {
  final String message;
  final int? offset;

  const FormulaSyntaxException(this.message, {this.offset});

  @override
  String toString() => message;
}
