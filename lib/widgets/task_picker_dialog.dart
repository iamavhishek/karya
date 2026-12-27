import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Lets the user choose one of [candidates]. Null when dismissed; the
/// record holds null when "None" was chosen (only with [allowNone]).
Future<({Task? task})?> showTaskPicker(
  BuildContext context, {
  required String title,
  required List<Task> candidates,
  bool allowNone = false,
}) => showDialog<({Task? task})>(
  context: context,
  builder: (_) => _TaskPicker(title, candidates, allowNone),
);

class _TaskPicker extends StatefulWidget {
  const _TaskPicker(this.title, this.candidates, this.allowNone);
  final String title;
  final List<Task> candidates;
  final bool allowNone;

  @override
  State<_TaskPicker> createState() => _TaskPickerState();
}

class _TaskPickerState extends State<_TaskPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final String q = _query.trim().toLowerCase();
    final List<Task> found = widget.candidates
        .where((t) => '${t.key} ${t.title}'.toLowerCase().contains(q))
        .toList();
    return AppDialog(
      title: widget.title,
      width: 480,
      scrollable: false,
      child: SizedBox(
        height: 360,
        child: Column(
          children: [
            const SizedBox(height: 4),
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Find by key or title',
                prefixIcon: Icon(Icons.search, size: 20),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 8),
            if (widget.allowNone)
              ListTile(
                title: const Text('None'),
                onTap: () => Navigator.pop(context, (task: null)),
              ),
            Expanded(
              child: found.isEmpty
                  ? Center(
                      child: Text(
                        'No matching tasks',
                        style: TextStyle(color: context.colors.muted),
                      ),
                    )
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (_, i) => ListTile(
                        leading: TypeIcon(found[i].type),
                        title: Text(
                          found[i].title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(found[i].key),
                        onTap: () => Navigator.pop(context, (task: found[i])),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
