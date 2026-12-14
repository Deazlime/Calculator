import 'package:calculator_ivt41b/buttons.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String number1 = "";
  String operand = "";
  String number2 = "";

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                reverse: true,
                child: Container(
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    '$number1$operand$number2'.isEmpty
                        ? '0'
                        : '$number1$operand$number2',
                    style: const TextStyle(
                        fontSize: 48, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            ),
            Wrap(
              children: Btn.buttonValues
                  .map(
                    (value) => SizedBox(
                      width: value == Btn.n0
                          ? screenSize.width / 2
                          : (screenSize.width / 4),
                      height: screenSize.width / 5,
                      child: buildButton(value),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButton(String value) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Material(
        color: getBtnColor(value),
        clipBehavior: Clip.hardEdge,
        shape: OutlineInputBorder(
          borderRadius: BorderRadius.circular(100),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        child: InkWell(
          onTap: () => onBtnTap(value),
          child: Center(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
            ),
          ),
        ),
      ),
    );
  }

  void onBtnTap(String value) {
    if (value == Btn.del) {
      delete();
      return;
    }

    if (value == Btn.clr) {
      clearAll();
      return;
    }

    if (value == Btn.sign) {
      toggleSign();
      return;
    }

    if (value == Btn.calculate) {
      calculate();
      return;
    }

    if (value == Btn.sine || value == Btn.cosine || value == Btn.factorial) {
      applyUnary(value);
      return;
    }

    appendValue(value);
  }

  void toggleSign() {
    setState(() {
      if (operand.isNotEmpty) {
        number2 = _negatedValue(number2);
      } else {
        number1 = _negatedValue(number1);
      }
    });
  }

  String _negatedValue(String value) {
    if (value.isEmpty || value == '-') return value;
    if (double.tryParse(value) == null) return value;

    return value.startsWith('-') ? value.substring(1) : '-$value';
  }

  void calculate() {
    if (number1.isEmpty) return;
    if (operand.isEmpty) return;
    if (number2.isEmpty) return;

    final double? num1 = double.tryParse(number1);
    final double? num2 = double.tryParse(number2);
    if (num1 == null || num2 == null) return;

    String result;
    switch (operand) {
      case Btn.add:
        result = _formatNumber(num1 + num2);
        break;
      case Btn.subtract:
        result = _formatNumber(num1 - num2);
        break;
      case Btn.multiply:
        result = _formatNumber(num1 * num2);
        break;
      case Btn.divide:
        result = num2 == 0 ? "Не определено" : _formatNumber(num1 / num2);
        break;
      default:
        result = "0";
    }

    setState(() {
      number1 = result;
      operand = '';
      number2 = '';
    });
  }

  void clearAll() {
    setState(() {
      number1 = '';
      operand = '';
      number2 = '';
    });
  }

  void delete() {
    if (number2.isNotEmpty) {
      number2 = number2.substring(0, number2.length - 1);
    } else if (operand.isNotEmpty) {
      operand = '';
    } else if (number1.isNotEmpty) {
      number1 = number1.substring(0, number1.length - 1);
    }

    setState(() {});
  }

  void applyUnary(String fn) {
    final bool second = operand.isNotEmpty;
    final String target = second ? number2 : number1;

    final double? x = double.tryParse(target);
    if (x == null) return;

    String result;
    switch (fn) {
      case Btn.sine:
        result = _formatNumber(sin(x * pi / 180));
        break;
      case Btn.cosine:
        result = _formatNumber(cos(x * pi / 180));
        break;
      case Btn.factorial:
        result = _factorial(x);
        break;
      default:
        return;
    }

    setState(() {
      if (second) {
        number2 = result;
      } else {
        number1 = result;
      }
    });
  }

  String _factorial(double x) {
    if (x < 0 || x != x.truncateToDouble() || x > 170) return 'Ошибка';

    double r = 1;
    for (int i = 2; i <= x.toInt(); i++) {
      r *= i;
    }
    return _formatNumber(r);
  }

  String _formatNumber(double v) {
    if (v.isNaN || v.isInfinite) return 'Ошибка';

    v = double.parse(v.toStringAsFixed(10));
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    return v.toString();
  }

  void appendValue(String value) {
    if (double.tryParse(number1) == null &&
        number1.isNotEmpty &&
        number1 != '-') {
      number1 = '';
      operand = '';
      number2 = '';
    }

    if (value != Btn.dot && int.tryParse(value) == null) {
      if (value == Btn.subtract && number1.isEmpty && operand.isEmpty) {
        number1 = '-';
      } else if (value == Btn.subtract &&
          operand.isNotEmpty &&
          number2.isEmpty) {
        number2 = '-';
      } else if (operand.isNotEmpty && number2.isNotEmpty) {
        calculate();
        operand = value;
      } else if (number1.isNotEmpty && number1 != '-' && operand.isEmpty) {
        operand = value;
      }
    } else {
      if (operand.isEmpty) {
        if (number1.isEmpty || number1 == "0" || number1 == "-") {
          if (value == Btn.dot) {
            number1 = (number1 == "-") ? "-0." : "0.";
          } else {
            number1 = (number1 == "-") ? "-$value" : value;
          }
        } else {
          if (value == Btn.dot && number1.contains(Btn.dot)) return;
          if (value == Btn.dot && (number1 == "-0" || number1 == "0")) {
            number1 = (number1 == "-0") ? "-0." : "0.";
          } else {
            number1 += value;
          }
        }
      } else {
        if (number2.isEmpty || number2 == "0" || number2 == "-") {
          if (value == Btn.dot) {
            number2 = (number2 == "-") ? "-0." : "0.";
          } else {
            number2 = (number2 == "-") ? "-$value" : value;
          }
        } else {
          if (value == Btn.dot && number2.contains(Btn.dot)) return;
          if (value == Btn.dot && (number2 == "-0" || number2 == "0")) {
            number2 = (number2 == "-0") ? "-0." : "0.";
          } else {
            number2 += value;
          }
        }
      }
    }

    setState(() {});
  }

  Color getBtnColor(String value) {
    if ([Btn.del, Btn.clr].contains(value)) return Colors.blueGrey;
    if ([Btn.sine, Btn.cosine, Btn.factorial].contains(value)) {
      return Colors.greenAccent;
    }
    if ([
      Btn.sign,
      Btn.multiply,
      Btn.add,
      Btn.subtract,
      Btn.divide,
      Btn.calculate,
    ].contains(value)) {
      return Colors.greenAccent;
    }
    return Colors.black87;
  }
}