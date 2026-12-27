import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/screens/proposals/widgets/proposal_card.dart';
import 'package:task_manager/services/agent/agent_server.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';

/// Changes agents suggest, waiting for the user, and what was decided.
class ProposalsScreen extends StatelessWidget {
  const ProposalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final (bool loaded, bool failed, List<Proposal> all) = context.select(
      (ProposalBloc b) => (b.state.loaded, b.state.failed, b.state.proposals),
    );
    if (!loaded) {
      return LoadingView(
        failed: failed,
        onRetry: () =>
            context.read<ProposalBloc>().add(const ProposalRefreshed()),
      );
    }
    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.auto_awesome,
        title: 'No suggestions yet',
        message: AgentServer.supported
            ? 'Connect an AI agent such as Claude. It can read your projects '
                  'and suggest changes, and nothing happens until you accept.'
            : 'AI agents can suggest changes in the desktop app, where you '
                  'connect them in App settings.',
        action: AgentServer.supported
            ? FilledButton(
                onPressed: () => context.go(RoutePath.settings),
                child: const Text('Connect an agent'),
              )
            : null,
      );
    }
    final List<Proposal> pending = all
        .where((p) => p.status == ProposalStatus.pending)
        .toList();
    final List<Proposal> decided = all
        .where((p) => p.status != ProposalStatus.pending)
        .toList();
    final items = <Widget>[
      Text('Waiting for you', style: context.text.titleLarge),
      const SizedBox(height: 12),
      if (pending.isEmpty)
        Text('Nothing is waiting.', style: context.text.bodySmall),
      for (final p in pending) PendingProposal(p, key: ValueKey(p.id)),
      if (decided.isNotEmpty) ...[
        const SizedBox(height: 28),
        Text('Decided', style: context.text.titleLarge),
        const SizedBox(height: 12),
        for (final p in decided) DecidedProposal(p, key: ValueKey(p.id)),
      ],
    ];
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      itemCount: items.length,
      itemBuilder: (_, i) => items[i],
    );
  }
}
