import 'package:flutter/material.dart';

import '../utils/colors.dart';

class DotGrid extends StatelessWidget {
  final List<int> selectedIndices;
  final Color selectedColor;
  final Color unselectedColor;
  final double dotRadius;
  final double spacing;

  const DotGrid({
    super.key,
    required this.selectedIndices,
    this.selectedColor = AppColors.primary,
    this.unselectedColor = AppColors.greyBB,
    this.dotRadius = 20,
    this.spacing = 10,
  });

  @override
  Widget build(BuildContext context) {
    final selectedSet = selectedIndices.toSet();

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(spacing),
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      children: List.generate(9, (index) {
        final isSelected = selectedSet.contains(index);
        return CircleAvatar(
          radius: dotRadius,
          backgroundColor: isSelected ? selectedColor : unselectedColor,
        );
      }),
    );
  }
}
