import 'dart:math';

import 'package:calculator_app/calculator_model/model.dart';
import 'package:flutter/material.dart';

class CalculatorViewModel extends ChangeNotifier {
  final CalculatorModel _model = CalculatorModel();

  String get equation => _model.equation;
  String get result => _model.result;

  void onButtonPressed(String buttonText) {
    if (buttonText == 'AC') {
      _model.equation = '';
      _model.result = '0';
    } else if (buttonText == '⌫') {
      if (_model.equation.isNotEmpty) {
        _model.equation = _model.equation.substring(
          0,
          _model.equation.length - 1,
        );
      }
    } else if (buttonText == '=') {
      _calculateResult();
    } else {
      if (_model.equation == '') {
        _model.equation = buttonText;
      } else {
        _model.equation += buttonText;
      }
    }

    notifyListeners();
  }

  void _calculateResult() {
    try {
      if (_model.equation.isEmpty) return;

      String finalExpression = _model.equation
          .replaceAll('×', '*')
          .replaceAll('÷', '/');

      double eval = _evaluateString(finalExpression);

      if (eval % 1 == 0) {
        _model.result = eval.toInt().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
      } else {
        if (eval.toString().contains('.')) {
          _model.result = eval
              .toStringAsFixed(5)
              .replaceAll(RegExp(r'\.?0+$'), '');
        } else {
          _model.result = eval.toString();
        }
      }
    } catch (e) {
      _model.result = 'Error';
    }
  }

  double _evaluateString(String expression) {
    final RegExp sqrtRegExp = RegExp(r'√(\d+(\.\d+)?)');

    while (sqrtRegExp.hasMatch(expression)) {
      expression = expression.replaceAllMapped(sqrtRegExp, (match) {
        double value = double.parse(match.group(1)!);
        return sqrt(value).toString();
      });
    }

    final RegExp regExp = RegExp(r'(\d+\.?\d*)|([+\-*/])');
    final matches = regExp.allMatches(expression);

    if (matches.isEmpty) return 0;

    List<double> numbers = [];
    List<String> operators = [];

    for (var match in matches) {
      String token = match.group(0)!;
      if (['+', '-', '*', '/'].contains(token)) {
        operators.add(token);
      } else {
        numbers.add(double.parse(token));
      }
    }

    if (numbers.isEmpty) return 0;
    double total = numbers[0];
    for (int i = 0; i < operators.length; i++) {
      if (i + 1 < numbers.length) {
        String op = operators[i];
        double nextNum = numbers[i + 1];
        if (op == '+') total += nextNum;
        if (op == '-') total -= nextNum;
        if (op == '*') total *= nextNum;
        if (op == '/') total /= nextNum;
      }
    }
    return total;
  }
}
