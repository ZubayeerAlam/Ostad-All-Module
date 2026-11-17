import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/onboarding_scaffold.dart';

class DinnerTimeScreen extends StatefulWidget {
  const DinnerTimeScreen({super.key});

  @override
  State<DinnerTimeScreen> createState() => _DinnerTimeScreenState();
}

class _DinnerTimeScreenState extends State<DinnerTimeScreen> {
  int _hour = 20;
  int _minute = 30;

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: 11,
      totalSteps: 11,
      title: 'When do you usually have\ndinner?',
      buttonText: 'Finish',
      onPressed: () {
        final time =
            '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Dinner time saved: $time')));
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: _NumberWheel.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 64),
            child: Row(
              children: [
                Expanded(
                  child: _NumberWheel(
                    count: 24,
                    initial: _hour,
                    format: (value) => '$value',
                    onChanged: (value) => setState(() => _hour = value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(
                    children: [
                      _NumberWheel(
                        count: 60,
                        initial: _minute,
                        format: (value) => value.toString().padLeft(2, '0'),
                        onChanged: (value) => setState(() => _minute = value),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _NumberWheel.height / 2 - 4,
                        child: IgnorePointer(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 100),
                              child: Text(
                                _hour >= 12 ? 'PM' : 'AM',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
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
      ),
    );
  }
}

/// A looping number wheel styled like the mockup: the centered number is
/// large and green between two thin lines, and the numbers above and below
/// get smaller, lighter and closer together the further they are from it.
class _NumberWheel extends StatefulWidget {
  static const double height = 520;

  final int count;
  final int initial;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  const _NumberWheel({
    required this.count,
    required this.initial,
    required this.format,
    required this.onChanged,
  });

  @override
  State<_NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<_NumberWheel>
    with SingleTickerProviderStateMixin {
  // Distance from the center line, font size and color for a number that is
  // 0, 1, 2, 3 and 4 steps away from the selected one (measured from mockup).
  static const List<double> _offsets = [0, 93, 159, 215, 262];
  static const List<double> _fontSizes = [45, 37, 29, 22, 17];
  static const List<Color> _colors = [
    AppColors.primary,
    Color(0xFF555555),
    Color(0xFF666666),
    Color(0xFF8A8A8A),
    Color(0xFFBBBBBB),
  ];
  static const double _dragStep = 80;
  static const double _lineGap = 99;

  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: widget.initial.toDouble(),
  );

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _position.value -= details.delta.dy / _dragStep;
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    final velocity = details.velocity.pixelsPerSecond.dy / _dragStep;
    final target = (_position.value - velocity * 0.15).roundToDouble();
    await _position.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
    widget.onChanged(target.toInt() % widget.count);
  }

  /// Linear interpolation over one of the lookup tables above.
  double _lerpTable(List<double> table, double distance) {
    final i = distance.floor().clamp(0, table.length - 2);
    return table[i] + (table[i + 1] - table[i]) * (distance - i);
  }

  Color _colorAt(double distance) {
    final i = distance.floor().clamp(0, _colors.length - 2);
    return Color.lerp(_colors[i], _colors[i + 1], distance - i)!;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: AnimatedBuilder(
        animation: _position,
        builder: (context, _) {
          const centerY = _NumberWheel.height / 2;
          final position = _position.value;
          final first = position.floor() - 4;

          final numbers = <Widget>[];
          for (int k = first; k <= first + 9; k++) {
            final signed = k - position;
            final distance = signed.abs();
            if (distance > 3.6) continue;

            final fontSize = _lerpTable(_fontSizes, distance);
            final boxHeight = fontSize * 1.2;
            final y = centerY + _lerpTable(_offsets, distance) * signed.sign;
            final opacity = distance <= 3 ? 1.0 : 1 - (distance - 3) / 0.6;

            numbers.add(
              Positioned(
                left: 0,
                right: 0,
                top: y - boxHeight / 2,
                height: boxHeight,
                child: Opacity(
                  opacity: opacity,
                  child: Text(
                    widget.format(k % widget.count),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: _colorAt(math.min(distance, 4)),
                    ),
                  ),
                ),
              ),
            );
          }

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              ...numbers,
              for (final dy in [-_lineGap / 2, _lineGap / 2])
                Positioned(
                  left: 0,
                  right: 0,
                  top: centerY + dy - 0.75,
                  child: Container(height: 1.5, color: AppColors.primaryLight),
                ),
            ],
          );
        },
      ),
    );
  }
}
