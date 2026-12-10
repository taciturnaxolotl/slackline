//// A user's to-dos (`todos.*`): saved messages and files, and to-dos they
//// wrote themselves.
module slackline/api/todos

/// A to-do.
record TodoItem {
  id: String
  /// Plain-text title. A message's to-do has the message's preview text.
  /// Empty for Salesforce task to-dos.
  title: String?
  /// `pending`, `completed` or `snoozed`.
  status: String?
  /// Unix seconds.
  date_created: Int?
  /// Unix seconds, if the user set a due date.
  date_due: Int?
  /// Unix seconds. Only for completed to-dos.
  date_completed: Int?
  /// When a snoozed to-do comes back, in Unix seconds.
  date_snoozed_until: Int?
  /// Where the to-do came from: `message`, `file`, `manual` or
  /// `salesforce_task`.
  source_type: String?
  /// The source message's channel. Only for a message's to-do.
  channel_id: String?
  /// The source message's timestamp. Only for a message's to-do.
  message_ts: String?
  /// Link to the source. Omitted for manual to-dos.
  permalink: String?
}

# `todo` is a Gleam keyword, so the field and the record have other names.
/// A response holding one to-do.
record TodoResponse {
  "todo" as item: TodoItem
}

method todos.create {
  response TodoResponse
}

method todos.list {
  args {
    status: TodoFilter
    sort_by: TodoSort
    sort_direction: TodoSortDirection
  }
  response {
    todos: List(TodoItem)?
    response_metadata: ResponseMetadata?
  }
}

method todos.update {
  args {
    status: TodoStatus
  }
  response TodoResponse
}

/// Which to-dos to list. Defaults to pending ones.
enum TodoFilter {
  pending as OnlyPending
  completed as OnlyCompleted
  snoozed as OnlySnoozed
  all as AllTodos
}

/// What to sort to-dos by. Defaults to the due date.
enum TodoSort {
  date_due as ByDateDue
  date_created as ByDateCreated
}

enum TodoSortDirection {
  asc as Ascending
  desc as Descending
}

/// The status to give a to-do. `snoozed` also needs `date_snoozed_until`.
enum TodoStatus {
  pending
  completed
  snoozed
}
