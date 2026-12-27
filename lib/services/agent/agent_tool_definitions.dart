part of 'agent_tools.dart';

List<String> _names(List<Enum> values) => values.map((v) => v.name).toList();

Json _tool(
  String name,
  String title,
  String description,
  Json properties, {
  List<String> required = const [],
  bool readOnly = true,
  bool destructive = false,
}) => {
  'name': name,
  'title': title,
  'description': description,
  'inputSchema': {
    'type': 'object',
    'properties': properties,
    'required': required,
    'additionalProperties': false,
  },
  'annotations': {
    'title': title,
    'readOnlyHint': readOnly,
    'destructiveHint': destructive,
    'idempotentHint': readOnly,
    'openWorldHint': false,
  },
};

/// A tool that changes data at once. All of them say who is asking. Agents
/// ask their user before a [destructive] one.
Json _change(
  String name,
  String title,
  String description,
  Json properties, {
  List<String> required = const [],
  bool destructive = false,
}) => _tool(
  name,
  title,
  description,
  {'agent': _agentArg, ...properties},
  required: ['agent', ...required],
  readOnly: false,
  destructive: destructive,
);

Json _textArg(String description) => {
  'type': 'string',
  'description': description,
};
Json _enumArg(List<String> values, [String? description]) => {
  'type': 'string',
  'enum': values,
  'description': ?description,
};
Json _idArg(String description) => {
  'type': 'integer',
  'description': description,
};

const Json _projectArg = {
  'type': 'string',
  'description': 'Project key, such as "APP"',
};
const Json _taskArg = {
  'type': 'string',
  'description': 'Task key, such as "APP-3"',
};
const Json _agentArg = {
  'type': 'string',
  'description': 'Your name as the user knows it, such as "Claude"',
};
const Json _text = {'type': 'string'};
const Json _bool = {'type': 'boolean'};
final Json _colorArg = _enumArg(_colors);
final Json _meansArg = _enumArg(
  _names(ColumnCategory.values),
  'What a task in this column counts as',
);
final Json _beforeArg = _textArg(
  'Key of the task to put it directly before. Without it, it comes last',
);

/// Fields of a task, for the tools that write directly.
final Json _taskProperties = {
  'title': _text,
  'type': _enumArg(_names(TaskType.values)),
  'description': _textArg('Markdown; replaces the whole description'),
  'status': _textArg('Name of a board column'),
  'priority': _enumArg(_names(TaskPriority.values)),
  'assignee': const {
    'type': ['string', 'null'],
    'description': 'Name of a project member; null for nobody',
  },
  'reporter': const {
    'type': ['string', 'null'],
    'description': 'Name of a person; null for nobody',
  },
  'parent': const {
    'type': ['string', 'null'],
    'description':
        'Task key. A subtask needs a story, task or bug; other tasks can '
        'have an epic',
  },
  'sprint': const {
    'type': ['string', 'null'],
    'description': 'Sprint name; null for the backlog',
  },
  'story_points': const {
    'type': ['integer', 'null'],
  },
  'due_date': const {
    'type': ['string', 'null'],
    'description': 'YYYY-MM-DD',
  },
  'reminder': const {
    'type': ['string', 'null'],
    'description': 'Local time of a notification: YYYY-MM-DDTHH:MM',
  },
  'labels': const {
    'type': 'array',
    'items': _text,
    'description': 'Existing label names; replaces all labels',
  },
};

final Map<String, Json> _byName = {
  for (final d in _definitions) d['name'] as String: d,
};

