import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/onboarding_scaffold.dart';
import 'dinner_time_screen.dart';

class MainGoalScreen extends StatefulWidget {
  const MainGoalScreen({super.key});

  @override
  State<MainGoalScreen> createState() => _MainGoalScreenState();
}

class _MainGoalScreenState extends State<MainGoalScreen> {
  static const List<(String emoji, String label)> _goals = [
    ('🔥', 'Lose Weight'),
    ('💪', 'Gain Muscle'),
    ('⚖️', 'Maintain Weight'),
    ('⚡', 'Boost Energy'),
    ('🥗', 'Improve Nutrition'),
    ('🎈', 'Gain Weight'),
  ];

  final Set<int> _selected = {0, 1, 4};

  void _toggle(int index) {
    setState(() {
      if (!_selected.remove(index)) _selected.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: 7,
      totalSteps: 11,
      title: "What's your main goal\nwith Nutrio?",
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DinnerTimeScreen()),
        );
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        itemCount: _goals.length,
        separatorBuilder: (_, _) => const SizedBox(height: 22),
        itemBuilder: (context, index) {
          final (emoji, label) = _goals[index];
          return _GoalTile(
            emoji: emoji,
            label: label,
            selected: _selected.contains(index),
            onTap: () => _toggle(index),
          );
        },
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GoalTile({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 68,
        padding: const EdgeInsets.only(left: 20, right: 22),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.card,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                emoji,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDark,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check, size: 24, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
