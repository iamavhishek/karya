import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/agent_name.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/link_text.dart';
import 'package:task_manager/widgets/motion.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// A waiting proposal: tick what you want, then accept or reject.
class PendingProposal extends StatefulWidget {
  const PendingProposal(this.proposal, {super.key});
  final Proposal proposal;

  @override
  State<PendingProposal> createState() => _PendingProposalState();
}

class _PendingProposalState extends State<PendingProposal> {
  late final Set<int> _chosen = {for (final c in widget.proposal.changes) c.id};

  /// Ticks or unticks a change together with those it cannot go without.
  void _toggle(ProposedChange change, bool on) => setState(() {
    final List<ProposedChange> all = widget.proposal.changes;
    if (on) {
      ProposedChange? next = change;
      while (next != null && _chosen.add(next.id)) {
        final int? needed = next.dependsOn;
        next = all.where((c) => c.id == needed).firstOrNull;
      }
    } else {
      void drop(int id) {
        if (!_chosen.remove(id)) return;
        for (final c in all) {
          if (c.dependsOn == id) drop(c.id);
        }
      }

      drop(change.id);
    }
  });

  @override
  Widget build(BuildContext context) {
    final Proposal p = widget.proposal;
    final ProposalBloc bloc = context.read<ProposalBloc>();
    final all = _chosen.length == p.changes.length;
    return _Card(
      proposal: p,
      children: [
        for (final c in p.changes)
          _Change(
            c,
            projectId: p.projectId,
            leading: Checkbox(
              value: _chosen.contains(c.id),
              semanticLabel: c.title,
              onChanged: (v) => _toggle(c, v ?? false),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: _chosen.isEmpty
                  ? null
                  : () => context.send(
                      bloc,
                      (r) => ProposalAccepted(r, p.id, {..._chosen}),
                    ),
              child: Text(
                all
                    ? 'Accept ${plural(_chosen.length, 'change')}'
                    : 'Accept ${_chosen.length} of ${p.changes.length}',
              ),
            ),
            OutlinedButton(
              onPressed: () =>
                  context.send(bloc, (r) => ProposalRejected(r, p.id)),
              child: const Text('Reject'),
            ),
          ],
        ),
      ],
    );
  }
}

/// A decided proposal. An accepted one can be undone as a whole.
class DecidedProposal extends StatefulWidget {
  const DecidedProposal(this.proposal, {super.key});
  final Proposal proposal;

  @override
  State<DecidedProposal> createState() => _DecidedProposalState();
}

class _DecidedProposalState extends State<DecidedProposal> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final Proposal p = widget.proposal;
    final int accepted = p.changes.where((c) => c.accepted ?? false).length;
    final AppColors colors = context.colors;
    final (IconData icon, Color color, String text) = switch (p.status) {
      ProposalStatus.accepted => (
        Icons.check_circle_outline,
        colors.success,
        accepted == p.changes.length
            ? 'Accepted'
            : 'Accepted $accepted of ${p.changes.length}',
      ),
      ProposalStatus.undone => (Icons.undo, colors.muted, 'Undone'),
      _ => (Icons.block, colors.muted, 'Rejected'),
    };
    return _Card(
      proposal: p,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text, style: TextStyle(color: color)),
            ),
            TextButton.icon(
              icon: TurningArrow(open: _open),
              onPressed: () => setState(() => _open = !_open),
              label: Text(_open ? 'Hide changes' : 'Show changes'),
            ),
            if (p.status == ProposalStatus.accepted) ...[
              const SizedBox(width: 4),
              OutlinedButton.icon(
                icon: const Icon(Icons.undo, size: 18),
                label: const Text('Undo all'),
                onPressed: () => context.send(
                  context.read<ProposalBloc>(),
                  (r) => ProposalUndone(r, p.id),
                ),
              ),
            ],
          ],
        ),
        Reveal(
          open: _open,
          child: Column(
            children: [
              for (final c in p.changes)
                _Change(
                  c,
                  projectId: p.projectId,
                  leading: Padding(
                    padding: const EdgeInsets.all(11),
                    child: Icon(
                      c.accepted ?? false ? Icons.check : Icons.remove,
                      size: 18,
                      color: colors.muted,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.proposal, required this.children});
  final Proposal proposal;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.border),
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(proposal.summary, style: context.text.titleMedium),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AgentName(proposal.agent),
            Text(
              '${proposal.projectName} · '
              '${formatDateTime(proposal.decidedAt ?? proposal.createdAt)}',
              style: context.text.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

/// One change with the values it replaces.
class _Change extends StatelessWidget {
  const _Change(this.change, {required this.projectId, required this.leading});
  final ProposedChange change;
  final int projectId;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    final ProposedChange c = change;
    final TextStyle? small = context.text.bodySmall;
    final String what = switch (c.action) {
      ProposalAction.create => 'New ${c.type?.displayName.toLowerCase()}',
      ProposalAction.edit => 'Change ${c.taskKey ?? ''}',
      ProposalAction.comment => 'Comment on ${c.taskKey ?? ''}',
      ProposalAction.checklist => 'Checklist of ${c.taskKey ?? ''}',
      ProposalAction.evidence => 'Proof for ${c.taskKey ?? ''}',
    };
    return Padding(
      padding: EdgeInsets.only(left: c.dependsOn == null ? 0 : 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          leading,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (c.type case final type?) ...[
                        TypeIcon(type, size: 16),
                        const SizedBox(width: 6),
                      ],
                      Text(what, style: context.text.labelMedium),
                    ],
                  ),
                  if (c.taskId case final id?)
                    InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () => context.openTask(projectId, id),
                      child: Text(c.title),
                    )
                  else
                    Text(c.title),
                  for (final f in c.fields)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text.rich(
                        TextSpan(
                          style: small,
                          children: [
                            TextSpan(text: '${f.label}: '),
                            if (f.from case final from?) ...[
                              TextSpan(
                                text: from,
                                style: const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const TextSpan(text: ' → '),
                            ],
                            if (LinkText.linkOf(f.to) == null)
                              TextSpan(
                                text: f.to,
                                style: TextStyle(color: context.colors.text),
                              ),
                            if (f.outdated)
                              TextSpan(
                                text: '  Changed since this was suggested',
                                style: TextStyle(color: context.colors.warning),
                              ),
                          ],
                        ),
                      ),
                    ),
                  // Proof can be looked at before accepting it.
                  for (final f in c.fields)
                    if (LinkText.linkOf(f.to) != null) LinkText(f.to),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
