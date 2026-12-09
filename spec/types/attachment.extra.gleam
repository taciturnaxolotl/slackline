import gleam/option.{None}

/// An attachment with nothing set, to fill in with a record update:
/// `Attachment(..attachment.new(), color: Some("#36a64f"))`.
pub fn new() -> Attachment {
  Attachment(
    blocks: None,
    color: None,
    fallback: None,
    callback_id: None,
    actions: None,
    attachment_type: None,
    author_name: None,
    author_link: None,
    author_icon: None,
    title: None,
    title_link: None,
    pretext: None,
    text: None,
    fields: None,
    image_url: None,
    thumb_url: None,
    footer: None,
    footer_icon: None,
    ts: None,
    mrkdwn_in: None,
    id: None,
    thumb_width: None,
    thumb_height: None,
    service_name: None,
    is_msg_unfurl: None,
    is_share: None,
    is_thread_root_unfurl: None,
    is_reply_unfurl: None,
    author_id: None,
    author_subname: None,
    channel_id: None,
    channel_team: None,
    from_url: None,
    original_url: None,
    files: None,
  )
}
