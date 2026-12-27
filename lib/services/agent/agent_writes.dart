part of 'agent_tools.dart';

/// Fields of a task that can be written directly.
const Set<String> _taskFields = {...AgentTools._fields, 'reporter', 'reminder'};

/// The tools that change data at once. They run as the agent that called.
extension _Writes on AgentTools {
  Future<Object> _write(String tool, Json args) => switch (tool) {
    'create_task' => _createTask(args),
    'update_task' => _updateTask(args),
    'move_task' => _moveTask(args),
    'delete_task' => _deleteTask(args),
    'undo_last_change' => _undo(args),
    'add_checklist_items' => _addChecklist(args),
    'update_checklist_item' => _updateChecklistItem(args),
    'delete_checklist_item' => _deleteChecklistItem(args),
    'add_comment' => _addComment(args),
    'update_comment' => _updateComment(args),
    'delete_comment' => _deleteComment(args),
    'link_tasks' => _link(args),
    'unlink_tasks' => _unlink(args),
    'create_sprint' => _createSprint(args),
    'update_sprint' => _updateSprint(args),
    'start_sprint' => _startSprint(args),
    'complete_sprint' => _completeSprint(args),
    'delete_sprint' => _deleteSprint(args),
    'create_project' => _createProject(args),
    'update_project' => _updateProject(args),
    'delete_project' => _deleteProject(args),
    'create_column' => _createColumn(args),
    'update_column' => _updateColumn(args),
    'delete_column' => _deleteColumn(args),
    'create_label' => _createLabel(args),
    'update_label' => _updateLabel(args),
    'merge_label' => _mergeLabel(args),
    'delete_label' => _deleteLabel(args),
    'create_person' => _createPerson(args),
    'update_person' => _updatePerson(args),
    'delete_person' => _deletePerson(args),
    'set_project_access' => _setAccess(args),
    'set_theme' => _setTheme(args),
    'decide_proposal' => _decide(args),
    _ => throw StateError('No code for $tool'),
  };

  // ---------------------------------------------------------------- tasks

  /// The task as it is now.
  Future<Object> _result(int taskId) async {
    final Task t = (await _tasks.getById(taskId))!;
    return _brief(t, await _contextOf(t));
  }

  Future<Object> _createTask(Json args) async {
    final _Context c = await _context(args);
    final Json draft = await _patch(args, c, const {}, fields: _taskFields);
    final List<String> checklist = args.containsKey('checklist')
        ? _checklistTitles(args, 'checklist')
        : const [];
    final columnId = draft['columnId'] as int?;
    if (checklist.isNotEmpty &&
        c.columns.any(
          (s) => s.id == columnId && s.category == ColumnCategory.done,
        )) {
      throw const InvalidInputException(
        'A task with an open checklist cannot be done yet',
      );
    }
    final int id = await _tasks.create(
      c.project.id,
      TaskDraft.fromJson({
        ...draft,
        'title': _required(args, 'title'),
        'type': draft['type'] ?? TaskType.task.name,
      }),
    );
    for (final item in checklist) {
      await _tasks.addChecklistItem(id, item);
    }
    return _result(id);
  }

  Future<Object> _updateTask(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final Json patch = await _patch(
      args,
      await _contextOf(t),
      const {},
      fields: _taskFields,
    );
    _requireChanges(patch.isNotEmpty);
    await _tasks.edit(
      t.id,
      (d) => TaskDraft.fromJson({...d.toJson(), ...patch}),
    );
    return _result(t.id);
  }

  Future<Object> _moveTask(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final _Context c = await _contextOf(t);
    final int? status = _optional(args, 'status', c.column);
    final String? beforeKey = _string(args, 'before');
    final Task? before = beforeKey == null ? null : await _task(beforeKey);
    if (before != null && before.projectId != t.projectId) {
      throw InvalidInputException('${before.key} is in another project');
    }
    final bool toSprint = args.containsKey('sprint');
    _requireChanges(status != null || toSprint || before != null);
    if (toSprint) {
      final String? name = _string(args, 'sprint');
      await _tasks.moveToSprint(
        t.id,
        name == null || _isBacklog(name) ? null : c.sprint(name),
        beforeTaskId: before?.id,
      );
    }
    if (status != null || !toSprint) {
      await _tasks.move(
        t.id,
        columnId: status ?? t.columnId,
        beforeTaskId: before?.id,
      );
    }
    return _result(t.id);
  }

