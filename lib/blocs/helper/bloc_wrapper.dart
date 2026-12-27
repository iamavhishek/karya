import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nested/nested.dart';

import 'package:task_manager/blocs/helper/bloc_listeners.dart';
import 'package:task_manager/blocs/helper/bloc_provider.dart';
import 'package:task_manager/blocs/helper/repository_provoder.dart';
import 'package:task_manager/services/instance/instance.dart';

/// Provides every repository and app-wide bloc to [child].
class BlocWrapper extends StatefulWidget {
  const BlocWrapper({super.key, required this.instance, required this.child});

  final Instance instance;
  final Widget child;

  @override
  State<BlocWrapper> createState() => _BlocWrapperState();
}

class _BlocWrapperState extends State<BlocWrapper> {
  late final List<SingleChildWidget> _repositories = repositoryProvider(
    widget.instance,
  );
  late final List<SingleChildWidget> _blocs = blocProvider();

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: _repositories,
    child: MultiBlocProvider(
      providers: _blocs,
      child: BlocListeners(child: widget.child),
    ),
  );
}
