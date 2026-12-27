import 'package:material_ui/material_ui.dart';

import 'package:task_manager/utils/theme/app_colors.dart';

/// Row of palette colours; [value] is a palette index.
class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    children: [
      for (final (i, color) in AppColors.palette.indexed)
        IconButton(
          tooltip: 'Colour ${i + 1}',
          isSelected: i == value % AppColors.palette.length,
          onPressed: () => onChanged(i),
          icon: Icon(Icons.circle, color: color),
          selectedIcon: Icon(Icons.check_circle, color: color),
        ),
    ],
  );
}
