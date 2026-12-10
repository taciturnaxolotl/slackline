//// Standardized app authentication: the provider a connect modal shows and
//// the calls that report who is connected.

import gleam/json
import gleam/option.{Some}
import slackline
import slackline/api/apps
import slackline/api/apps/user_connection_bulk_update
import slackline/api/apps/user_connection_request_auth
import slackline/block

pub fn a_provider_is_sent_without_the_block_s_type_test() {
  let call =
    apps.auth_provider(value: "github", name: "GitHub", is_connected: False)
    |> apps.user_connection_request_auth
    |> user_connection_request_auth.trigger_id("123.456")
  assert slackline.params(call)
    == [
      #(
        "primary_provider",
        "{\"value\":\"github\",\"name\":{\"type\":\"plain_text\",\"text\":\"GitHub\"},\"is_connected\":false}",
      ),
      #("trigger_id", "123.456"),
    ]
}

pub fn a_provider_is_the_same_connection_as_a_block_test() {
  let provider =
    apps.AuthProvider(
      ..apps.auth_provider(value: "github", name: "GitHub", is_connected: True),
      connected_identity: Some(block.plain_text("@krn")),
    )
  assert json.to_string(block.block_to_json(apps.auth_provider_block(provider)))
    == "{\"type\":\"auth_provider\",\"value\":\"github\",\"name\":{\"type\":\"plain_text\",\"text\":\"GitHub\"},\"is_connected\":true,\"connected_identity\":{\"type\":\"plain_text\",\"text\":\"@krn\"}}"
}

pub fn user_ids_are_joined_by_commas_test() {
  // What Slack took live.
  let call =
    apps.user_connection_bulk_update()
    |> user_connection_bulk_update.connected_user_ids(["U1", "U2"])
  assert slackline.params(call) == [#("connected_user_ids", "U1,U2")]
}
