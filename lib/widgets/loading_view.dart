import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/widgets/empty_state.dart';

/// Shown until the first data is there. The spinner waits a moment, because
/// one that flashes for a few frames makes a fast app feel slow. When
/// loading [failed] it says so and offers to try again.
class LoadingView extends StatefulWidget {
  const LoadingView({super.key, this.failed = false, this.onRetry});
  final bool failed;
  final VoidCallback? onRetry;

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> {
  bool _visible = false;
  late final Timer _timer = Timer(
    const Duration(milliseconds: 300),
    () => setState(() => _visible = true),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.failed) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'This could not be loaded',
        message: 'Nothing was lost. Try again in a moment.',
        action: FilledButton(
          onPressed: widget.onRetry,
          child: const Text('Try again'),
        ),
      );
    }
    return _visible
        ? const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading'),
          )
        : const SizedBox.expand();
  }
}

/// [LoadingView] for the pages of the open project.
class ProjectLoadingView extends StatelessWidget {
  const ProjectLoadingView({super.key});

  @override
  Widget build(BuildContext context) => LoadingView(
    failed:
        context.select((ProjectBloc b) => b.state.failed) ||
        context.select((TaskBloc b) => b.state.failed),
    onRetry: () {
      context.read<ProjectBloc>().add(const ProjectRefreshed());
      context.read<TaskBloc>().add(const TaskRefreshed());
      context.read<SprintBloc>().add(const SprintRefreshed());
    },
  );
}
