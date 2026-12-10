//// To-dos. The method pages have no response examples, so this one follows
//// their schema.

import gleam/json
import gleam/option.{None, Some}
import slackline
import slackline/api/todos
import slackline/api/todos/list as todos_list
import slackline/api/todos/update

pub fn todo_test() {
  let assert Ok(todos.TodoResponse(item: todos.TodoItem(
    id: "Td1",
    status: Some("snoozed"),
    source_type: Some("message"),
    channel_id: Some("C1"),
    date_due: None,
    ..,
  ))) =
    json.parse(
      "{\"ok\":true,\"todo\":{\"id\":\"Td1\",\"title\":\"Reply to Ana\",\"status\":\"snoozed\",\"date_created\":1796000000,\"date_snoozed_until\":1796086400,\"source_type\":\"message\",\"channel_id\":\"C1\",\"message_ts\":\"1796000000.000100\",\"permalink\":\"https://example.slack.com/archives/C1/p1796000000000100\"}}",
      todos.todo_response_decoder(),
    )
}

pub fn todo_calls_test() {
  let listing =
    todos.list()
    |> todos_list.status(todos.AllTodos)
    |> todos_list.sort_by(todos.ByDateCreated)
    |> todos_list.sort_direction(todos.Descending)
  assert slackline.params(listing)
    == [
      #("status", "all"),
      #("sort_by", "date_created"),
      #("sort_direction", "desc"),
    ]
  let snooze =
    todos.update(todo_id: "Td1")
    |> update.status(todos.Snoozed)
    |> update.date_snoozed_until(1_796_086_400)
  assert slackline.params(snooze)
    == [
      #("todo_id", "Td1"),
      #("status", "snoozed"),
      #("date_snoozed_until", "1796086400"),
    ]
}
