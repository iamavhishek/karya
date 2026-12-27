/// Kind of task in the hierarchy.
///
/// An epic has no parent. A story, task or bug may only have an epic as
/// parent. A subtask always has a parent that is a story, task or bug.
enum TaskType { epic, story, task, bug, subtask }

/// Urgency of a task.
enum TaskPriority { lowest, low, medium, high, highest }

/// What a board column means for the task's status and resolution.
enum ColumnCategory { todo, inProgress, done }

/// What an open task still lacks before work on it can be planned.
enum TaskGap {
  assignee('Assignee'),
  dueDate('Due date'),
  estimate('Story points');

  const TaskGap(this.displayName);
  final String displayName;
}

/// What a person can do in a project.
enum MemberRole { admin, member, viewer }

/// Lifecycle of a sprint.
enum SprintState { planned, active, completed }

/// Relation between two tasks.
enum LinkType { blocks, relates, duplicates }

/// Light / dark preference. [system] follows the OS.
enum ThemePreference { system, light, dark }

/// Fields tracked in a task's activity history.
enum ActivityField {
  created,
  title,
  description,
  type,
  status,
  priority,
  assignee,
  reporter,
  labels,
  parent,
  sprint,
  storyPoints,
  dueDate,
  reminder,
  checklist,
}

/// What happened to an agent's proposal.
enum ProposalStatus { pending, accepted, rejected, undone }

/// Kinds of change an agent can propose. Deleting is not one of them.
enum ProposalAction { create, edit, comment, checklist, evidence }

/// Human-readable names used in activity entries and UI text.
extension TaskTypeDisplay on TaskType {
  String get displayName => switch (this) {
    TaskType.epic => 'Epic',
    TaskType.story => 'Story',
    TaskType.task => 'Task',
    TaskType.bug => 'Bug',
    TaskType.subtask => 'Subtask',
  };
}

/// Human-readable priority names.
extension TaskPriorityDisplay on TaskPriority {
  String get displayName => switch (this) {
    TaskPriority.lowest => 'Lowest',
    TaskPriority.low => 'Low',
    TaskPriority.medium => 'Medium',
    TaskPriority.high => 'High',
    TaskPriority.highest => 'Highest',
  };
}

/// Human-readable column category names.
extension ColumnCategoryDisplay on ColumnCategory {
  String get displayName => switch (this) {
    ColumnCategory.todo => 'To Do',
    ColumnCategory.inProgress => 'In Progress',
    ColumnCategory.done => 'Done',
  };
}

/// Human-readable role names, with what they mean.
extension MemberRoleDisplay on MemberRole {
  String get displayName => switch (this) {
    MemberRole.admin => 'Admin',
    MemberRole.member => 'Member',
    MemberRole.viewer => 'Viewer',
  };

  String get meaning => switch (this) {
    MemberRole.admin => 'Works on tasks and manages the project',
    MemberRole.member => 'Works on tasks',
    MemberRole.viewer => 'Follows along; gets no tasks',
  };
}

/// Human-readable sprint state names.
extension SprintStateDisplay on SprintState {
  String get displayName => switch (this) {
    SprintState.planned => 'Planned',
    SprintState.active => 'Active',
    SprintState.completed => 'Completed',
  };
}

/// Human-readable link type names.
extension LinkTypeDisplay on LinkType {
  String get displayName => switch (this) {
    LinkType.blocks => 'Blocks',
    LinkType.relates => 'Relates',
    LinkType.duplicates => 'Duplicates',
  };
}

/// Human-readable activity field names.
extension ActivityFieldDisplay on ActivityField {
  String get displayName => switch (this) {
    ActivityField.created => 'Created',
    ActivityField.title => 'Title',
    ActivityField.description => 'Description',
    ActivityField.type => 'Type',
    ActivityField.status => 'Status',
    ActivityField.priority => 'Priority',
    ActivityField.assignee => 'Assignee',
    ActivityField.reporter => 'Reporter',
    ActivityField.labels => 'Labels',
    ActivityField.parent => 'Parent',
    ActivityField.sprint => 'Sprint',
    ActivityField.storyPoints => 'Story points',
    ActivityField.dueDate => 'Due date',
    ActivityField.reminder => 'Reminder',
    ActivityField.checklist => 'Checklist',
  };
}
