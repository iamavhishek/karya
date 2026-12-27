import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/agent_name.dart';
import 'package:task_manager/widgets/task_badges.dart';

/// Where a task would be if a suggestion is accepted. Dashed and tinted, so
/// it cannot be taken for a real card.
class GhostCard extends StatelessWidget {
  const GhostCard({super.key, required this.agent, required this.change});
  final String agent;
  final ProposedChange change;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    final isNew = change.action == ProposalAction.create;
    return Semantics(
      button: true,
      label: 'Suggested by $agent',
      child: CustomPaint(
        foregroundPainter: _DashedBorder(c.purple),
        child: Material(
          color: c.purple.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: () => context.go(RoutePath.proposals),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (change.type case final type?) ...[
                        TypeIcon(type, size: 16),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          isNew ? 'New' : '${change.taskKey} moves here',
                          style: context.text.labelSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    change.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  AgentName(agent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(AppTheme.radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final PathMetric metric in path.computeMetrics()) {
      for (double at = 0; at < metric.length; at += 8) {
        canvas.drawPath(metric.extractPath(at, at + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
