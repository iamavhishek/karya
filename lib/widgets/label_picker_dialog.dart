import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/label_dialog.dart';

/// Lets the user tick labels of the open project, and add new ones.
/// Null when cancelled.
Future<List<int>?> showLabelPicker(BuildContext context, List<int> selected) =>
    showDialog<List<int>>(
      context: context,
      builder: (_) => _LabelPicker(selected),
    );

class _LabelPicker extends StatefulWidget {
  const _LabelPicker(this.selected);
  final List<int> selected;

  @override
  State<_LabelPicker> createState() => _LabelPickerState();
}

class _LabelPickerState extends State<_LabelPicker> {
  late final Set<int> _ids = widget.selected.toSet();

  @override
  Widget build(BuildContext context) {
    final List<Label> labels = context.select(
      (ProjectBloc b) => b.state.labels,
    );
    return AppDialog(
      title: 'Labels',
      width: 380,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final Set<int> known = labels.map((l) => l.id).toSet();
            Navigator.pop(context, _ids.where(known.contains).toList());
          },
          child: const Text('Apply'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in labels)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _ids.contains(l.id),
              title: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 12,
                    color: AppColors.paletteAt(l.color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l.name)),
                ],
              ),
              subtitle: l.description.isEmpty
                  ? null
                  : Text(
                      l.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
              onChanged: (on) => setState(
                () => on ?? false ? _ids.add(l.id) : _ids.remove(l.id),
              ),
            ),
          if (labels.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'This project has no labels yet.',
                style: TextStyle(color: context.colors.muted),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New label'),
              onPressed: () async {
                final int? id = await showLabelDialog(context);
                if (id != null && mounted) setState(() => _ids.add(id));
              },
            ),
          ),
        ],
      ),
    );
  }
}