final List<Json> _definitions = [
  // --------------------------------------------------------------- reading
  _tool(
    'get_overview',
    'Get overview',
    'The home page: today, who you work for, what is due or overdue, what '
        'was changed last and the progress of every project.',
    const {},
  ),
  _tool('list_projects', 'List projects', 'All projects.', const {
    'include_archived': _bool,
  }),
  _tool(
    'get_project',
    'Get project',
    'Statuses (board columns, in order), sprints, labels and members of a '
        'project.',
    const {'project': _projectArg},
    required: const ['project'],
  ),
  _tool(
    'list_people',
    'List people',
    'Everyone in the app with their projects, roles and open tasks.',
    const {},
  ),
  _tool(
    'list_tasks',
    'List tasks',
    'Tasks of a project in board order. Finished tasks are left out unless '
        'include_done is true.',
    {
      'project': _projectArg,
      'status': _textArg('Only this status'),
      'sprint': _textArg('Only this sprint, or "backlog" for no sprint'),
      'assignee': _textArg('Only this member'),
      'type': _enumArg(_names(TaskType.values)),
      'priority': _enumArg(_names(TaskPriority.values)),
      'label': _textArg('Only with this label'),
      'parent': _textArg('Only in this epic, or subtasks of this task: a key'),
      'missing': _enumArg(
        _names(TaskGap.values),
        'Only open tasks that still lack this',
      ),
      'include_done': _bool,
      'limit': const {
        'type': 'integer',
        'minimum': 1,
        'maximum': 200,
        'description': 'Default 100',
      },
    },
    required: const ['project'],
  ),
  _tool(
    'get_task',
    'Get task',
    'One task with description, checklist, subtasks, links and comments.',
    const {'task': _taskArg},
    required: const ['task'],
  ),
  _tool(
    'search_tasks',
    'Search tasks',
    'Finds tasks by key or by words in the title or description.',
    const {'query': _text},
    required: const ['query'],
  ),
  _tool(
    'get_activity',
    'Get activity',
    'Who changed what and when, newest first, in a task or a whole project.',
    const {'task': _taskArg, 'project': _projectArg},
  ),
  _tool(
    'list_proposals',
    'List proposals',
    'Earlier proposals with their changes, and what the user decided.',
    const {},
  ),

  // ----------------------------------------------------------------- tasks
  _change(
    'create_task',
    'Create task',
    'Without other fields it is a medium priority task in the first column '
        'and the backlog. A subtask is in the sprint of its parent.',
    {
      'project': _projectArg,
      ..._taskProperties,
      'checklist': const {
        'type': 'array',
        'items': _text,
        'description': 'Things that must be true when the task is done',
      },
    },
    required: const ['project', 'title'],
  ),
  _change(
    'update_task',
    'Update task',
    'Changes the given fields and leaves the others.',
    {'task': _taskArg, ..._taskProperties},
    required: const ['task'],
  ),
  _change(
    'move_task',
    'Move task',
    'Moves a task to another status or sprint, or changes its place in the '
        'order.',
    {
      'task': _taskArg,
      'status': _textArg('Name of a board column'),
      'sprint': const {
        'type': ['string', 'null'],
        'description': 'Sprint name; null for the backlog',
      },
      'before': _beforeArg,
    },
    required: const ['task'],
  ),
  _change(
    'delete_task',
    'Delete task',
    'Deletes a task with its subtasks. undo_last_change brings them back '
        'until the app is closed.',
    const {'task': _taskArg},
    required: const ['task'],
    destructive: true,
  ),
  _change(
    'undo_last_change',
    'Undo last change',
    'Reverses the last change of a task in a project since the app was '
        'started, whoever made it. Not for comments and links.',
    const {'project': _projectArg},
    required: const ['project'],
  ),
  _change(
    'add_checklist_items',
    'Add checklist items',
    'Things that must be true before the task can be done.',
    const {
      'task': _taskArg,
      'items': {'type': 'array', 'minItems': 1, 'items': _text},
    },
    required: const ['task', 'items'],
  ),
  _change(
    'update_checklist_item',
    'Update checklist item',
    'Ticks, reopens, renames or proves a checklist item.',
    {
      'task': _taskArg,
      'item': _idArg('Item id from get_task'),
      'title': _text,
      'ticked': _bool,
      'evidence': _textArg(
        'What you ran or checked and the result, or a link. If you did not '
        'check it yourself, say so here',
      ),
    },
    required: const ['task', 'item'],
  ),
  _change(
    'delete_checklist_item',
    'Delete checklist item',
    'Removes an item from a checklist.',
    {'task': _taskArg, 'item': _idArg('Item id from get_task')},
    required: const ['task', 'item'],
    destructive: true,
  ),
  _change(
    'add_comment',
    'Add comment',
    'Comments on a task under your name.',
    {'task': _taskArg, 'text': _textArg('Markdown')},
    required: const ['task', 'text'],
  ),
  _change(
    'update_comment',
    'Update comment',
    'Replaces the text of a comment an agent wrote. The words of people stay '
        'theirs.',
    {
      'task': _taskArg,
      'comment': _idArg('Comment id from get_task'),
      'text': _textArg('Markdown'),
    },
    required: const ['task', 'comment', 'text'],
  ),
  _change(
    'delete_comment',
    'Delete comment',
    'Deletes a comment for good.',
    {'task': _taskArg, 'comment': _idArg('Comment id from get_task')},
    required: const ['task', 'comment'],
    destructive: true,
  ),
  _change(
    'link_tasks',
    'Link tasks',
    'Says how a task relates to another one.',
    {
      'task': _taskArg,
      'relation': _enumArg(_relations.keys.toList()),
      'other': _textArg('Key of the other task'),
    },
    required: const ['task', 'relation', 'other'],
  ),
  _change(
    'unlink_tasks',
    'Unlink tasks',
    'Removes the links between two tasks, or only those of one relation.',
    {
      'task': _taskArg,
      'other': _textArg('Key of the other task'),
      'relation': _enumArg(_relations.keys.toList()),
    },
    required: const ['task', 'other'],
    destructive: true,
  ),

  // --------------------------------------------------------------- sprints
  _change(
    'create_sprint',
    'Create sprint',
    'Adds a planned sprint. Without a name it is called "Sprint" and a '
        'number.',
    const {'project': _projectArg, 'name': _text, 'goal': _text},
    required: const ['project'],
  ),
  _change(
    'update_sprint',
    'Update sprint',
    'Changes the name or goal of a sprint.',
    const {
      'project': _projectArg,
      'sprint': _text,
      'name': _text,
      'goal': _text,
    },
    required: const ['project', 'sprint'],
  ),
  _change(
    'start_sprint',
    'Start sprint',
    'Starts a planned sprint that has tasks. A project has one active sprint '
        'at a time.',
    {
      'project': _projectArg,
      'sprint': _text,
      'start_date': _textArg('YYYY-MM-DD; today when left out'),
      'end_date': _textArg('YYYY-MM-DD; two weeks after the start if left out'),
    },
    required: const ['project', 'sprint'],
  ),
  _change(
    'complete_sprint',
    'Complete sprint',
    'Ends the active sprint for good. Its open tasks go to the backlog, or '
        'to another sprint.',
    {
      'project': _projectArg,
      'sprint': _text,
      'move_open_tasks_to': _textArg('Name of a planned sprint'),
    },
    required: const ['project', 'sprint'],
    destructive: true,
  ),
  _change(
    'delete_sprint',
    'Delete sprint',
    'Deletes a planned sprint. Its tasks go back to the backlog.',
    const {'project': _projectArg, 'sprint': _text},
    required: const ['project', 'sprint'],
    destructive: true,
  ),

  // -------------------------------------------------------------- projects
  _change(
    'create_project',
    'Create project',
    'Makes a project with the columns To Do, In Progress, In Review and '
        'Done.',
    {
      'name': _text,
      'key': _textArg(
        '2-10 letters or digits; starts every task number, like APP-12',
      ),
      'description': _text,
      'color': _colorArg,
    },
    required: const ['name', 'key'],
  ),
  _change(
    'update_project',
    'Update project',
    'Changes the given fields of a project, archives it or restores it.',
    {
      'project': _projectArg,
      'name': _text,
      'key': _textArg('New key. All task keys change with it'),
      'description': _text,
      'color': _colorArg,
      'archived': _bool,
    },
    required: const ['project'],
  ),
  _change(
    'delete_project',
    'Delete project',
    'Deletes a project with all its tasks, sprints and comments for good.',
    {
      'project': _projectArg,
      'confirm_name': _textArg('Full name of the project, to be sure'),
    },
    required: const ['project', 'confirm_name'],
    destructive: true,
  ),
  _change(
    'create_column',
    'Create column',
    'Adds a status to the board of a project.',
    {
      'project': _projectArg,
      'name': _text,
      'means': _meansArg,
      'position': _idArg('1 is the first; without it, it comes last'),
    },
    required: const ['project', 'name', 'means'],
  ),
  _change(
    'update_column',
    'Update column',
    'Renames or moves a board column, or changes what it means.',
    {
      'project': _projectArg,
      'column': _text,
      'name': _text,
      'means': _meansArg,
      'position': _idArg('1 is the first'),
    },
    required: const ['project', 'column'],
  ),
  _change(
    'delete_column',
    'Delete column',
    'Deletes a board column. Its tasks need another column to go to.',
    const {'project': _projectArg, 'column': _text, 'move_tasks_to': _text},
    required: const ['project', 'column'],
    destructive: true,
  ),
  _change(
    'create_label',
    'Create label',
    'Adds a label to a project.',
    {
      'project': _projectArg,
      'name': _text,
      'description': _textArg('When to use it'),
      'color': _colorArg,
    },
    required: const ['project', 'name'],
  ),
  _change(
    'update_label',
    'Update label',
    'Changes the given fields of a label.',
    {
      'project': _projectArg,
      'label': _text,
      'name': _text,
      'description': _textArg('When to use it'),
      'color': _colorArg,
    },
    required: const ['project', 'label'],
  ),
  _change(
    'merge_label',
    'Merge label',
    'Puts another label on every task that has this one, then deletes this '
        'one.',
    const {'project': _projectArg, 'label': _text, 'into': _text},
    required: const ['project', 'label', 'into'],
    destructive: true,
  ),
  _change(
    'delete_label',
    'Delete label',
    'Deletes a label and takes it off all tasks.',
    const {'project': _projectArg, 'label': _text},
    required: const ['project', 'label'],
    destructive: true,
  ),

  // ---------------------------------------------------------------- people
  _change(
    'create_person',
    'Create person',
    'Adds a person, as a member of the given projects.',
    {
      'name': _text,
      'email': _text,
      'job_title': _text,
      'color': _colorArg,
      'projects': const {
        'type': 'array',
        'items': _text,
        'description': 'Project keys',
      },
    },
    required: const ['name'],
  ),
  _change(
    'update_person',
    'Update person',
    'Changes the given fields of a person. active and uses_this_app each '
        'need a call of their own.',
    {
      'person': _text,
      'name': _text,
      'email': _text,
      'job_title': _text,
      'color': _colorArg,
      'active': const {
        'type': 'boolean',
        'description':
            'false once they left: they keep old tasks but get no new ones',
      },
      'uses_this_app': const {
        'type': 'boolean',
        'description': 'true makes this the person who uses the app',
      },
    },
    required: const ['person'],
  ),
  _change(
    'delete_person',
    'Delete person',
    'Deletes a person for good. Their tasks become unassigned.',
    const {'person': _text},
    required: const ['person'],
    destructive: true,
  ),
  _change(
    'set_project_access',
    'Set project access',
    'Gives a person a role in a project, or takes their access away.',
    {
      'project': _projectArg,
      'person': _text,
      'role': {
        'type': const ['string', 'null'],
        'enum': [..._names(MemberRole.values), null],
        'description': 'null takes the access away',
      },
      'assign_open_tasks_to': _textArg(
        'When taking access away: who gets their open tasks. Nobody if left '
        'out',
      ),
    },
    required: const ['project', 'person', 'role'],
    destructive: true,
  ),

  // ------------------------------------------------------------------ rest
  _change(
    'set_theme',
    'Set theme',
    'How the app looks. system follows the computer.',
    {'theme': _enumArg(_names(ThemePreference.values))},
    required: const ['theme'],
  ),
  _change(
    'decide_proposal',
    'Decide proposal',
    'Accepts, rejects or undoes a proposal. Only when the user told you '
        'which decision to make: proposals are there for them to look at.',
    {
      'proposal': _idArg('Id from list_proposals'),
      'decision': _enumArg(const ['accept', 'reject', 'undo']),
      'changes': const {
        'type': 'array',
        'items': {'type': 'integer'},
        'description': 'accept: ids of the changes to accept; all if left out',
      },
    },
    required: const ['proposal', 'decision'],
    destructive: true,
  ),
  _tool(
    AgentTools.proposeChanges,
    'Propose changes',
    'Suggests changes to one project. Nothing changes until the user '
        'accepts them in the app; they can accept only some. Everything is '
        'checked first, so an error means nothing was proposed.',
    {
      'project': _projectArg,
      'agent': const {
        'type': 'string',
        'description': 'Your name as the user knows it, such as "Claude"',
      },
      'summary': const {
        'type': 'string',
        'description': 'One sentence on what this does and why',
      },
      'changes': {
        'type': 'array',
        'minItems': 1,
        'maxItems': 50,
        'items': {
          'type': 'object',
          'required': const ['action'],
          'additionalProperties': false,
          'properties': {
            'action': {
              'type': 'string',
              'enum': AgentTools._actions.keys.toList(),
              'description':
                  'create: a new task. Needs title. Without other fields '
                  'it is a medium priority task in the first column and '
                  'the backlog; a subtask is in the sprint of its parent. '
                  'For a task with subtasks, create the task with a ref, '
                  'then each subtask with type "subtask" and that ref as '
                  'parent. '
                  'edit: changes the given fields. Needs task. '
                  'comment: needs task and text. '
                  'add_checklist: needs task and checklist. '
                  'submit_evidence: proves and ticks one checklist item. '
                  'Needs task, checklist_item and evidence.',
            },
            'task': const {
              'type': 'string',
              'description': 'Key of the task. For all actions but create',
            },
            'ref': const {
              'type': 'string',
              'description':
                  'create: a name you choose, so later changes in this '
                  'proposal can use it as parent',
            },
            'title': _text,
            'type': {'type': 'string', 'enum': _names(TaskType.values)},
            'description': const {
              'type': 'string',
              'description': 'Markdown; replaces the whole description',
            },
            'status': const {
              'type': 'string',
              'description': 'Name of a board column',
            },
            'priority': {'type': 'string', 'enum': _names(TaskPriority.values)},
            'assignee': const {
              'type': ['string', 'null'],
              'description': 'Member name; null for nobody',
            },
            'parent': const {
              'type': ['string', 'null'],
              'description':
                  'Key or ref. A subtask needs a story, task or bug; '
                  'other tasks can have an epic',
            },
            'sprint': const {
              'type': ['string', 'null'],
              'description': 'Sprint name; null for the backlog',
            },
            'story_points': const {
              'type': ['integer', 'null'],
            },
            'due_date': const {
              'type': ['string', 'null'],
              'description': 'YYYY-MM-DD',
            },
            'labels': const {
              'type': 'array',
              'items': _text,
              'description': 'Existing label names; replaces all labels',
            },
            'checklist': const {
              'type': 'array',
              'items': _text,
              'description':
                  'create and add_checklist: things that must be true when '
                  'the task is done',
            },
            'text': const {'type': 'string', 'description': 'comment: text'},
            'checklist_item': const {
              'type': 'integer',
              'description': 'submit_evidence: item id from get_task',
            },
            'evidence': const {
              'type': 'string',
              'description':
                  'submit_evidence: what you ran or checked and the '
                  'result, or a link. If you did not check it yourself, '
                  'say so here',
            },
          },
        },
      },
    },
    required: const ['project', 'agent', 'summary', 'changes'],
    readOnly: false,
  ),
];
