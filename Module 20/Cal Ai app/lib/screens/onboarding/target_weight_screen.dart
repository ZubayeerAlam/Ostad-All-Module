import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/onboarding_scaffold.dart';
import '../../widgets/weight_ruler.dart';
import 'main_goal_screen.dart';

enum WeightUnit { kg, lb }

class TargetWeightScreen extends StatefulWidget {
  const TargetWeightScreen({super.key});

  @override
  State<TargetWeightScreen> createState() => _TargetWeightScreenState();
}

class _TargetWeightScreenState extends State<TargetWeightScreen> {
  static const double _kgToLb = 2.20462;

  WeightUnit _unit = WeightUnit.kg;
  double _weight = 75.0;

  double get _min => _unit == WeightUnit.kg ? 30 : 66;
  double get _max => _unit == WeightUnit.kg ? 200 : 440;

  void _changeUnit(WeightUnit unit) {
    if (unit == _unit) return;
    setState(() {
      _weight = unit == WeightUnit.lb ? _weight * _kgToLb : _weight / _kgToLb;
      _weight = (_weight * 10).roundToDouble() / 10;
      _unit = unit;
    });
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: 6,
      totalSteps: 11,
      title: "What's your target\nweight?",
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MainGoalScreen()),
        );
      },
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 91),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _UnitChip(
                  label: 'kg',
                  width: 68,
                  selected: _unit == WeightUnit.kg,
                  onTap: () => _changeUnit(WeightUnit.kg),
                ),
                const SizedBox(width: 16),
                _UnitChip(
                  label: 'lb',
                  width: 64,
                  selected: _unit == WeightUnit.lb,
                  onTap: () => _changeUnit(WeightUnit.lb),
                ),
              ],
            ),
            const SizedBox(height: 52),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  // Keeps the number centered on screen, like the mockup.
                  const SizedBox(width: 38),
                  Text(
                    _weight.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 74,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                      height: 1.15,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      _unit.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: WeightRuler(
                value: _weight,
                min: _min,
                max: _max,
                onChanged: (value) => setState(() => _weight = value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  const _UnitChip({
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: 49,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.chipBorder,
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
