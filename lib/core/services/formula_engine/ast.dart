sealed class FormulaNode {
  const FormulaNode();
}

class NumberNode extends FormulaNode {
  final double value;

  const NumberNode(this.value);
}

class UnaryNode extends FormulaNode {
  final UnaryOperator operator;
  final FormulaNode operand;

  const UnaryNode(this.operator, this.operand);
}

class BinaryNode extends FormulaNode {
  final BinaryOperator operator;
  final FormulaNode left;
  final FormulaNode right;

  const BinaryNode(this.operator, this.left, this.right);
}

class CellReferenceNode extends FormulaNode {
  final CellReference reference;

  const CellReferenceNode(this.reference);
}

class RangeNode extends FormulaNode {
  final CellReference start;
  final CellReference end;

  const RangeNode(this.start, this.end);
}

class FunctionCallNode extends FormulaNode {
  final FormulaFunction function;
  final List<FormulaNode> arguments;

  const FunctionCallNode(this.function, this.arguments);
}

enum UnaryOperator { plus, minus }

enum BinaryOperator { add, subtract, multiply, divide }

enum FormulaFunction { sum, average }

class CellReference {
  final String column;
  final int row;
  final bool absoluteColumn;
  final bool absoluteRow;

  const CellReference({
    required this.column,
    required this.row,
    required this.absoluteColumn,
    required this.absoluteRow,
  });

  String get key => '$column$row';

  @override
  String toString() =>
      '${absoluteColumn ? '\$' : ''}$column${absoluteRow ? '\$' : ''}$row';

  @override
  bool operator ==(Object other) =>
      other is CellReference &&
      other.column == column &&
      other.row == row &&
      other.absoluteColumn == absoluteColumn &&
      other.absoluteRow == absoluteRow;

  @override
  int get hashCode => Object.hash(column, row, absoluteColumn, absoluteRow);
}