  Future<Object> _deleteTask(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    await _tasks.remove(t.id);
    return {'deleted': t.key};
  }

  Future<Object> _undo(Json args) async {
    final Project p = await _project(args);
    final UndoResult? undone = await _tasks.undoLast(p.id);
    if (undone == null) {
      throw const InvalidInputException('There is nothing to undo');
    }
    return {
      'undone': undone.label,
      if (undone.kept > 0)
        'note':
            '${undone.kept} newer or no longer possible values were left as '
            'they are',
    };
  }

  static List<String> _checklistTitles(Json args, String key) {
    final List<String> items = _strings(args, key);
    // Checked before anything is written: all of them, or none.
    for (final item in items) {
      requireText(item, label: 'Checklist item', maxLength: 255);
    }
    return items;
  }

  Future<Object> _addChecklist(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final List<String> items = _checklistTitles(args, 'items');
    _requireChanges(items.isNotEmpty);
    return {
      'items': [
        for (final item in items)
          {'id': await _tasks.addChecklistItem(t.id, item), 'item': item},
      ],
    };
  }

  Future<ChecklistItem> _item(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    return (await _tasks.getChecklist(t.id))
            .where((x) => x.id == args['item'])
            .firstOrNull ??
        (throw InvalidInputException(
          '${t.key} has no checklist item ${args['item']}. See get_task',
        ));
  }

  Future<Object> _updateChecklistItem(Json args) async {
    final ChecklistItem item = await _item(args);
    final String? title = _string(args, 'title');
    final bool? ticked = _boolean(args, 'ticked');
    final String? evidence = _string(args, 'evidence');
    _requireChanges(title != null || ticked != null || evidence != null);
    await _tasks.editChecklistItem(
      item.id,
      title: title,
      done: ticked,
      evidence: evidence,
    );
    return _ok;
  }

  Future<Object> _deleteChecklistItem(Json args) async {
    final ChecklistItem item = await _item(args);
    await _tasks.removeChecklistItem(item.id);
    return {'deleted': item.title};
  }

  Future<Object> _addComment(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final (:String json, :String plain) = markdownToRichText(
      _required(args, 'text'),
    );
    return {'comment': await _tasks.addComment(t.id, json, plain)};
  }

  Future<TaskComment> _comment(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    return (await _tasks.getComments(t.id))
            .where((x) => x.id == args['comment'])
            .firstOrNull ??
        (throw InvalidInputException(
          '${t.key} has no comment ${args['comment']}. See get_task',
        ));
  }

  Future<Object> _updateComment(Json args) async {
    final TaskComment comment = await _comment(args);
    if (comment.agent == null) {
      throw const InvalidInputException(
        'A person wrote this comment. Add a comment of your own instead',
      );
    }
    final (:String json, :String plain) = markdownToRichText(
      _required(args, 'text'),
    );
    await _tasks.editComment(comment.id, json, plain);
    return _ok;
  }

  Future<Object> _deleteComment(Json args) async {
    final TaskComment comment = await _comment(args);
    await _tasks.removeComment(comment.id);
    return _ok;
  }

  static (LinkType, bool) _relation(Json args) =>
      _relations[_required(args, 'relation')] ??
      (throw InvalidInputException(
        '"relation" must be one of ${_relations.keys.join(', ')}',
      ));

  Future<Object> _link(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final Task other = await _task(_required(args, 'other'));
    if (t.projectId != other.projectId) {
      throw const InvalidInputException(
        'Only tasks of the same project can be linked',
      );
    }
    final (LinkType type, bool inverse) = _relation(args);
    await _tasks.addLink(
      inverse ? other.id : t.id,
      inverse ? t.id : other.id,
      type,
    );
    return _ok;
  }

