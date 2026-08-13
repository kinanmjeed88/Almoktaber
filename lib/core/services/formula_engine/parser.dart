import 'ast.dart';
import 'lexer.dart';

class FormulaParser {
  final List<FormulaToken> _tokens;
  int _current = 0;

  FormulaParser(String source)
    : _tokens = const FormulaLexer().tokenize(source);

  FormulaNode parse() {
    if (_check(FormulaTokenType.end)) {
      throw const FormulaSyntaxException('الصيغة فارغة.');
    }
    final expression = _parseExpression();
    _expect(FormulaTokenType.end, 'يوجد محتوى غير متوقع بعد نهاية الصيغة.');
    return expression;
  }

  FormulaNode _parseExpression() {
    var expression = _parseTerm();
    while (_match(FormulaTokenType.plus, FormulaTokenType.minus)) {
      final operator = _previous().type == FormulaTokenType.plus
          ? BinaryOperator.add
          : BinaryOperator.subtract;
      expression = BinaryNode(operator, expression, _parseTerm());
    }
    return expression;
  }

  FormulaNode _parseTerm() {
    var expression = _parseUnary();
    while (_match(FormulaTokenType.multiply, FormulaTokenType.divide)) {
      final operator = _previous().type == FormulaTokenType.multiply
          ? BinaryOperator.multiply
          : BinaryOperator.divide;
      expression = BinaryNode(operator, expression, _parseUnary());
    }
    return expression;
  }

  FormulaNode _parseUnary() {
    if (_match(FormulaTokenType.plus, FormulaTokenType.minus)) {
      final operator = _previous().type == FormulaTokenType.plus
          ? UnaryOperator.plus
          : UnaryOperator.minus;
      return UnaryNode(operator, _parseUnary());
    }
    return _parsePrimary();
  }

  FormulaNode _parsePrimary() {
    if (_match(FormulaTokenType.number)) {
      return NumberNode(_previous().numberValue);
    }

    if (_match(FormulaTokenType.leftParen)) {
      final expression = _parseExpression();
      _expect(FormulaTokenType.rightParen, 'قوس الإغلاق مفقود.');
      return expression;
    }

    if (_match(FormulaTokenType.identifier)) {
      final identifier = _previous().lexeme;
      if (_match(FormulaTokenType.leftParen)) {
        return _parseFunction(identifier);
      }

      final start = _parseCellReference(identifier);
      if (_match(FormulaTokenType.colon)) {
        if (!_match(FormulaTokenType.identifier)) {
          throw _error('مرجع الخلية الثاني في النطاق مفقود.');
        }
        final end = _parseCellReference(_previous().lexeme);
        return RangeNode(start, end);
      }
      return CellReferenceNode(start);
    }

    throw _error('توقعت رقماً أو مرجع خلية أو قوساً.');
  }

  FormulaNode _parseFunction(String name) {
    final normalizedName = name.toUpperCase();
    final function = switch (normalizedName) {
      'SUM' => FormulaFunction.sum,
      'AVERAGE' => FormulaFunction.average,
      _ => throw _error('الدالة غير مدعومة: $name.'),
    };
    final arguments = <FormulaNode>[];
    if (!_check(FormulaTokenType.rightParen)) {
      do {
        arguments.add(_parseExpression());
      } while (_match(FormulaTokenType.comma));
    }
    _expect(FormulaTokenType.rightParen, 'قوس إغلاق الدالة مفقود.');
    return FunctionCallNode(function, arguments);
  }

  CellReference _parseCellReference(String value) {
    final match = RegExp(
      r'^\$?([A-Z]+)\$?([0-9]+)$',
    ).firstMatch(value.toUpperCase());
    if (match == null) {
      throw _error('مرجع خلية غير صالح: $value.');
    }
    final normalized = value.toUpperCase();
    final absoluteColumn = normalized.startsWith('\$');
    final absoluteRow = normalized
        .substring(absoluteColumn ? 1 : 0)
        .contains('\$');
    final column = match.group(1)!;
    final row = int.parse(match.group(2)!);
    if (row <= 0) {
      throw _error('رقم صف الخلية يجب أن يكون أكبر من صفر.');
    }
    return CellReference(
      column: column,
      row: row,
      absoluteColumn: absoluteColumn,
      absoluteRow: absoluteRow,
    );
  }

  bool _match(FormulaTokenType first, [FormulaTokenType? second]) {
    if (_check(first)) {
      _advance();
      return true;
    }
    if (second != null && _check(second)) {
      _advance();
      return true;
    }
    return false;
  }

  bool _check(FormulaTokenType type) => _peek().type == type;

  FormulaToken _advance() {
    if (!_check(FormulaTokenType.end)) _current++;
    return _previous();
  }

  FormulaToken _peek() => _tokens[_current];

  FormulaToken _previous() => _tokens[_current - 1];

  void _expect(FormulaTokenType type, String message) {
    if (_check(type)) {
      _advance();
      return;
    }
    throw _error(message);
  }

  FormulaSyntaxException _error(String message) =>
      FormulaSyntaxException(message, offset: _peek().offset);
}
