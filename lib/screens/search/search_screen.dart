import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/search/search_bloc.dart';
import 'package:task_manager/models/task/task.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Search over all active projects.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _text = TextEditingController(
    text: context.read<SearchBloc>().state.query,
  );

  @override
  void initState() {
    super.initState();
    // Tasks may have changed since the last visit.
    context.read<SearchBloc>().add(SearchQueryChanged(_text.text));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SearchState state = context.watch<SearchBloc>().state;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _text,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search by key, title or description',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) =>
                context.read<SearchBloc>().add(SearchQueryChanged(v)),
          ),
        ),
        Expanded(
          child: switch (state.status) {
            SearchStatus.idle => const EmptyState(
              icon: Icons.search,
              title: 'Find any task',
              message: 'Type a key like APP-12, or words from the task.',
            ),
            SearchStatus.failure => const EmptyState(
              icon: Icons.error_outline,
              title: 'Search failed',
              message: 'Change the text to try again.',
            ),
            SearchStatus.loading when state.results.isEmpty =>
              const LoadingView(),
            SearchStatus.ready when state.results.isEmpty => EmptyState(
              icon: Icons.search_off,
              title: 'No tasks found for "${state.query.trim()}"',
            ),
            _ => ListView.builder(
              itemCount: state.results.length,
              itemBuilder: (context, i) {
                final Task t = state.results[i];
                return ListTile(
                  leading: TypeIcon(t.type),
                  title: Text(
                    t.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${t.key} · ${t.column.name}'),
                  trailing: MemberAvatar(t.assignee),
                  onTap: () =>
                      context.goGuarded(RoutePath.task(t.projectId, t.id)),
                );
              },
            ),
          },
        ),
      ],
    );
  }
}
