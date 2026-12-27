import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/models/home_overview/home_overview.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/screens/shell/widgets/shell_nav.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/more_menu.dart';
import 'package:task_manager/widgets/motion.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard(this.project, {super.key, required this.progress});
  final Project project;
  final ProjectProgress progress;

  @override
  Widget build(BuildContext context) {
    final Project p = project;
    return Material(
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        side: BorderSide(color: context.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(RoutePath.view(p.id, ProjectView.board)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 16),
          child: Column(
            children: [
              Row(
                children: [
                  ProjectBadge(p, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: context.text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          p.description.isEmpty
                              ? p.key
                              : '${p.key} · ${p.description.replaceAll('\n', ' ')}',
                          style: context.text.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  _Menu(p),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _Progress(progress),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A project in little space, for people with many of them.
class ProjectTile extends StatelessWidget {
  const ProjectTile(this.project, {super.key, required this.progress});
  final Project project;
  final ProjectProgress progress;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.go(RoutePath.view(project.id, ProjectView.board)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        child: Row(
          children: [
            ProjectBadge(project, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: context.text.labelLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${project.key} · ${_describe(progress)}',
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            _Menu(project),
          ],
        ),
      ),
    ),
  );
}

class _Menu extends StatelessWidget {
  const _Menu(this.project);
  final Project project;

  @override
  Widget build(BuildContext context) => MoreMenu(
    tooltip: 'Options for ${project.name}',
    items: () => [
      PopupMenuItem(
        value: () => context.goGuarded(
          RoutePath.projectSettings(project.id, ProjectSection.details),
        ),
        child: const Text('Project settings'),
      ),
      PopupMenuItem(
        value: () => context.send(
          context.read<ProjectBloc>(),
          (r) => ProjectArchived(r, project.id, archived: !project.archived),
          success: project.archived ? 'Project restored' : 'Project archived',
        ),
        child: Text(project.archived ? 'Restore' : 'Archive'),
      ),
      PopupMenuItem(
        value: () => showDeleteProjectDialog(context, project),
        child: Text('Delete', style: TextStyle(color: context.colors.danger)),
      ),
    ],
  );
}

String _describe(ProjectProgress progress) {
  final ProjectProgress(:int total, :int done) = progress;
  return total == 0
      ? 'No tasks yet'
      : done == total
      ? 'All ${plural(total, 'task')} done'
      : '$done of ${plural(total, 'task')} done';
}

class _Progress extends StatelessWidget {
  const _Progress(this.progress);
  final ProjectProgress progress;

  @override
  Widget build(BuildContext context) {
    final ProjectProgress(:int total, :int done) = progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // An empty bar would say nothing; its place stays, so cards line up.
        SizedBox(
          height: 6,
          child: total == 0
              ? null
              : ExcludeSemantics(child: ProgressBar(done / total)),
        ),
        const SizedBox(height: 6),
        Text(_describe(progress), style: context.text.bodySmall),
      ],
    );
  }
}

/// Deletes [project] after asking.
Future<void> showDeleteProjectDialog(BuildContext context, Project project) =>
    showDialog<void>(context: context, builder: (_) => _DeleteDialog(project));

/// Deleting a project can't be undone, so the key must be typed.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog(this.project);
  final Project project;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final Project p = widget.project;
    return AppDialog(
      title: 'Delete ${p.name}?',
      width: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: dangerButtonStyle(context),
          onPressed: _typed.trim().toUpperCase() != p.key
              ? null
              : () {
                  unawaited(
                    context.send(
                      context.read<ProjectBloc>(),
                      (r) => ProjectDeleted(r, p.id),
                      success: 'Project deleted',
                    ),
                  );
                  Navigator.pop(context);
                },
          child: Text(
            'Delete project',
            style: TextStyle(color: context.colors.danger),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'This deletes all its tasks, sprints and comments for good. '
            'Type ${p.key} to confirm.',
          ),
          const SizedBox(height: 16),
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Project key',
              hintText: p.key,
            ),
            onChanged: (v) => setState(() => _typed = v),
          ),
        ],
      ),
    );
  }
}
