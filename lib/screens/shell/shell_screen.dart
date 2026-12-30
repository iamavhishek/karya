import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart' show QuillEditor;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/pane/pane_bloc.dart';
import 'package:task_manager/blocs/project/project_bloc.dart';
import 'package:task_manager/blocs/proposal/proposal_bloc.dart';
import 'package:task_manager/blocs/sprint/sprint_bloc.dart';
import 'package:task_manager/blocs/task/task_bloc.dart';
import 'package:task_manager/models/proposal/proposal.dart';
import 'package:task_manager/screens/shell/widgets/shell_nav.dart';
import 'package:task_manager/screens/shell/widgets/shortcuts_dialog.dart';
import 'package:task_manager/screens/shell/widgets/sidebar_edge.dart';
import 'package:task_manager/screens/shell/widgets/top_bar.dart';
import 'package:task_manager/screens/task_detail/task_detail_screen.dart';
import 'package:task_manager/services/router/router.dart';
import 'package:task_manager/services/router/router_path.dart';
import 'package:task_manager/utils/breakpoints.dart';
import 'package:task_manager/utils/formats.dart';
import 'package:task_manager/utils/pane_size.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/widgets/create_task_dialog.dart';
import 'package:task_manager/widgets/empty_state.dart';
import 'package:task_manager/widgets/loading_view.dart';
import 'package:task_manager/widgets/motion.dart';
import 'package:task_manager/widgets/resize_handle.dart';
import 'package:task_manager/widgets/undo_message.dart';

