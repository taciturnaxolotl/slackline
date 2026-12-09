//// Attachment examples from the legacy messaging docs, a round trip with
//// blocks inside an attachment, and the attachments Slack adds for forwarded
//// and unfurled messages, captured live with their ids replaced.

import gleam/dynamic/decode
import gleam/json
import gleam/option.{None, Some}
import known
import slackline/attachment.{type Attachment, Attachment}
import slackline/block
import slackline/file
import slackline/message

/// Decodes attachments and checks that nothing fell into a catch-all
/// variant.
fn decodes(text: String) -> List(Attachment) {
  let assert Ok(decoded) =
    json.parse(text, decode.list(attachment.attachment_decoder()))
  assert known.attachments(decoded)
  decoded
}

pub fn legacy_adding_menus_to_messages_0_0_test() {
  decodes(
    "[{\"text\": \"Choose a game to play\", \"fallback\": \"If you could read this message, you'd be choosing something fun to do right now.\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"callback_id\": \"game_selection\", \"actions\": [{\"name\": \"games_list\", \"text\": \"Pick a game...\", \"type\": \"select\", \"options\": [{\"text\": \"Hearts\", \"value\": \"hearts\"}, {\"text\": \"Bridge\", \"value\": \"bridge\"}, {\"text\": \"Checkers\", \"value\": \"checkers\"}, {\"text\": \"Chess\", \"value\": \"chess\"}, {\"text\": \"Poker\", \"value\": \"poker\"}, {\"text\": \"Falken's Maze\", \"value\": \"maze\"}, {\"text\": \"Global Thermonuclear War\", \"value\": \"war\"}]}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_1_0_test() {
  decodes(
    "[{\"callback_id\": \"game_selection\", \"fallback\": \"Upgrade your Slack client to use messages like these.\", \"id\": 1, \"color\": \"3AA3E3\", \"actions\": [{\"name\": \"games_list\", \"text\": \"Pick a game...\", \"type\": \"select\", \"options\": [{\"text\": \"Chess\", \"value\": \"chess\"}, {\"text\": \"Falken's Maze\", \"value\": \"maze\"}, {\"text\": \"Global Thermonuclear War\", \"value\": \"war\"}]}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_2_0_test() {
  decodes(
    "[{\"text\": \"Who wins the lifetime supply of chocolate?\", \"fallback\": \"You could be telling the computer exactly what it can do with a lifetime supply of chocolate.\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"callback_id\": \"select_simple_1234\", \"actions\": [{\"name\": \"winners_list\", \"text\": \"Who should win?\", \"type\": \"select\", \"data_source\": \"users\"}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_3_0_test() {
  decodes(
    "[{\"fallback\": \"Upgrade your Slack client to use messages like these.\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"callback_id\": \"select_simple_1234\", \"actions\": [{\"name\": \"channels_list\", \"text\": \"Which channel changed your life this week?\", \"type\": \"select\", \"data_source\": \"channels\"}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_4_0_test() {
  decodes(
    "[{\"fallback\": \"Upgrade your Slack client to use messages like these.\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"callback_id\": \"conversations_123\", \"actions\": [{\"name\": \"conversations_list\", \"text\": \"Who did you talk to last?\", \"type\": \"select\", \"data_source\": \"conversations\"}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_5_0_test() {
  decodes(
    "[{\"callback_id\": \"select_simple_1234\", \"fallback\": \"Upgrade your Slack client to use messages like these.\", \"id\": 1, \"color\": \"3AA3E3\", \"actions\": [{\"id\": \"1\", \"name\": \"channels_list\", \"text\": \"Which channel changed your life this week?\", \"type\": \"select\", \"data_source\": \"channels\"}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_6_0_test() {
  decodes(
    "[{\"fallback\": \"Upgrade your Slack client to use messages like these.\", \"color\": \"3AA3E3\", \"attachment_type\": \"default\", \"callback_id\": \"select_remote_1234\", \"actions\": [{\"name\": \"bugs_list\", \"text\": \"Which random bug do you want to resolve?\", \"type\": \"select\", \"data_source\": \"external\", \"min_query_length\": 3}]}]",
  )
}

pub fn legacy_adding_menus_to_messages_10_0_test() {
  decodes(
    "[{\"callback_id\": \"select_simple_1234\", \"actions\": [{\"name\": \"games_list\", \"text\": \"Pick a game...\", \"type\": \"select\", \"options\": [{\"text\": \"Chess\", \"value\": \"chess\"}, {\"text\": \"Falken's Maze\", \"value\": \"maze\"}, {\"text\": \"Thermonuclear War\", \"value\": \"war\"}], \"selected_options\": [{\"text\": \"Falken's Maze\", \"value\": \"maze\"}]}]}]",
  )
}

pub fn legacy_interactive_message_field_guide_3_0_test() {
  decodes(
    "[{\"callback_id\": \"select_simple_1234\", \"fallback\": \"Upgrade your Slack client to use messages like these.\", \"id\": 1, \"color\": \"3AA3E3\", \"actions\": [{\"id\": \"1\", \"name\": \"channels_list\", \"text\": \"Which channel changed your life this week?\", \"type\": \"select\", \"data_source\": \"channels\"}]}]",
  )
}

pub fn legacy_making_messages_interactive_2_0_test() {
  decodes(
    "[{\"callback_id\": \"pick_channel_for_fun\", \"text\": \"Choose a channel\", \"id\": 1, \"color\": \"2b72cb\", \"actions\": [{\"id\": \"1\", \"name\": \"channel_list\", \"text\": \"Public channels\", \"type\": \"select\", \"data_source\": \"channels\"}], \"fallback\": \"Choose a channel\"}]",
  )
}

pub fn legacy_message_buttons_0_0_test() {
  decodes(
    "[{\"text\": \"Choose a game to play\", \"fallback\": \"You are unable to choose a game\", \"callback_id\": \"wopr_game\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"actions\": [{\"name\": \"game\", \"text\": \"Chess\", \"type\": \"button\", \"value\": \"chess\"}, {\"name\": \"game\", \"text\": \"Falken's Maze\", \"type\": \"button\", \"value\": \"maze\"}, {\"name\": \"game\", \"text\": \"Thermonuclear War\", \"style\": \"danger\", \"type\": \"button\", \"value\": \"war\", \"confirm\": {\"title\": \"Are you sure?\", \"text\": \"Wouldn't you prefer a good game of chess?\", \"ok_text\": \"Yes\", \"dismiss_text\": \"No\"}}]}]",
  )
}

pub fn legacy_message_buttons_1_0_test() {
  decodes(
    "[{\"title\": \"The Further Adventures of Slackbot\", \"fields\": [{\"title\": \"Volume\", \"value\": \"1\", \"short\": true}, {\"title\": \"Issue\", \"value\": \"3\", \"short\": true}], \"author_name\": \"Stanford S. Strickland\", \"author_icon\": \"http://a.slack-edge.com/7f18/img/api/homepage_custom_integrations-2x.png\", \"image_url\": \"http://i.imgur.com/OJkaVOI.jpg?1\"}, {\"title\": \"Synopsis\", \"text\": \"After @episod pushed exciting changes to a devious new branch back in Issue 1, Slackbot notifies @don about an unexpected deploy...\"}, {\"fallback\": \"Would you recommend it to customers?\", \"title\": \"Would you recommend it to customers?\", \"callback_id\": \"comic_1234_xyz\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"actions\": [{\"name\": \"recommend\", \"text\": \"Recommend\", \"type\": \"button\", \"value\": \"recommend\"}, {\"name\": \"no\", \"text\": \"No\", \"type\": \"button\", \"value\": \"bad\"}]}]",
  )
}

pub fn legacy_message_buttons_2_0_test() {
  decodes(
    "[{\"title\": \"The Further Adventures of Slackbot\", \"fields\": [{\"title\": \"Volume\", \"value\": \"1\", \"short\": true}, {\"title\": \"Issue\", \"value\": \"3\", \"short\": true}], \"author_name\": \"Stanford S. Strickland\", \"author_icon\": \"https://api.slack.com/img/api/homepage_custom_integrations-2x.png\", \"image_url\": \"http://i.imgur.com/OJkaVOI.jpg?1\"}, {\"title\": \"Synopsis\", \"text\": \"After @episod pushed exciting changes to a devious new branch back in Issue 1, Slackbot notifies @don about an unexpected deploy...\"}, {\"fallback\": \"Would you recommend it to customers?\", \"title\": \"Would you recommend it to customers?\", \"callback_id\": \"comic_1234_xyz\", \"color\": \"#3AA3E3\", \"attachment_type\": \"default\", \"actions\": [{\"name\": \"recommend\", \"text\": \"Recommend\", \"type\": \"button\", \"value\": \"recommend\"}, {\"name\": \"no\", \"text\": \"No\", \"type\": \"button\", \"value\": \"bad\"}]}]",
  )
}

pub fn legacy_secondary_message_attachments_0_0_test() {
  decodes(
    "[{\"mrkdwn_in\": [\"text\"], \"color\": \"#36a64f\", \"pretext\": \"Optional pre-text that appears above the attachment block\", \"author_name\": \"author_name\", \"author_link\": \"http://flickr.com/bobby/\", \"author_icon\": \"https://placeimg.com/16/16/people\", \"title\": \"title\", \"title_link\": \"https://docs.slack.dev/\", \"text\": \"Optional `text` that appears within the attachment\", \"fields\": [{\"title\": \"A field's title\", \"value\": \"This field's value\", \"short\": false}, {\"title\": \"A short field's title\", \"value\": \"A short field's value\", \"short\": true}, {\"title\": \"A second short field's title\", \"value\": \"A second short field's value\", \"short\": true}], \"thumb_url\": \"http://placekitten.com/g/200/200\", \"footer\": \"footer\", \"footer_icon\": \"https://platform.slack-edge.com/img/default_application_icon.png\", \"ts\": 123456789}]",
  )
}

pub fn string_ts_test() {
  let assert [
    Attachment(ts: Some(attachment.StringTs("1481579582.000003")), ..),
  ] = decodes("[{\"ts\":\"1481579582.000003\",\"text\":\"hi\"}]")
}

pub fn attachment_with_blocks_round_trip_test() {
  let value =
    Attachment(
      ..attachment.new(),
      blocks: Some([block.section(block.mrkdwn("*inside*"), [])]),
      color: Some("#36a64f"),
      fallback: Some("inside"),
      fields: Some([
        attachment.AttachmentField(
          title: Some("Priority"),
          value: Some("High"),
          short: Some(True),
        ),
      ]),
      ts: Some(attachment.IntTs(123_456_789)),
      mrkdwn_in: Some(["text"]),
    )
  let assert Ok(decoded) =
    json.parse(
      json.to_string(attachment.attachment_to_json(value)),
      attachment.attachment_decoder(),
    )
  let assert True = decoded == value
}

/// A message forwarded with a comment, from `conversations.history`.
const forwarded_message =
  "{\"user\":\"U0PERSON001\",\"type\":\"message\",\"ts\":\"1796775018.569889\",\"client_msg_id\":\"759f4399-d6c4-45b5-af68-a0040d65f8a2\",\"text\":\"forward A: am i in?\",\"team\":\"T0123456789\",\"attachments\":[{\"fallback\":\"[December 8th, 2026 7:07 PM] slackline_test: slackline capture: source message with a <https://example.com/pass|link>, *bold* &amp; an <@U0PERSON001> mention\\nsecond line\",\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"gOR\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"slackline capture: source message with a \"},{\"type\":\"link\",\"url\":\"https://example.com/pass\",\"text\":\"link\"},{\"type\":\"text\",\"text\":\", \"},{\"type\":\"text\",\"text\":\"bold\",\"style\":{\"bold\":true}},{\"type\":\"text\",\"text\":\" & an \"},{\"type\":\"user\",\"user_id\":\"U0PERSON001\"},{\"type\":\"text\",\"text\":\" mention\\nsecond line\"}]}]}],\"author_id\":\"U0BOTUSER01\",\"author_subname\":\"slackline_test\",\"is_msg_unfurl\":true,\"is_thread_root_unfurl\":true,\"ts\":\"1796774866.896689\",\"channel_id\":\"C0CHANNEL01\",\"channel_team\":\"T0123456789\",\"text\":\"slackline capture: source message with a <https://example.com/pass|link>, *bold* &amp; an <@U0PERSON001> mention\\nsecond line\",\"author_name\":\"slackline test\",\"author_icon\":\"https://a.slack-edge.com/80588/img/plugins/app/bot_48.png\",\"author_link\":\"https://example.slack.com/services/B0BOTID0001\",\"mrkdwn_in\":[\"text\"],\"color\":\"D0D0D0\",\"is_share\":true,\"from_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774866896689?thread_ts=1796774866.896689&cid=C0CHANNEL01\",\"id\":1,\"footer\":\"Thread in Slack Conversation\"}],\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"MqRZo\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"forward A: am i in?\"}]}]}]}"

/// The attachments of a message with a file, forwarded without a comment.
const forwarded_file =
  "[{\"fallback\":\"[December 8th, 2026 7:07 PM] slackline_test: slackline capture: source message with a file\",\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"8Md\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"slackline capture: source message with a file\"}]}]}],\"author_id\":\"U0BOTUSER01\",\"author_subname\":\"slackline_test\",\"is_msg_unfurl\":true,\"ts\":\"1796774867.631759\",\"channel_id\":\"C0CHANNEL01\",\"channel_team\":\"T0123456789\",\"text\":\"slackline capture: source message with a file\",\"author_name\":\"slackline test\",\"author_icon\":\"https://a.slack-edge.com/80588/img/plugins/app/bot_48.png\",\"author_link\":\"https://example.slack.com/services/B0BOTID0001\",\"mrkdwn_in\":[\"text\"],\"files\":[{\"id\":\"F0FILEID001\",\"created\":1796774867,\"timestamp\":1796774867,\"mimetype\":\"text/plain\",\"filetype\":\"text\",\"pretty_type\":\"Plain Text\",\"user\":\"U0BOTUSER01\",\"user_team\":\"T0123456789\",\"editable\":true,\"size\":29,\"mode\":\"snippet\",\"is_external\":false,\"external_type\":\"\",\"is_public\":true,\"public_url_shared\":false,\"display_as_bot\":false,\"username\":\"\",\"name\":\"capture.txt\",\"title\":\"capture.txt\",\"is_modified_by_ai\":false,\"url_private\":\"https://files.slack.com/files-pri/T0123456789-F0FILEID001/capture.txt\",\"url_private_download\":\"https://files.slack.com/files-pri/T0123456789-F0FILEID001/download/capture.txt\",\"permalink\":\"https://example.slack.com/files/U0BOTUSER01/F0FILEID001/capture.txt\",\"permalink_public\":\"https://slack-files.com/T0123456789-F0FILEID001-0123456789\",\"edit_link\":\"https://example.slack.com/files/U0BOTUSER01/F0FILEID001/capture.txt/edit\",\"preview\":\"hello from slackline capture\\n\",\"preview_highlight\":\"<div class=\\\"CodeMirror cm-s-default CodeMirrorServer\\\">\\n<div class=\\\"CodeMirror-code\\\">\\n<div><pre>hello from slackline capture</pre></div>\\n<div><pre></pre></div>\\n</div>\\n</div>\\n\",\"lines\":2,\"lines_more\":0,\"preview_is_truncated\":false,\"comments_count\":0,\"is_starred\":false,\"skipped_shares\":true,\"has_rich_preview\":false,\"file_access\":\"visible\"}],\"color\":\"D0D0D0\",\"is_share\":true,\"from_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774867631759\",\"id\":1,\"footer\":\"Slack Conversation\"}]"

/// The attachments Slack added for links to a thread's first message, to a
/// reply in it, and to a message with a file.
const unfurled_root =
  "[{\"fallback\":\"[December 8th, 2026 4:07 PM] slackline_test: slackline capture: source message with a <https://example.com/pass|link>, *bold* &amp; an <@U0PERSON001> mention\\nsecond line\",\"from_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774866896689?thread_ts=1796774866.896689&cid=C0CHANNEL01\",\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"25jZ\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"slackline capture: source message with a \"},{\"type\":\"link\",\"url\":\"https://example.com/pass\",\"text\":\"link\"},{\"type\":\"text\",\"text\":\", \"},{\"type\":\"text\",\"text\":\"bold\",\"style\":{\"bold\":true}},{\"type\":\"text\",\"text\":\" & an \"},{\"type\":\"user\",\"user_id\":\"U0PERSON001\"},{\"type\":\"text\",\"text\":\" mention\\nsecond line\"}]}]}],\"author_id\":\"U0BOTUSER01\",\"author_subname\":\"slackline_test\",\"is_msg_unfurl\":true,\"is_thread_root_unfurl\":true,\"ts\":\"1796774866.896689\",\"channel_id\":\"C0CHANNEL01\",\"channel_team\":\"T0123456789\",\"text\":\"slackline capture: source message with a <https://example.com/pass|link>, *bold* &amp; an <@U0PERSON001> mention\\nsecond line\",\"author_name\":\"slackline test\",\"author_icon\":\"https://a.slack-edge.com/80588/img/plugins/app/bot_48.png\",\"author_link\":\"https://example.slack.com/services/B0BOTID0001\",\"mrkdwn_in\":[\"text\"],\"original_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774866896689?thread_ts=1796774866.896689&cid=C0CHANNEL01\",\"id\":1,\"footer\":\"Thread in Slack Conversation\"}]"

const unfurled_reply =
  "[{\"fallback\":\"[December 8th, 2026 4:07 PM] slackline_test: slackline capture: a reply in the thread\",\"from_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774867029759?thread_ts=1796774866.896689&cid=C0CHANNEL01\",\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"kgXS\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"slackline capture: a reply in the thread\"}]}]}],\"author_id\":\"U0BOTUSER01\",\"author_subname\":\"slackline_test\",\"is_msg_unfurl\":true,\"ts\":\"1796774867.029759\",\"channel_id\":\"C0CHANNEL01\",\"channel_team\":\"T0123456789\",\"is_reply_unfurl\":true,\"text\":\"slackline capture: a reply in the thread\",\"author_name\":\"slackline test\",\"author_icon\":\"https://a.slack-edge.com/80588/img/plugins/app/bot_48.png\",\"author_link\":\"https://example.slack.com/services/B0BOTID0001\",\"mrkdwn_in\":[\"text\"],\"original_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774867029759?thread_ts=1796774866.896689&cid=C0CHANNEL01\",\"id\":1,\"footer\":\"Thread in Slack Conversation\"}]"

const unfurled_file =
  "[{\"fallback\":\"[December 8th, 2026 4:07 PM] slackline_test: slackline capture: source message with a file\",\"from_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774867631759\",\"blocks\":[{\"type\":\"rich_text\",\"block_id\":\"REeu\",\"elements\":[{\"type\":\"rich_text_section\",\"elements\":[{\"type\":\"text\",\"text\":\"slackline capture: source message with a file\"}]}]}],\"author_id\":\"U0BOTUSER01\",\"author_subname\":\"slackline_test\",\"is_msg_unfurl\":true,\"ts\":\"1796774867.631759\",\"channel_id\":\"C0CHANNEL01\",\"channel_team\":\"T0123456789\",\"text\":\"slackline capture: source message with a file\",\"author_name\":\"slackline test\",\"author_icon\":\"https://a.slack-edge.com/80588/img/plugins/app/bot_48.png\",\"author_link\":\"https://example.slack.com/services/B0BOTID0001\",\"mrkdwn_in\":[\"text\"],\"files\":[{\"id\":\"F0FILEID001\",\"created\":1796774867,\"timestamp\":1796774867,\"mimetype\":\"text/plain\",\"filetype\":\"text\",\"pretty_type\":\"Plain Text\",\"user\":\"U0BOTUSER01\",\"user_team\":\"T0123456789\",\"editable\":true,\"size\":29,\"mode\":\"snippet\",\"is_external\":false,\"external_type\":\"\",\"is_public\":true,\"public_url_shared\":false,\"display_as_bot\":false,\"username\":\"\",\"name\":\"capture.txt\",\"title\":\"capture.txt\",\"is_modified_by_ai\":false,\"url_private\":\"https://files.slack.com/files-pri/T0123456789-F0FILEID001/capture.txt\",\"url_private_download\":\"https://files.slack.com/files-pri/T0123456789-F0FILEID001/download/capture.txt\",\"permalink\":\"https://example.slack.com/files/U0BOTUSER01/F0FILEID001/capture.txt\",\"permalink_public\":\"https://slack-files.com/T0123456789-F0FILEID001-0123456789\",\"edit_link\":\"https://example.slack.com/files/U0BOTUSER01/F0FILEID001/capture.txt/edit\",\"preview\":\"hello from slackline capture\\n\",\"preview_highlight\":\"<div class=\\\"CodeMirror cm-s-default CodeMirrorServer\\\">\\n<div class=\\\"CodeMirror-code\\\">\\n<div><pre>hello from slackline capture</pre></div>\\n<div><pre></pre></div>\\n</div>\\n</div>\\n\",\"lines\":2,\"lines_more\":0,\"preview_is_truncated\":false,\"comments_count\":0,\"is_starred\":false,\"skipped_shares\":true,\"has_rich_preview\":false,\"file_access\":\"visible\"}],\"original_url\":\"https://example.slack.com/archives/C0CHANNEL01/p1796774867631759\",\"id\":1,\"footer\":\"Slack Conversation\"}]"

pub fn forwarded_message_test() {
  // The comment is the message's `text`; what was forwarded is the attachment.
  let assert Ok(message.Message(
    text: Some("forward A: am i in?"),
    attachments: Some([forwarded]),
    files: None,
    ..,
  )) = json.parse(forwarded_message, message.message_decoder())
  let assert Attachment(
    is_share: Some(True),
    is_msg_unfurl: Some(True),
    is_thread_root_unfurl: Some(True),
    is_reply_unfurl: None,
    author_id: Some("U0BOTUSER01"),
    author_name: Some("slackline test"),
    author_subname: Some("slackline_test"),
    channel_id: Some("C0CHANNEL01"),
    channel_team: Some("T0123456789"),
    from_url: Some(
      "https://example.slack.com/archives/C0CHANNEL01/p1796774866896689?thread_ts=1796774866.896689&cid=C0CHANNEL01",
    ),
    original_url: None,
    footer: Some("Thread in Slack Conversation"),
    ts: Some(attachment.StringTs("1796774866.896689")),
    blocks: Some([_]),
    files: None,
    ..,
  ) = forwarded
}

pub fn forwarded_file_test() {
  let assert [
    Attachment(
      is_share: Some(True),
      is_thread_root_unfurl: None,
      footer: Some("Slack Conversation"),
      files: Some([
        file.File(
          id: Some("F0FILEID001"),
          name: Some("capture.txt"),
          mimetype: Some("text/plain"),
          ..,
        ),
      ]),
      ..,
    ) as forwarded,
  ] = decodes(forwarded_file)
  let assert Ok(again) =
    json.parse(
      json.to_string(attachment.attachment_to_json(forwarded)),
      attachment.attachment_decoder(),
    )
  assert again == forwarded
}

pub fn unfurled_message_test() {
  // An unfurled link is no share, and keeps the link as it was written.
  let assert [
    Attachment(
      is_share: None,
      is_msg_unfurl: Some(True),
      is_thread_root_unfurl: Some(True),
      original_url: Some(_),
      from_url: Some(_),
      ..,
    ),
  ] = decodes(unfurled_root)
  let assert [
    Attachment(
      is_share: None,
      is_reply_unfurl: Some(True),
      is_thread_root_unfurl: None,
      ..,
    ),
  ] = decodes(unfurled_reply)
  let assert [
    Attachment(
      is_share: None,
      files: Some([file.File(name: Some("capture.txt"), ..)]),
      ..,
    ),
  ] = decodes(unfurled_file)
}