  Future<Object> _unlink(Json args) async {
    final Task t = await _task(_required(args, 'task'));
    final Task other = await _task(_required(args, 'other'));
    final String? relation = args.containsKey('relation')
        ? _required(args, 'relation')
        : null;
    if (relation != null) _relation(args);
    final List<TaskLink> found = [
      for (final (link, task) in await _tasks.getLinks(t.id))
        if (task.id == other.id &&
            (relation == null || _relationOf(link, t.id) == relation))
          link,
    ];
    if (found.isEmpty) {
      throw InvalidInputException(
        '${t.key} and ${other.key} are not linked like that',
      );
    }
    for (final link in found) {
      await _tasks.removeLink(link.id);
    }
    return {'removed': found.length};
  }

  // -------------------------------------------------------------- sprints

  Future<Object> _createSprint(Json args) async {
    final Project p = await _project(args);
    final int id = await _sprints.create(
      p.id,
      name: _string(args, 'name') ?? '',
      goal: _string(args, 'goal') ?? '',
    );
    final Sprint made = (await _sprints.getByProject(p.id))
        .firstWhere((s) => s.id == id);
    return {'sprint': made.name};
  }

  Future<(_Context, int)> _sprint(Json args) async {
    final _Context c = await _context(args);
    return (c, c.sprint(_required(args, 'sprint')));
  }

  Future<Object> _updateSprint(Json args) async {
    final (_, int id) = await _sprint(args);
    final String? name = _string(args, 'name');
    final String? goal = _string(args, 'goal');
    _requireChanges(name != null || goal != null);
    await _sprints.edit(id, name: name, goal: goal);
    return _ok;
  }

  Future<Object> _startSprint(Json args) async {
    final (_Context c, int id) = await _sprint(args);
    final List<Task> tasks = await _tasks.getByProject(c.project.id);
    if (!tasks.any((t) => t.sprintId == id)) {
      throw const InvalidInputException('Add tasks to this sprint first');
    }
    final now = DateTime.now();
    final DateTime start =
        _date(args, 'start_date') ?? DateTime(now.year, now.month, now.day);
    final DateTime end =
        _date(args, 'end_date') ??
        DateTime(start.year, start.month, start.day + 14);
    await _sprints.start(id, start, end);
    return {'start': _day(start), 'end': _day(end)};
  }

  Future<Object> _completeSprint(Json args) async {
    final (_Context c, int id) = await _sprint(args);
    await _sprints.complete(
      id,
      moveOpenTasksTo: _optional(args, 'move_open_tasks_to', c.sprint),
    );
    return _ok;
  }

  Future<Object> _deleteSprint(Json args) async {
    final (_, int id) = await _sprint(args);
    await _sprints.remove(id);
    return _ok;
  }

  // ------------------------------------------------------------- projects

  Future<Object> _createProject(Json args) async {
    final int id = await _projects.create(
      name: _required(args, 'name'),
      key: _required(args, 'key'),
      description: _string(args, 'description') ?? '',
      color:
          _color(args) ??
          (await _projects.getProjects()).length % _colors.length,
    );
    final Project made = (await _projects.getProjects()).firstWhere(
      (p) => p.id == id,
    );
    return {'project': made.key};
  }

  Future<Object> _updateProject(Json args) async {
    final Project p = await _project(args, archived: true);
    final String? name = _string(args, 'name');
    final String? key = _string(args, 'key');
    final String? description = _string(args, 'description');
    final int? color = _color(args);
    final bool? archived = _boolean(args, 'archived');
    final bool edits =
        name != null || key != null || description != null || color != null;
    _requireChanges(edits || archived != null);
    if (edits) {
      await _projects.edit(
        p.id,
        name: name,
        key: key,
        description: description,
        color: color,
      );
    }
    if (archived != null) await _projects.setArchived(p.id, archived);
    return _ok;
  }

