import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  String inputValue = '';
  String calculatedValue = '';
  String operator = '';

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  void _onButtonPressed(String text) {
    setState(() {
      if (text == 'Clear') {
        inputValue = '';
        calculatedValue = '';
        operator = '';
      } else if (text == '+' || text == '-' || text == '*' || text == '/') {
        if (inputValue.isEmpty && calculatedValue.isEmpty) return;
        if (inputValue.isNotEmpty) {
          calculatedValue = inputValue;
          inputValue = '';
        }
        operator = text;
      } else if (text == '=') {
        if (calculatedValue.isEmpty || operator.isEmpty) return;
        final double calc = double.tryParse(calculatedValue) ?? 0;
        final double input =
            double.tryParse(
              inputValue.isEmpty ? calculatedValue : inputValue,
            ) ??
            0;

        if (operator == '+') {
          inputValue = _formatNumber(calc + input);
        } else if (operator == '-') {
          inputValue = _formatNumber(calc - input);
        } else if (operator == '*') {
          inputValue = _formatNumber(calc * input);
        } else if (operator == '/') {
          inputValue = input == 0 ? 'Error' : _formatNumber(calc / input);
        }
        calculatedValue = '';
        operator = '';
      } else if (text == '.') {
        if (inputValue == 'Error') inputValue = '';
        if (!inputValue.contains('.')) {
          inputValue = inputValue.isEmpty ? '0.' : '$inputValue.';
        }
      } else {
        if (inputValue == 'Error') inputValue = '';
        inputValue = inputValue + text;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const horizontalPad = 12.0;
              const verticalPad = 10.0;
              final maxW = math.min(constraints.maxWidth, 420.0);
              final usableW = math.max(160.0, maxW - horizontalPad * 2);
              final usableH = math.max(
                0.0,
                constraints.maxHeight - verticalPad * 2,
              );

              // Reserve ~26% height for display, ~74% for the 5 keypad rows.
              final displayH = usableH * 0.26;
              final keypadH = usableH - displayH;
              final rowH = keypadH / 5;
              final cellW = usableW / 4;

              // Gap scales down on compact heights so nothing ever overflows vertically.
              final gap = math.min(10.0, math.max(4.0, rowH * 0.1));
              final buttonSize = math.max(
                24.0,
                math.min(cellW - gap * 2, rowH - gap * 2),
              );
              final fontSize = math.max(
                14.0,
                math.min(28.0, buttonSize * 0.36),
              );

              return Center(
                child: SizedBox(
                  width: maxW,
                  height: constraints.maxHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: verticalPad,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          height: displayH,
                          width: double.infinity,
                          child: Container(
                            alignment: Alignment.bottomRight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.bottomRight,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (calculatedValue.isNotEmpty &&
                                      operator.isNotEmpty)
                                    Text(
                                      '$calculatedValue $operator',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 22,
                                      ),
                                    ),
                                  Text(
                                    inputValue.isEmpty ? '0' : inputValue,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 88,
                                      fontWeight: FontWeight.w300,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: keypadH,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildRow(
                                ['7', '8', '9', '/'],
                                buttonSize,
                                fontSize,
                              ),
                              _buildRow(
                                ['4', '5', '6', '*'],
                                buttonSize,
                                fontSize,
                              ),
                              _buildRow(
                                ['1', '2', '3', '-'],
                                buttonSize,
                                fontSize,
                              ),
                              _buildRow(
                                ['0', '.', '=', '+'],
                                buttonSize,
                                fontSize,
                              ),
                              SizedBox(
                                height: rowH,
                                child: Center(
                                  child: calcButton(
                                    'Clear',
                                    const Color(0xFF2C2C2E),
                                    width: buttonSize * 4 + gap * 6,
                                    height: buttonSize,
                                    fontSize: fontSize * 0.9,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> labels, double buttonSize, double fontSize) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: labels.map((label) {
          final isOp =
              label == '/' ||
              label == '*' ||
              label == '-' ||
              label == '+' ||
              label == '=';
          return calcButton(
            label,
            isOp ? Colors.orange : Colors.white38,
            width: buttonSize,
            height: buttonSize,
            fontSize: fontSize,
          );
        }).toList(),
      ),
    );
  }

  Widget calcButton(
    String text,
    Color bgColor, {
    required double width,
    required double height,
    required double fontSize,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () => _onButtonPressed(text),
        child: SizedBox(
          width: width,
          height: height,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}