/// Frame around every page: navigation, top bar, the open task and
/// keyboard shortcuts. Adapts to the window width without losing state.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key, required this.location, required this.child});

  final RouteLocation location;
  final Widget child;

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _contentKey = GlobalKey();
  bool _sidebarOpen = true;

  /// Slides the open task in from the side, and out again.
  late final _slide = AnimationController(vsync: this);
  late final Animation<Offset> _offset = _slide.drive(
    Tween(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeOutCubic)),
  );

  /// The task in the panel; still there while it slides out.
  int? _shownTask;

  RouteLocation get _here => widget.location;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _openProject();
    _shownTask = _here.taskId;
    if (_shownTask != null) _slide.value = 1;
    _slide.addStatusListener((status) {
      if (status.isDismissed && mounted && _here.taskId == null) {
        setState(() => _shownTask = null);
      }
    });
  }

  @override
  void didUpdateWidget(ShellScreen old) {
    super.didUpdateWidget(old);
    if (old.location.projectId != _here.projectId) _openProject();
    if (old.location.taskId != _here.taskId) _showTask(_here.taskId);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _slide.dispose();
    super.dispose();
  }

  /// Follows a drag of the sidebar's edge in a window of width [room].
  /// Dragged far below the smallest width it collapses, and dragged out again
  /// it opens.
  void _resizeSidebar(double asked, double room) {
    const double normal = ShellSidebar.normalWidth;
    final double least = PaneSize.sidebar.limit(0, room: room, normal: normal);
    final bool open = asked > (ShellSidebar.railWidth + least) / 2;
    if (open != _sidebarOpen) setState(() => _sidebarOpen = open);
    if (open) _resize(PaneSize.sidebar, asked, room: room, normal: normal);
  }

  void _resize(
    PaneSize pane,
    double asked, {
    required double room,
    required double normal,
  }) => context.read<PaneBloc>().add(
    PanesResized({
      pane.key(): pane.limit(asked, room: room, normal: normal) / room,
    }),
  );

  void _resetSize(PaneSize pane) =>
      context.read<PaneBloc>().add(PanesReset({pane.key()}));

  void _showTask(int? id) {
    _slide.duration = motion(context) * 1.4;
    if (id != null) {
      _shownTask = id;
      unawaited(_slide.forward());
    } else {
      unawaited(_slide.reverse());
    }
  }

  void _openProject() {
    final int? id = _here.projectId;
    if (id == null) return;
    context.read<ProjectBloc>().add(ProjectSelected(id));
    context.read<TaskBloc>().add(TaskProjectOpened(id));
    context.read<SprintBloc>().add(SprintProjectOpened(id));
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    // A dialog or menu is open.
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    final bool command = keys.isControlPressed || keys.isMetaPressed;
    final LogicalKeyboardKey key = event.logicalKey;
    if (command) {
      if (keys.isAltPressed) return false;
      if (key == LogicalKeyboardKey.keyZ &&
          !keys.isShiftPressed &&
          _here.projectId != null &&
          !_isTyping()) {
        unawaited(context.undoLastChange());
        return true;
      }
      if (key != LogicalKeyboardKey.keyK) return false;
      unawaited(context.goGuarded(RoutePath.search));
      return true;
    }
    if (keys.isAltPressed || _isTyping()) return false;
    if (key == LogicalKeyboardKey.escape && _here.taskId != null) {
      unawaited(context.closeTask());
      return true;
    }
    if (event.character == '?') {
      unawaited(showShortcutsDialog(context));
      return true;
    }
    if (key == LogicalKeyboardKey.slash) {
      unawaited(context.goGuarded(RoutePath.search));
      return true;
    }
    final int? projectId = _here.projectId;
    if (projectId == null) return false;
    if (key == LogicalKeyboardKey.keyC &&
        !keys.isShiftPressed &&
        _here.isWork) {
      unawaited(showCreateTaskDialog(context));
      return true;
    }
    final int? digit = int.tryParse(event.character ?? '');
    if (digit != null && digit >= 1 && digit <= ProjectView.values.length) {
      unawaited(
        context.goGuarded(
          RoutePath.view(projectId, ProjectView.values[digit - 1]),
        ),
      );
      return true;
    }
    return false;
  }

  static bool _isTyping() {
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    return focused != null &&
        (focused.findAncestorWidgetOfExactType<EditableText>() != null ||
            focused.findAncestorWidgetOfExactType<QuillEditor>() != null);
  }

  /// Says that an agent suggested something, unless it is on screen.
  void _tellAboutProposal(BuildContext context, ProposalState state) {
    if (_here.isProposals) return;
    final Proposal latest = state.pending.first;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${latest.agent} suggests '
            '${plural(latest.changes.length, 'change')}',
          ),
          persist: false,
          action: SnackBarAction(
            label: 'Review',
            onPressed: () {
              if (mounted) {
                unawaited(this.context.goGuarded(RoutePath.proposals));
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<ProposalBloc, ProposalState>(
        listenWhen: (a, b) => a.loaded && b.pending.length > a.pending.length,
        listener: _tellAboutProposal,
        child: _layout(context, context.select((PaneBloc b) => b.state.shares)),
      );

  Widget _layout(BuildContext context, Map<String, double> shares) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final WindowSize size = WindowSize.of(constraints.maxWidth);
          final compact = size == WindowSize.compact;
          final expanded = size == WindowSize.expanded;
          final bool wide = expanded && _sidebarOpen;
          final double room = constraints.maxWidth;
          final double sidebarWidth = wide
              ? PaneSize.sidebar.width(
                  shares[PaneSize.sidebar.key()],
                  room: room,
                  normal: ShellSidebar.normalWidth,
                )
              : ShellSidebar.railWidth;
          final double normalPanel = math.min(600, room - 96);
          final double panelWidth = PaneSize.taskPanel.width(
            shares[PaneSize.taskPanel.key()],
            room: room,
            normal: normalPanel,
          );
          final int? taskId = _here.taskId;
          final int? shown = _shownTask;
          final content = KeyedSubtree(
            key: _contentKey,
            child: _ProjectGate(
              projectId: _here.projectId,
              child: widget.child,
            ),
          );

          final main = Column(
            children: [
              TopBar(location: _here, size: size, sidebarOpen: wide),
              Expanded(
                // The task lies over the page, which keeps its size. A click on
                // another card opens that one; a click beside the cards closes.
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onTap: taskId == null ? null : context.closeTask,
                  child: content,
                ),
              ),
            ],
          );

          return PopScope(
            canPop: taskId == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) unawaited(context.closeTask());
            },
            child: Scaffold(
              body: SafeArea(
                bottom: !compact,
                child: Stack(
                  children: [
                    Row(
                      children: [
                        if (!compact)
                          ShellSidebar(
                            location: _here,
                            wide: wide,
                            width: sidebarWidth,
                          ),
                        Expanded(child: main),
                      ],
                    ),
                    if (expanded)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        left: sidebarWidth - SidebarEdge.width / 2,
                        width: SidebarEdge.width,
                        child: SidebarEdge(
                          open: wide,
                          sidebarWidth: sidebarWidth,
                          onToggle: () =>
                              setState(() => _sidebarOpen = !_sidebarOpen),
                          onResize: (asked) => _resizeSidebar(asked, room),
                          onReset: () => _resetSize(PaneSize.sidebar),
                        ),
                      ),
                    if (shown != null)
                      Positioned(
                        // Keeps unsaved text when the sidebar's edge comes or
                        // goes.
                        key: const ValueKey('task panel'),
                        top: 0,
                        bottom: 0,
                        right: 0,
                        width: compact ? room : panelWidth,
                        child: SlideTransition(
                          position: _offset,
                          child: IgnorePointer(
                            ignoring: taskId == null,
                            child: Material(
                              color: context.colors.surface,
                              elevation: compact ? 0 : 16,
                              shadowColor: Colors.black54,
                              shape: compact
                                  ? null
                                  : Border(
                                      left: BorderSide(
                                        color: context.colors.border,
                                      ),
                                    ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: TaskDetailScreen(
                                      key: ValueKey(shown),
                                      taskId: shown,
                                    ),
                                  ),
                                  if (!compact)
                                    Positioned(
                                      top: 0,
                                      bottom: 0,
                                      left: 0,
                                      width: 8,
                                      child: ResizeHandle(
                                        leftEdge: true,
                                        width: panelWidth,
                                        onResize: (asked) => _resize(
                                          PaneSize.taskPanel,
                                          asked,
                                          room: room,
                                          normal: normalPanel,
                                        ),
                                        onReset: () =>
                                            _resetSize(PaneSize.taskPanel),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              bottomNavigationBar: compact && taskId == null
                  ? ShellBottomBar(location: _here)
                  : null,
            ),
          );
        },
      );
}

/// Shows [child] only for a project that exists.
class _ProjectGate extends StatelessWidget {
  const _ProjectGate({required this.projectId, required this.child});
  final int? projectId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final int? id = projectId;
    if (id == null) return child;
    final (bool loaded, bool exists) = context.select(
      (ProjectBloc b) => (b.state.loaded, b.state.byId(id) != null),
    );
    if (!loaded) return const ProjectLoadingView();
    if (exists) return child;
    return EmptyState(
      icon: Icons.folder_off_outlined,
      title: 'Project not found',
      message: 'It may have been deleted.',
      action: FilledButton(
        onPressed: () => context.go(RoutePath.projects),
        child: const Text('Go to projects'),
      ),
    );
  }
}
