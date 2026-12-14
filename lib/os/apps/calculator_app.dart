import 'package:flutter/widgets.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:motor/motor.dart';
import 'package:plotsfolio/os/apple_palette.dart';
import 'package:plotsfolio/os/apps/app_chrome.dart';

/// Authentic iOS dark-mode Calculator app powered by `math_expressions`.
class IosCalculatorApp extends StatefulWidget {
  const IosCalculatorApp({
    required this.isIpad,
    super.key,
  });

  final bool isIpad;

  @override
  State<IosCalculatorApp> createState() => _IosCalculatorAppState();
}

class _IosCalculatorAppState extends State<IosCalculatorApp> {
  String _expression = '';
  String _display = '0';
  bool _justEvaluated = false;

  void _onKey(String label) {
    setState(() {
      if (label == 'AC') {
        _expression = '';
        _display = '0';
        _justEvaluated = false;
        return;
      }

      if (label == '⌫') {
        if (_justEvaluated) {
          _expression = '';
          _display = '0';
          _justEvaluated = false;
          return;
        }
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
          _display = _expression.isEmpty ? '0' : _expression;
        }
        return;
      }

      if (label == '=') {
        _evaluate();
        return;
      }

      if (label == '%') {
        if (_expression.isNotEmpty) {
          _expression = '($_expression)/100';
          _evaluate();
        }
        return;
      }

      const Set<String> operators = <String>{'÷', '×', '−', '+'};
      if (_justEvaluated) {
        if (operators.contains(label)) {
          _expression = _display == 'Error' ? '' : _display;
        } else {
          _expression = '';
        }
        _justEvaluated = false;
      }

      _expression += label;
      _display = _expression;
    });
  }

  void _evaluate() {
    if (_expression.isEmpty) return;
    final String normalized = _expression
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-');
    try {
      final GrammarParser parser = GrammarParser();
      final Expression exp = parser.parse(normalized);
      final num result = RealEvaluator(ContextModel()).evaluate(exp);
      if (result.isNaN || result.isInfinite) {
        _display = 'Error';
      } else if (result == result.roundToDouble()) {
        _display = result.toInt().toString();
      } else {
        _display = result
            .toStringAsFixed(6)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
      }
      _justEvaluated = true;
    } on Exception {
      _display = 'Error';
      _justEvaluated = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    const List<List<String>> rows = <List<String>>[
      <String>['AC', '⌫', '%', '÷'],
      <String>['7', '8', '9', '×'],
      <String>['4', '5', '6', '−'],
      <String>['1', '2', '3', '+'],
      <String>['0', '.', '='],
    ];

    return ColoredBox(
      color: ApplePalette.oledBlack,
      child: Column(
        children: <Widget>[
          IosAppHeader(
            title: 'Calculator',
            isIpad: widget.isIpad,
            accentColor: ApplePalette.orange,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: widget.isIpad ? 430 : double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: 6,
                              bottom: 18,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                if (_justEvaluated && _expression.isNotEmpty)
                                  Text(
                                    _expression,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0x88FFFFFF),
                                      fontSize: 22,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    _display,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: Color(0xFFFFFFFF),
                                      fontSize: 74,
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: -2,
                                      fontFeatures: <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ...rows.map((List<String> row) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: row.map((String key) {
                              final bool isZero = key == '0';
                              final bool isOperator =
                                  <String>{'÷', '×', '−', '+', '='}
                                      .contains(key);
                              final bool isUtility =
                                  <String>{'AC', '⌫', '%'}.contains(key);

                              final Color bg = isOperator
                                  ? ApplePalette.orange
                                  : isUtility
                                      ? const Color(0xFFA5A5A5)
                                      : const Color(0xFF333333);
                              final Color fg = isUtility
                                  ? ApplePalette.oledBlack
                                  : ApplePalette.white;

                              return Expanded(
                                flex: isZero ? 2 : 1,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: _CalcKey(
                                    label: key,
                                    background: bg,
                                    foreground: fg,
                                    height: widget.isIpad ? 76 : 74,
                                    alignLeft: isZero,
                                    onTap: () => _onKey(key),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcKey extends StatefulWidget {
  const _CalcKey({
    required this.label,
    required this.background,
    required this.foreground,
    required this.height,
    required this.alignLeft,
    required this.onTap,
  });

  final String label;
  final Color background;
  final Color foreground;
  final double height;
  final bool alignLeft;
  final VoidCallback onTap;

  @override
  State<_CalcKey> createState() => _CalcKeyState();
}

class _CalcKeyState extends State<_CalcKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _pressed = false),
        // Tactile spring key highlight & press bounce driven by `motor`.
        child: SingleMotionBuilder(
          debugLabel: 'CalcKeyPress',
          value: _pressed ? 1 : 0,
          motion: AppleMotions.press,
          builder: (BuildContext context, double rawT, Widget? labelChild) {
            final double t = rawT.clamp(0, 1);
            return Transform.scale(
              scale: 1 - t * 0.04,
              child: Container(
                height: widget.height,
                decoration: BoxDecoration(
                  color: Color.lerp(
                    widget.background,
                    ApplePalette.white,
                    t * 0.28,
                  ),
                  borderRadius: BorderRadius.circular(widget.height / 2),
                ),
                alignment:
                    widget.alignLeft ? Alignment.centerLeft : Alignment.center,
                padding: widget.alignLeft
                    ? const EdgeInsets.only(left: 28)
                    : EdgeInsets.zero,
                child: labelChild,
              ),
            );
          },
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.foreground,
              fontSize: 30,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
