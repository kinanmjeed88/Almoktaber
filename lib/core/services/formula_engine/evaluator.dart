import 'ast.dart';
import 'parser.dart';

class FormulaEngine {
  final Map<String, Object?> cells;

  const FormulaEngine({this.cells = const {}});

  double evaluate(String formula, {String? currentCell}) {
    return FormulaEvaluator(
      cells,
    ).evaluateFormula(formula, currentCell: currentCell);
  }

  double evaluateCell(String cellKey) {
    return FormulaEvaluator(cells).evaluateCell(cellKey);
  }
}

class FormulaEvaluator {
  final Map<String, Object?> cells;
  final Map<String, double> _cache = {};
  final Set<String> _evaluating = {};

  FormulaEvaluator([Map<String, Object?>? cells]) : cells = cells ?? const {};

  double evaluateFormula(String formula, {String? currentCell}) {
    final node = FormulaParser(formula).parse();
    return evaluateNode(node, currentCell: currentCell);
  }

  double evaluateCell(String cellKey) {
    final normalizedKey = _normalizeCellKey(cellKey);
    return _evaluateCell(normalizedKey);
  }

  double evaluateNode(FormulaNode node, {String? currentCell}) {
    switch (node) {
      case NumberNode(:final value):
        return value;
      case UnaryNode(:final operator, :final operand):
        final value = evaluateNode(operand, currentCell: currentCell);
        return operator == UnaryOperator.minus ? -value : value;
      case BinaryNode(:final operator, :final left, :final right):
        final leftValue = evaluateNode(left, currentCell: currentCell);
        final rightValue = evaluateNode(right, currentCell: currentCell);
        return switch (operator) {
          BinaryOperator.add => leftValue + rightValue,
          BinaryOperator.subtract => leftValue - rightValue,
          BinaryOperator.multiply => leftValue * rightValue,
          BinaryOperator.divide => _divide(leftValue, rightValue),
        };
      case CellReferenceNode(:final reference):
        return _evaluateReference(reference, currentCell);
      case RangeNode():
        throw const FormulaEvaluationException(
          'لا يمكن استخدام النطاق خارج دالة SUM أو AVERAGE.',
        );
      case FunctionCallNode(:final function, :final arguments):
        return _evaluateFunction(function, arguments, currentCell);
    }
  }

  double _evaluateCell(String cellKey) {
    final cached = _cache[cellKey];
    if (cached != null) return cached;
    if (!_evaluating.add(cellKey)) {
      throw FormulaCycleException(
        'تم اكتشاف دورة حسابية تتضمن الخلية $cellKey.',
      );
    }

    try {
      final rawValue = _lookupCell(cellKey);
      final value = _evaluateRawValue(rawValue, cellKey);
      _cache[cellKey] = value;
      return value;
    } finally {
      _evaluating.remove(cellKey);
    }
  }

  double _evaluateRawValue(Object? rawValue, String cellKey) {
    if (rawValue == null) return 0;
    if (rawValue is num) return rawValue.toDouble();
    if (rawValue is String) {
      final value = rawValue.trim();
      if (value.isEmpty) return 0;
      final numericValue = double.tryParse(value);
      if (numericValue != null) return numericValue;
      return evaluateFormula(value, currentCell: cellKey);
    }
    throw FormulaEvaluationException('قيمة الخلية $cellKey غير رقمية.');
  }

  double _evaluateReference(CellReference reference, String? currentCell) {
    final resolved = _resolveReference(reference, currentCell);
    return _evaluateCell(resolved);
  }

  double _evaluateFunction(
    FormulaFunction function,
    List<FormulaNode> arguments,
    String? currentCell,
  ) {
    final values = <double>[];
    for (final argument in arguments) {
      if (argument is RangeNode) {
        values.addAll(_evaluateRange(argument, currentCell));
      } else {
        values.add(evaluateNode(argument, currentCell: currentCell));
      }
    }

    if (function == FormulaFunction.sum) {
      return values.fold(0, (sum, value) => sum + value);
    }
    if (values.isEmpty) return 0;
    return values.reduce((sum, value) => sum + value) / values.length;
  }

  List<double> _evaluateRange(RangeNode range, String? currentCell) {
    final start = _resolveReference(range.start, currentCell);
    final end = _resolveReference(range.end, currentCell);
    final startAddress = _parseCellKey(start);
    final endAddress = _parseCellKey(end);
    final minColumn = startAddress.columnIndex < endAddress.columnIndex
        ? startAddress.columnIndex
        : endAddress.columnIndex;
    final maxColumn = startAddress.columnIndex > endAddress.columnIndex
        ? startAddress.columnIndex
        : endAddress.columnIndex;
    final minRow = startAddress.row < endAddress.row
        ? startAddress.row
        : endAddress.row;
    final maxRow = startAddress.row > endAddress.row
        ? startAddress.row
        : endAddress.row;
    final values = <double>[];
    for (var row = minRow; row <= maxRow; row++) {
      for (var column = minColumn; column <= maxColumn; column++) {
        values.add(_evaluateCell(_cellKey(column, row)));
      }
    }
    return values;
  }

  double _divide(double left, double right) {
    if (right == 0) {
      throw const FormulaEvaluationException('لا يمكن القسمة على صفر.');
    }
    return left / right;
  }

  Object? _lookupCell(String key) {
    if (cells.containsKey(key)) return cells[key];
    return null;
  }

  String _resolveReference(CellReference reference, String? currentCell) {
    // صيغة الخلية مخزنة بالفعل في موضعها؛ لذلك يحدد A1 الخلية A1 عند
    // التقييم. أما absoluteColumn وabsoluteRow فيحفظان معلومات النسخ/الترجمة
    // ولا يغيران عنوان الخلية المكتوب داخل صيغة مستقلة.
    return _cellKey(_columnIndex(reference.column), reference.row);
  }

  String _normalizeCellKey(String value) {
    final normalized = value.trim().toUpperCase();
    final address = _parseCellKey(normalized);
    return _cellKey(address.columnIndex, address.row);
  }

  _CellAddress _parseCellKey(String value) {
    final match = RegExp(r'^\$?([A-Z]+)\$?([0-9]+)$').firstMatch(value);
    if (match == null) {
      throw FormulaEvaluationException('مرجع خلية غير صالح: $value.');
    }
    final row = int.parse(match.group(2)!);
    if (row <= 0) {
      throw FormulaEvaluationException('رقم صف الخلية غير صالح: $value.');
    }
    return _CellAddress(columnIndex: _columnIndex(match.group(1)!), row: row);
  }

  int _columnIndex(String column) {
    var result = 0;
    for (final code in column.toUpperCase().codeUnits) {
      if (code < 65 || code > 90) {
        throw FormulaEvaluationException('اسم عمود غير صالح: $column.');
      }
      result = result * 26 + code - 64;
    }
    return result;
  }

  String _cellKey(int columnIndex, int row) {
    var column = columnIndex;
    final letters = StringBuffer();
    while (column > 0) {
      final remainder = (column - 1) % 26;
      letters.writeCharCode(65 + remainder);
      column = (column - 1) ~/ 26;
    }
    return '${letters.toString().split('').reversed.join()}$row';
  }
}

class FormulaEvaluationException implements Exception {
  final String message;

  const FormulaEvaluationException(this.message);

  @override
  String toString() => message;
}

class FormulaCycleException extends FormulaEvaluationException {
  const FormulaCycleException(super.message);
}

class _CellAddress {
  final int columnIndex;
  final int row;

  const _CellAddress({required this.columnIndex, required this.row});
}
