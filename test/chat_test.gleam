//// chat responses beyond the docs examples.

import gleam/json
import gleam/option.{None, Some}
import slackline/api/chat

pub fn split_message_lists_every_timestamp_test() {
  // The schema lists `split_message_timestamps`; no example shows it.
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"channel\":\"C1\",\"ts\":\"1700000000.000100\",\"split_message_timestamps\":[\"1700000000.000100\",\"1700000000.000200\"]}",
      chat.post_message_response_decoder(),
    )
  assert response.split_message_timestamps
    == Some(["1700000000.000100", "1700000000.000200"])
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"channel\":\"C1\",\"ts\":\"1700000000.000100\"}",
      chat.post_message_response_decoder(),
    )
  assert response.split_message_timestamps == None
}
