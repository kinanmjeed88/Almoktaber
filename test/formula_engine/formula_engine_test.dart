import 'package:flutter_test/flutter_test.dart';
import 'package:lab_management/core/services/formula_engine/formula_engine.dart';

void main() {
  test('respects arithmetic precedence and parentheses', () {
    final engine = FormulaEngine();

    expect(engine.evaluate('=1 + 2 * 3'), 7);
    expect(engine.evaluate('(1 + 2) * 3'), 9);
  });

  test('evaluates direct, absolute, and mixed cell references', () {
    final engine = FormulaEngine(
      cells: {'A1': 4, 'B1': 3, 'C1': r'=A1 + $B$1'},
    );

    expect(engine.evaluateCell('C1'), 7);
  });

  test('supports SUM and AVERAGE ranges and blank cells as zero', () {
    final engine = FormulaEngine(
      cells: {'A1': 2, 'A2': null, 'A3': 4, 'B1': 6},
    );

    expect(engine.evaluate('SUM(A1:A3, B1)'), 12);
    expect(engine.evaluate('AVERAGE(A1:A3)'), closeTo(2, 0.000001));
    expect(engine.evaluate('SUM(A2)'), 0);
  });

  test('detects circular cell references', () {
    final engine = FormulaEngine(cells: {'A1': '=B1 + 1', 'B1': '=A1 + 1'});

    expect(
      () => engine.evaluateCell('A1'),
      throwsA(isA<FormulaCycleException>()),
    );
  });

  test('rejects division by zero and unsupported functions', () {
    final engine = FormulaEngine();

    expect(
      () => engine.evaluate('10 / 0'),
      throwsA(isA<FormulaEvaluationException>()),
    );
    expect(
      () => engine.evaluate('MIN(A1:A2)'),
      throwsA(isA<FormulaSyntaxException>()),
    );
  });

  test('parses all absolute and relative reference forms', () {
    final parser = FormulaParser(r'A1 + $A1 + A$1 + $A$1');
    final node = parser.parse();

    expect(node, isA<BinaryNode>());
  });
}
