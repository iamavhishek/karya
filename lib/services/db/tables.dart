import 'package:drift/drift.dart';

import 'package:task_manager/models/enums/enums.dart';

/// Projects: a named board with columns, sprints and labels.
@DataClassName('ProjectRow')
class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get key => text().withLength(min: 2, max: 10)();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get color => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get nextTaskNumber => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{key},
  ];
}

/// Columns on a project's board, ordered by [sortOrder].
@DataClassName('BoardColumnRow')
class BoardColumns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 30)();
  TextColumn get category => textEnum<ColumnCategory>()();
  IntColumn get sortOrder => integer()();
}

/// A person, shared by all projects. What they can do in a project is in
/// [ProjectMembers].
@DataClassName('MemberRow')
class Members extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withLength(min: 1, max: 40).collate(Collate.noCase)();
  IntColumn get color => integer()();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get jobTitle => text().withDefault(const Constant(''))();

  /// People who left stay on their old tasks, but get no new ones.
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{name},
  ];
}

/// Who has access to a project, and as what.
@DataClassName('ProjectMemberRow')
class ProjectMembers extends Table {
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get memberId =>
      integer().references(Members, #id, onDelete: KeyAction.cascade)();
  TextColumn get role =>
      textEnum<MemberRole>().withDefault(const Constant('member'))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{projectId, memberId};
}

/// A sprint in a project.
@DataClassName('SprintRow')
class Sprints extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get goal => text().withDefault(const Constant(''))();
  TextColumn get state =>
      textEnum<SprintState>().withDefault(const Constant('planned'))();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// A task. [description] is Quill Delta JSON; [descriptionText] is its
/// plain text for search.
@DataClassName('TaskRow')
@TableIndex(name: 'idx_tasks_project', columns: <Symbol>{#projectId})
@TableIndex(name: 'idx_tasks_column', columns: <Symbol>{#columnId})
@TableIndex(name: 'idx_tasks_sprint', columns: <Symbol>{#sprintId})
@TableIndex(name: 'idx_tasks_parent', columns: <Symbol>{#parentId})
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  TextColumn get type => textEnum<TaskType>()();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().nullable()();
  TextColumn get descriptionText => text().withDefault(const Constant(''))();
  IntColumn get columnId =>
      integer().references(BoardColumns, #id, onDelete: KeyAction.restrict)();
  TextColumn get priority =>
      textEnum<TaskPriority>().withDefault(const Constant('medium'))();
  IntColumn get assigneeId => integer().nullable().references(
    Members,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get reporterId => integer().nullable().references(
    Members,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get parentId => integer().nullable().references(
    Tasks,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get sprintId => integer().nullable().references(
    Sprints,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get storyPoints => integer().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get reminderAt => dateTime().nullable()();
  RealColumn get rank => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{projectId, number},
  ];

  @override
  List<String> get customConstraints => <String>['CHECK (number > 0)'];
}

/// A label in a project.
@DataClassName('LabelRow')
class Labels extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get name =>
      text().withLength(min: 1, max: 30).collate(Collate.noCase)();
  IntColumn get color => integer().withDefault(const Constant(0))();
  TextColumn get description => text().withDefault(const Constant(''))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{projectId, name},
  ];
}

/// Task-label assignments.
@DataClassName('TaskLabelRow')
class TaskLabels extends Table {
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get labelId =>
      integer().references(Labels, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{taskId, labelId};
}

/// Comments on a task. [body] is Quill Delta JSON, [bodyText] plain text.
/// Written by [authorId], or by the agent [agent].
@DataClassName('TaskCommentRow')
class Comments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get body => text()();
  TextColumn get bodyText => text()();
  IntColumn get authorId => integer().nullable().references(
    Members,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get agent => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

/// Typed links between two tasks.
@DataClassName('TaskLinkRow')
class TaskLinks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  IntColumn get targetId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<LinkType>()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{sourceId, targetId, type},
  ];

  @override
  List<String> get customConstraints => <String>[
    'CHECK (source_id <> target_id)',
  ];
}

/// One changed field in a task's history, as display strings. Changed by
/// [memberId], or by the agent [actor].
@DataClassName('ActivityEntryRow')
class ActivityEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get field => textEnum<ActivityField>()();
  TextColumn get oldValue => text().nullable()();
  TextColumn get newValue => text().nullable()();
  TextColumn get actor => text().nullable()();
  IntColumn get memberId => integer().nullable().references(
    Members,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// What must be true before a task is done.
@DataClassName('ChecklistItemRow')
@TableIndex(name: 'idx_checklist_task', columns: <Symbol>{#taskId})
class ChecklistItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get taskId =>
      integer().references(Tasks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get evidence => text().withDefault(const Constant(''))();
  TextColumn get evidenceBy => text().nullable()();
}

/// Changes suggested by an agent. [undo] holds what is needed to reverse an
/// accepted proposal, as JSON.
@DataClassName('ProposalRow')
class Proposals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get agent => text()();
  TextColumn get summary => text()();
  TextColumn get status =>
      textEnum<ProposalStatus>().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  TextColumn get undo => text().nullable()();
}

/// One change of a proposal. [data] is JSON whose shape depends on
/// [action]; [taskId] is not a reference, so the change stays readable
/// after its task is deleted.
@DataClassName('ProposalChangeRow')
@TableIndex(name: 'idx_changes_proposal', columns: <Symbol>{#proposalId})
class ProposalChanges extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get proposalId =>
      integer().references(Proposals, #id, onDelete: KeyAction.cascade)();
  TextColumn get action => textEnum<ProposalAction>()();
  IntColumn get taskId => integer().nullable()();
  TextColumn get ref => text().nullable()();
  TextColumn get data => text()();
  BoolColumn get accepted => boolean().nullable()();
}

/// Single-row app preferences (row id is always 1).
@DataClassName('SettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get themePreference =>
      textEnum<ThemePreference>().withDefault(const Constant('system'))();
  IntColumn get lastProjectId => integer().nullable().references(
    Projects,
    #id,
    onDelete: KeyAction.setNull,
  )();
  BoolColumn get agentAccess => boolean().withDefault(const Constant(false))();
  TextColumn get agentToken => text().nullable()();

  /// Whether the first steps were finished or skipped.
  BoolColumn get onboarded => boolean().withDefault(const Constant(false))();

  /// The person who uses the app on this device.
  IntColumn get currentMemberId => integer().nullable().references(
    Members,
    #id,
    onDelete: KeyAction.setNull,
  )();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => <String>['CHECK (id = 1)'];
}
