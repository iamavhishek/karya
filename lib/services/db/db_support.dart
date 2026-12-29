import 'dart:async';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import 'package:task_manager/models/activity_entry/activity_entry.dart';
import 'package:task_manager/models/board_column/board_column.dart';
import 'package:task_manager/models/checklist_item/checklist_item.dart';
import 'package:task_manager/models/enums/enums.dart';
import 'package:task_manager/models/label/label.dart';
import 'package:task_manager/models/member/member.dart';
import 'package:task_manager/models/project/project.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/models/sprint/sprint.dart';
import 'package:task_manager/models/task_comment/task_comment.dart';
import 'package:task_manager/models/task_link/task_link.dart';
import 'package:task_manager/services/db/app_database.dart';
import 'package:task_manager/services/db/db_exceptions.dart';

/// Time of a write. Every write in one operation shares the same value.
DateTime nowTimestamp() => DateTime.now();

/// Trims [raw] and checks it is non-empty and at most [maxLength] long.
///
/// Throws [InvalidInputException] when invalid; returns the trimmed text.
String requireText(
  String? raw, {
  required String label,
  required int maxLength,
}) {
  final String clean = (raw ?? '').trim();
  if (clean.isEmpty) {
    throw InvalidInputException('$label cannot be empty');
  }
  if (clean.length > maxLength) {
    throw InvalidInputException('$label is too long');
  }
  return clean;
}

// ------------------------------------------------------------- row mappers

/// Maps a project row to the domain model.
Project projectFromRow(ProjectRow r) => Project(
  id: r.id,
  name: r.name,
  key: r.key,
  description: r.description,
  color: r.color,
  archived: r.archived,
  nextTaskNumber: r.nextTaskNumber,
  createdAt: r.createdAt,
);

/// Maps a board column row to the domain model.
BoardColumn columnFromRow(BoardColumnRow r) => BoardColumn(
  id: r.id,
  projectId: r.projectId,
  name: r.name,
  category: r.category,
  sortOrder: r.sortOrder,
);

/// Maps a member row to the domain model.
Member memberFromRow(MemberRow r) => Member(
  id: r.id,
  name: r.name,
  color: r.color,
  email: r.email,
  jobTitle: r.jobTitle,
  active: r.active,
);

/// Maps a label row to the domain model.
Label labelFromRow(LabelRow r) => Label(
  id: r.id,
  projectId: r.projectId,
  name: r.name,
  color: r.color,
  description: r.description,
);

/// Maps a sprint row to the domain model.
Sprint sprintFromRow(SprintRow r) => Sprint(
  id: r.id,
  projectId: r.projectId,
  name: r.name,
  goal: r.goal,
  state: r.state,
  startDate: r.startDate,
  endDate: r.endDate,
  completedAt: r.completedAt,
  createdAt: r.createdAt,
);

/// Maps a comment row and its author to the domain model.
TaskComment commentFromRow(TaskCommentRow r, MemberRow? author) => TaskComment(
  id: r.id,
  taskId: r.taskId,
  body: r.body,
  bodyText: r.bodyText,
  author: author == null ? null : memberFromRow(author),
  agent: r.agent,
  createdAt: r.createdAt,
  updatedAt: r.updatedAt,
);

/// Maps a task link row to the domain model.
TaskLink linkFromRow(TaskLinkRow r) => TaskLink(
  id: r.id,
  sourceId: r.sourceId,
  targetId: r.targetId,
  type: r.type,
);

/// Maps an activity row and who did it to the domain model.
ActivityEntry activityFromRow(ActivityEntryRow r, MemberRow? member) =>
    ActivityEntry(
      id: r.id,
      taskId: r.taskId,
      field: r.field,
      oldValue: r.oldValue,
      newValue: r.newValue,
      actor: r.actor,
      member: member == null ? null : memberFromRow(member),
      createdAt: r.createdAt,
    );

/// Maps a checklist row to the domain model.
ChecklistItem checklistItemFromRow(ChecklistItemRow r) => ChecklistItem(
  id: r.id,
  taskId: r.taskId,
  title: r.title,
  done: r.done,
  evidence: r.evidence,
  evidenceBy: r.evidenceBy,
);

/// Maps the settings row to the domain model.
Settings settingsFromRow(SettingsRow r) => Settings(
  id: r.id,
  themePreference: r.themePreference,
  lastProjectId: r.lastProjectId,
  agentAccess: r.agentAccess,
  agentToken: r.agentToken,
  onboarded: r.onboarded,
);

// ------------------------------------------------------- display strings

final DateFormat _dateFormat = DateFormat.yMMMd();
final DateFormat _dateTimeFormat = DateFormat.yMMMd().add_jm();

/// Short date for activity values, e.g. "Dec 25, 2026".
String displayDate(DateTime value) => _dateFormat.format(value);

/// Date and time for activity values.
String displayDateTime(DateTime value) => _dateTimeFormat.format(value);

/// Display string for an optional date.
String displayDateOrNone(DateTime? value) =>
    value == null ? 'None' : displayDate(value);

/// Display string for an optional date and time.
String displayDateTimeOrNone(DateTime? value) =>
    value == null ? 'None' : displayDateTime(value);

/// Display string for story points.
String displayPoints(int? points) => points == null ? 'None' : '$points';

/// Display string for a label set (sorted names).
String displayLabels(Iterable<String> names) {
  final List<String> sorted = names.toList()..sort();
  return sorted.isEmpty ? 'None' : sorted.join(', ');
}

/// Display string for a parent task.
String displayParent(String? key, String? title) =>
    key == null ? 'None' : '$key $title';

/// Display string for a sprint assignment.
String displaySprint(String? name) => name ?? 'Backlog';

/// Display string for a description.
String displayDescription(String? text) {
  final String clean = (text ?? '').trim();
  return clean.isEmpty ? 'None' : clean;
}

// ---------------------------------------------------------- activity log

/// Runs [work] as the agent [name]; the history then says so.
Future<T> actingAs<T>(String name, Future<T> Function() work) =>
    runZoned(work, zoneValues: {_actorKey: name});

const Symbol _actorKey = #taskManagerActor;

/// The agent whose accepted changes are being written; null for a person.
String? get currentActor => Zone.current[_actorKey] as String?;

/// Inserts one activity row for [taskId].
Future<void> logActivity(
  AppDatabase db, {
  required int taskId,
  required ActivityField field,
  String? oldValue,
  String? newValue,
  DateTime? createdAt,
}) async {
  await db
      .into(db.activityEntries)
      .insert(
        ActivityEntriesCompanion.insert(
          taskId: taskId,
          field: field,
          oldValue: Value<String?>(oldValue),
          newValue: Value<String?>(newValue),
          actor: Value<String?>(currentActor),
          memberId: Value<int?>(currentActor == null ? db.meId : null),
          createdAt: createdAt == null
              ? const Value<DateTime>.absent()
              : Value<DateTime>(createdAt),
        ),
      );
}
