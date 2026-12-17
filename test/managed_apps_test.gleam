//// Manager apps: who may use a managed app, the workspaces it is granted on,
//// and the tokens an install returns.

import gleam/json
import gleam/option.{None, Some}
import slackline
import slackline/api/apps
import slackline/api/apps/managed_install
import slackline/api/apps/managed_permissions_set
import slackline/api/apps/managed_team_access_revoke

pub fn specific_users_are_sent_as_json_arrays_test() {
  let call =
    apps.managed_permissions_set(app_id: "A1", permissions: apps.SpecificUsers)
    |> managed_permissions_set.user_ids(["U00000001", "U00000002"])
    |> managed_permissions_set.usergroup_ids(["S00000001"])
  assert slackline.params(call)
    == [
      #("app_id", "A1"),
      #("permissions", "specific_users"),
      #("user_ids", "[\"U00000001\",\"U00000002\"]"),
      #("usergroup_ids", "[\"S00000001\"]"),
    ]
}

pub fn team_access_revoke_test() {
  let call =
    apps.managed_team_access_revoke(app_id: "A1", team_ids: [
      "T00000001",
      "T00000002",
    ])
    |> managed_team_access_revoke.exclude_future_workspaces(True)
  assert slackline.params(call)
    == [
      #("app_id", "A1"),
      #("team_ids", "[\"T00000001\",\"T00000002\"]"),
      #("exclude_future_workspaces", "true"),
    ]
}

pub fn managed_install_to_some_workspaces_test() {
  let call =
    apps.managed_install(app_id: "A1")
    |> managed_install.team_ids(["T00000001"])
    |> managed_install.request_approval(True)
  assert slackline.params(call)
    == [
      #("app_id", "A1"),
      #("team_ids", "[\"T00000001\"]"),
      #("request_approval", "true"),
    ]
}

pub fn managed_install_response_test() {
  // The docs example only has a bot token; the schema lists the rest.
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"app_id\":\"A12345678\",\"team_id\":\"T09QDJ16458\",\"team_ids\":[\"T09QDJ16458\"],\"signing_secret\":\"abc\",\"api_access_tokens\":{\"app_level_token\":\"xapp-1\",\"bot_access_token\":\"xoxb-1\",\"bot_refresh_token\":\"xoxe-1\",\"bot_token_expires_in\":43200,\"user_access_token\":\"xoxp-1\"}}",
      apps.managed_install_response_decoder(),
    )
  assert response.app_id == "A12345678"
  assert response.team_ids == Some(["T09QDJ16458"])
  assert response.signing_secret == Some("abc")
  let assert Some(tokens) = response.api_access_tokens
  assert tokens.bot_token_expires_in == Some(43_200)
  assert tokens.user_access_token == Some("xoxp-1")
  assert tokens.user_refresh_token == None
}

pub fn collaborators_list_test() {
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"collaborators\":[{\"user_id\":\"U12345678\"},{\"user_id\":\"U87654321\"}],\"response_metadata\":{\"next_cursor\":\"\"}}",
      apps.collaborators_list_response_decoder(),
    )
  assert response.collaborators
    == Some([
      apps.AppCollaborator("U12345678"),
      apps.AppCollaborator("U87654321"),
    ])
}
