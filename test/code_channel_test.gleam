//// Code channels: the PR status an app sets and the views a channel holds.

import gleam/json
import gleam/option.{None, Some}
import slackline
import slackline/api/agents
import slackline/api/agents/conversations_set_properties
import slackline/api/agents/conversations_set_view

fn status(pr_status: agents.PrStatus) -> List(#(String, String)) {
  agents.conversations_set_properties(channel_id: "C1")
  |> conversations_set_properties.code_channel(agents.CodeChannelProperties(
    context_bar_items: None,
    summary_message: None,
    pr_status: Some(pr_status),
  ))
  |> slackline.params
}

pub fn pr_status_test() {
  assert status(agents.PrDraft)
    == [#("channel_id", "C1"), #("code_channel", "{\"pr_status\":\"draft\"}")]
  // An empty status clears it; before, it meant a draft.
  assert status(agents.PrCleared)
    == [#("channel_id", "C1"), #("code_channel", "{\"pr_status\":\"\"}")]
}

pub fn pull_request_view_test() {
  let call =
    agents.conversations_set_view(channel_id: "C1")
    |> conversations_set_view.type_(agents.PullRequestView)
    |> conversations_set_view.view_key("borant/billing#42")
    |> conversations_set_view.pr_url(
      "https://github.com/borant/billing/pull/42",
    )
  assert slackline.params(call)
    == [
      #("channel_id", "C1"),
      #("type", "pull_request"),
      #("view_key", "borant/billing#42"),
      #("pr_url", "https://github.com/borant/billing/pull/42"),
    ]

  // The docs' listViews example: every view is in `session_views`.
  let assert Ok(agents.ConversationsListViewsResponse(
    session_views: Some(views),
    ..,
  )) =
    json.parse(
      "{\"ok\":true,\"views\":[],\"session_views\":[{\"view_id\":\"code\",\"type\":\"diff\",\"file_id\":\"F0123456790\",\"content_version\":2,\"date_added\":1794500100},{\"view_id\":\"Ct0123456790\",\"type\":\"pull_request\",\"view_key\":\"borant/billing#42\",\"name\":\"Migrate billing cron\",\"pr_url\":\"https://github.com/borant/billing/pull/42\",\"owner_bot_user_id\":\"U0123456789\",\"content_version\":1,\"date_added\":1794500200}]}",
      agents.conversations_list_views_response_decoder(),
    )
  let assert [
    agents.AgentSessionView(view_id: "code", pr_url: None, ..),
    agents.AgentSessionView(
      pr_url: Some("https://github.com/borant/billing/pull/42"),
      owner_bot_user_id: Some("U0123456789"),
      ..,
    ),
  ] = views
}