  Future<Object> _deleteProject(Json args) async {
    final Project p = await _project(args, archived: true);
    if (_required(args, 'confirm_name').toLowerCase() != p.name.toLowerCase()) {
      throw InvalidInputException(
        '"confirm_name" is not the name of ${p.key}. Make sure the user '
        'wants this project deleted',
      );
    }
    await _projects.remove(p.id);
    return {'deleted': p.key};
  }

  /// Puts the column [id] at [position], counted from 1.
  Future<void> _placeColumn(int projectId, int id, int position) async {
    final List<int> order = [
      for (final s in await _projects.getColumns(projectId))
        if (s.id != id) s.id,
    ];
    order.insert(position.clamp(1, order.length + 1) - 1, id);
    await _projects.reorderColumns(projectId, order);
  }

  static ColumnCategory? _means(Json args) => args['means'] == null
      ? null
      : ColumnCategory.values.byName(
          _enum(ColumnCategory.values, args, 'means'),
        );

  Future<Object> _createColumn(Json args) async {
    final Project p = await _project(args);
    final int? position = _integer(args, 'position');
    final int id = await _projects.addColumn(
      p.id,
      name: _required(args, 'name'),
      category:
          _means(args) ??
          (throw const InvalidInputException('"means" is missing')),
    );
    if (position != null) await _placeColumn(p.id, id, position);
    return _ok;
  }

  Future<Object> _updateColumn(Json args) async {
    final _Context c = await _context(args);
    final int id = c.column(_required(args, 'column'));
    final String? name = _string(args, 'name');
    final ColumnCategory? means = _means(args);
    final int? position = _integer(args, 'position');
    _requireChanges(name != null || means != null || position != null);
    if (name != null || means != null) {
      await _projects.editColumn(id, name: name, category: means);
    }
    if (position != null) await _placeColumn(c.project.id, id, position);
    return _ok;
  }

  Future<Object> _deleteColumn(Json args) async {
    final _Context c = await _context(args);
    await _projects.removeColumn(
      c.column(_required(args, 'column')),
      moveTasksTo: _optional(args, 'move_tasks_to', c.column),
    );
    return _ok;
  }

  Future<Object> _createLabel(Json args) async {
    final _Context c = await _context(args);
    await _projects.addLabel(
      c.project.id,
      name: _required(args, 'name'),
      color: _color(args) ?? c.labels.length % _colors.length,
      description: _string(args, 'description') ?? '',
    );
    return _ok;
  }

  Future<Object> _updateLabel(Json args) async {
    final _Context c = await _context(args);
    final String? name = _string(args, 'name');
    final String? description = _string(args, 'description');
    final int? color = _color(args);
    _requireChanges(name != null || description != null || color != null);
    await _projects.editLabel(
      c.label(_required(args, 'label')),
      name: name,
      color: color,
      description: description,
    );
    return _ok;
  }

  Future<Object> _mergeLabel(Json args) async {
    final _Context c = await _context(args);
    await _projects.mergeLabel(
      c.label(_required(args, 'label')),
      intoId: c.label(_required(args, 'into')),
    );
    return _ok;
  }

  Future<Object> _deleteLabel(Json args) async {
    final _Context c = await _context(args);
    await _projects.removeLabel(c.label(_required(args, 'label')));
    return _ok;
  }

  // --------------------------------------------------------------- people

  Future<int> _person(String name) async => _find('person', name, {
    for (final m in await _members.getAll()) m.id: m.name,
  });

  Future<Object> _createPerson(Json args) async {
    final List<String> keys = args.containsKey('projects')
        ? _strings(args, 'projects')
        : const [];
    await _members.create(
      name: _required(args, 'name'),
      email: _string(args, 'email') ?? '',
      jobTitle: _string(args, 'job_title') ?? '',
      color: _color(args) ?? (await _members.getAll()).length % _colors.length,
      projectIds: {
        for (final key in keys) (await _project({'project': key})).id,
      },
    );
    return _ok;
  }

