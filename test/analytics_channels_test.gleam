//// Channel analytics: per-day activity and the metadata to join it with.

import gleam/json
import gleam/list
import gleam/option.{None, Some}
import slackline
import slackline/api/admin/analytics
import slackline/api/admin/analytics/channels_activity
import slackline/api/admin/analytics/channels_metadata

pub fn activity_params_test() {
  let call =
    analytics.channels_activity()
    |> channels_activity.date("2026-09-30")
    |> channels_activity.privacy(analytics.AllChannels)
    |> channels_activity.channel_ids(["C0123ABCD", "C0456EFGH"])
  assert slackline.params(call)
    == [
      #("date", "2026-09-30"),
      #("privacy", "all"),
      #("channel_ids", "C0123ABCD,C0456EFGH"),
    ]
}

pub fn metadata_params_test() {
  let call =
    analytics.channels_metadata()
    |> channels_metadata.privacy(analytics.PrivateChannels)
    |> channels_metadata.query("launch")
  assert slackline.params(call)
    == [#("privacy", "private"), #("query", "launch")]
}

pub fn activity_with_huddles_test() {
  // The usage notes say Enterprise plans also get `huddle_count`.
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"date\":\"2026-09-30\",\"channels\":[{\"channel_id\":\"C0123ABCD\",\"message_count\":0,\"huddle_count\":3}],\"total_count\":1}",
      analytics.channels_activity_response_decoder(),
    )
  let assert Some([channel]) = response.channels
  assert channel.huddle_count == Some(3)
  assert response.response_metadata == None
}

pub fn metadata_without_counts_test() {
  // A channel with no data for the day has no member counts.
  let assert Ok(response) =
    json.parse(
      "{\"ok\":true,\"date\":\"2026-09-30\",\"channels\":[{\"channel_id\":\"C1\",\"name\":\"new\",\"is_private\":true}],\"total_count\":1}",
      analytics.channels_metadata_response_decoder(),
    )
  let assert Some(channels) = response.channels
  let assert Ok(channel) = list.first(channels)
  assert channel.total_member_count == None
  assert channel.is_private == Some(True)
}