  Future<Object> _updatePerson(Json args) async {
    final int id = await _person(_required(args, 'person'));
    final String? name = _string(args, 'name');
    final String? email = _string(args, 'email');
    final String? jobTitle = _string(args, 'job_title');
    final int? color = _color(args);
    final bool? active = _boolean(args, 'active');
    final bool? me = _boolean(args, 'uses_this_app');
    final bool edits =
        name != null || email != null || jobTitle != null || color != null;
    _requireChanges(edits || active != null || me != null);
    // Each can be refused; together, half of it could be written.
    if ([edits, active != null, me != null].where((x) => x).length > 1) {
      throw const InvalidInputException(
        'Change "active" and "uses_this_app" in calls of their own',
      );
    }
    if (me == false) {
      throw const InvalidInputException(
        'Set "uses_this_app" to true for the other person instead',
      );
    }
    if (active != null) {
      await _members.setActive(id, active: active);
    } else if (me != null) {
      await _members.setMe(id);
    } else {
      await _members.edit(
        id,
        name: name,
        email: email,
        jobTitle: jobTitle,
        color: color,
      );
    }
    return _ok;
  }

  Future<Object> _deletePerson(Json args) async {
    final String name = _required(args, 'person');
    await _members.remove(await _person(name));
    return {'deleted': name};
  }

  Future<Object> _setAccess(Json args) async {
    final Project p = await _project(args);
    final int id = await _person(_required(args, 'person'));
    if (!args.containsKey('role')) {
      throw const InvalidInputException('"role" is missing');
    }
    final String? heir = _string(args, 'assign_open_tasks_to');
    if (args['role'] == null) {
      await _members.removeAccess(
        p.id,
        id,
        assignTo: heir == null ? null : await _person(heir),
      );
    } else {
      if (heir != null) {
        throw const InvalidInputException(
          '"assign_open_tasks_to" is only for taking access away',
        );
      }
      await _members.setAccess(
        p.id,
        id,
        MemberRole.values.byName(_enum(MemberRole.values, args, 'role')),
      );
    }
    return _ok;
  }

  // ----------------------------------------------------------------- rest

  Future<Object> _setTheme(Json args) async {
    await _settings.setTheme(
      ThemePreference.values.byName(
        _enum(ThemePreference.values, args, 'theme'),
      ),
    );
    return _ok;
  }

  Future<Object> _decide(Json args) async {
    final int? id = _integer(args, 'proposal');
    final Proposal? proposal = (await _proposals.getAll())
        .where((p) => p.id == id)
        .firstOrNull;
    if (proposal == null) {
      throw InvalidInputException(
        'There is no proposal ${args['proposal']}. See list_proposals',
      );
    }
    switch (args['decision']) {
      case 'accept':
        final Set<int> all = {for (final c in proposal.changes) c.id};
        final Set<int> chosen = switch (args['changes']) {
          null => all,
          final List<dynamic> list when list.every(all.contains) =>
            list.cast<int>().toSet(),
          _ => throw InvalidInputException(
            '"changes" must be ids of this proposal: ${all.join(', ')}',
          ),
        };
        await _proposals.accept(proposal.id, chosen);
      case 'reject':
        await _proposals.reject(proposal.id);
      case 'undo':
        final UndoResult undone = await _proposals.undo(proposal.id);
        return {'undone': undone.label, 'left_as_they_are': undone.kept};
      default:
        throw const InvalidInputException(
          '"decision" must be one of accept, reject, undo',
        );
    }
    return _ok;
  }
}

const Json _ok = {'ok': true};

void _requireChanges(bool any) {
  if (!any) throw const InvalidInputException('Nothing to change was given');
}

bool? _boolean(Json args, String key) => switch (args[key]) {
  null => null,
  final bool b => b,
  _ => throw InvalidInputException('"$key" must be true or false'),
};

int? _integer(Json args, String key) => switch (args[key]) {
  null => null,
  final int i => i,
  _ => throw InvalidInputException('"$key" must be a whole number'),
};
