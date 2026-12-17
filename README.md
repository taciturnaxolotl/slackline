<p align="center">
    <img src="https://l4.dunkirk.sh/i/Wdwiu5DGBIuc.svg" alt="slackline title graphic" />
</p>

Slackline is a slack api client for gleam that attempts to port most of [slack's api surface](https://docs.slack.dev) similar to projects like [slack-edge](https://github.com/slack-edge/slack-edge). This is still very beta so please do open an issue or send me an email if something isn't working properly! Also if you have opinions about how to make this more idiomatic I would love to hear!

```sh
gleam add slackline
```

## Usage

Every Web API method is a function in `slackline/api/<family>`. It takes the required arguments and gives you a `Call`, which you send with `slackline/httpc` on Erlang or `slackline/fetch` on JavaScript:

```gleam
import slackline
import slackline/api/chat
import slackline/httpc

let client = slackline.new("xoxb-your-token")

chat.post_message(channel: "C123", text: "hello from gleam!")
|> httpc.send(client)
```

Optional arguments live in a module named after the method:

```gleam
import slackline/api/chat/post_message

chat.post_message(channel: "C123", text: "deploy finished")
|> post_message.thread_ts(ts)
|> post_message.unfurl_links(False)
|> httpc.send(client)
```

### Block Kit

Blocks and elements take their required fields and a list of attributes, like Lustre does for HTML. An attribute that does not belong to the block will not compile.

```gleam
import slackline/block
import slackline/block/section
import slackline/element
import slackline/element/button

chat.post_message(channel: "C123", text: "deploy finished")
|> post_message.blocks([
  block.section(block.mrkdwn("*deploy finished* :rocket:"), [
    section.accessory(element.button("Logs", "logs", [button.url(logs_url)])),
  ]),
])
|> httpc.send(client)
```

Modals work the same way:

```gleam
import slackline/block/input
import slackline/view

view.modal(
  "Feedback",
  [
    block.input("Thoughts", element.plain_text_input("thoughts", []), [
      input.block_id("thoughts"),
    ]),
  ],
  [view.callback_id("feedback"), view.submit("Send")],
)
```

### Apps

`slackline/app` routes slash commands, actions, modal submissions and events to your handlers. Slack requires an `ack` within a three second timelimit, so put anything slow goes after `use <- app.ack_then`:

```gleam
import slackline/api/views
import slackline/api/views/open
import slackline/app
import slackline/event

app.new(signing_secret)
|> app.command("/feedback", fn(command) {
  use <- app.ack_then
  views.open(view: feedback_modal())
  |> open.trigger_id(command.trigger_id)
  |> httpc.send(client)
})
|> app.view_submission("feedback", fn(submission) {
  case view.input_text(submission.view, block_id: "thoughts", action_id: "thoughts") {
    Some("") | None -> app.errors([#("thoughts", "say something!")])
    Some(_) -> app.ack()
  }
})
|> app.on_event(fn(event, _delivery) {
  case event {
    event.AppMention(channel:, ..) -> {
      let _ = chat.post_message(channel:, text: "hi!") |> httpc.send(client)
      Nil
    }
    _ -> Nil
  }
})
```

Give `app.handle` the request from your HTTP server with its raw body. Send back `response`, then call `after()`. On Erlang, run it in a new process:

```gleam
let app.Handled(response:, after:) = app.handle(bot, request)
```

Like Bolt, `handle` and `handle_socket` skip events your app caused, such as its own messages, so a handler that posts cannot trigger itself. `app.include_own_events` turns that off.

Custom workflow steps route by `callback_id`. Finish each run with the short-lived token Slack sends with it:

```gleam
import slackline/api/functions

app.function("summarize", fn(execution) {
  let assert Some(token) = execution.token
  functions.complete_success(
    function_execution_id: execution.function_execution_id,
    outputs: dict.from_list([#("summary", value.String("all good"))]),
  )
  |> httpc.send(slackline.with_token(client, token))
})
```

For Slack's standardized app authentication, answer a `user_connection` event with `apps.user_connection_request_auth` and a `user_connection_status_requested` event with `apps.user_connection_update`. `block.auth_provider` shows a provider in a modal or Home tab of your own, and its clicks reach `app.action(block.auth_provider_connect, ..)` and `app.action(block.auth_provider_disconnect, ..)`.

`app.assistant_message` handles what a user writes in a thread of your AI app's split view. Handle `assistant_thread_started` and `assistant_thread_context_changed` with `on_event`, and answer with `assistant.threads_set_status` and friends or a `slackline/stream` reply.

### Socket Mode

Call `apps.connections_open()` with an app-level (`xapp-`) token. Connect any WebSocket client to the `url` it returns and then pass text frames back to the app:

```gleam
case app.handle_socket(bot, frame) {
  app.Send(frame: reply, after:) -> {
    send(reply)
    after()
  }
  app.Reconnect(_) -> reconnect()
  app.Ignore -> Nil
}
```

### Pagination

`httpc.fold_pages` returns `next_cursor` for folding:

```gleam
import slackline/api/conversations
import slackline/api/conversations/list as conversations_list

conversations.list()
|> conversations_list.limit(200)
|> httpc.fold_pages(
  client,
  from: [],
  with: fn(channels, page) { list.append(channels, option.unwrap(page.channels, [])) },
  metadata: fn(page) { page.response_metadata },
)
```

### Rate limits

A call Slack rate limits fails with `RateLimited(retry_after:)`. `httpc.retrying` (or `fetch.retrying`) runs it again after waiting that long, and also retries 5xx answers and failed connections, backing off from one second. A retried write can land twice if Slack accepted it before failing:

```gleam
use <- httpc.retrying(attempts: 3)
chat.post_message(channel:, text: "hi") |> httpc.send(client)
```

### File arguments

A few methods take file contents, such as `users.setPhoto` and the preview of `files.remote.add`. Their setters take a `slackline.FileUpload`, and the call is sent as `multipart/form-data`:

```gleam
import slackline/api/users
import slackline/api/users/set_photo

users.set_photo()
|> set_photo.image(slackline.FileUpload(
  filename: "avatar.png",
  content_type: "image/png",
  contents: png,
))
|> httpc.send(user_client)
```

To share files in a conversation, use `httpc.upload_files` (or `fetch.upload_files`). It runs Slack's three upload steps, `files.getUploadURLExternal`, the byte upload and `files.completeUploadExternal`, and shares every file in one message:

```gleam
import slackline/api/files/complete_upload_external

httpc.upload_files(client, [report], share: fn(call) {
  call
  |> complete_upload_external.channel_id(channel)
  |> complete_upload_external.initial_comment("this week's report")
})
```

Run the three steps yourself to set `alt_txt` or `snippet_type`, to upload now and share later, or to retry only the byte upload.

### Other Slack APIs

Calls to Slack's APIs outside the Web API go through the same `httpc.send`, `fetch.send`, `retrying` and `fold_pages`:

- `slackline/scim`: SCIM v2 users and groups (Business+ and Enterprise).
- `slackline/audit_logs`: audit events of an Enterprise organization.
- `slackline/status`: Slack's own status, no token needed.

```gleam
import slackline/audit_logs
import slackline/status

let assert Ok(now) = status.current() |> httpc.send(slackline.anonymous())

audit_logs.logs()
|> audit_logs.action(["user_login"])
|> audit_logs.limit(100)
|> httpc.send(org_owner_client)
```

### Streaming a reply

`slackline/stream` allows you to stream a agent reply to Slack with `stream/httpc` on Erlang or `stream/fetch` on JavaScript.

```gleam
import slackline/stream
import slackline/stream/httpc as reply

let assert Ok(r) =
  stream.new(client, channel: "C123")
  |> stream.in_thread(thread_ts)
  |> stream.to(user: "U123", team: "T123")
  |> reply.open

reply.title(r, "Fixing the flaky test")
reply.text(r, "Looking at the failing test")
let tests = stream.task("t1", "Run the tests", stream.Running)
reply.task(r, tests)
reply.text(r, "Looking at the failing test. It races the clock.")
reply.task(r, stream.Task(..tests, status: stream.Done, output: "24 passed"))

let assert Ok(finished) = reply.finish(r, closing: "Changed 1 file")
```

On JavaScript, `fetch.open` returns the reply directly, and `fetch.finish` returns a promise.

```gleam
import slackline/stream/fetch as reply

let r = stream.new(client, channel: "C123")
  |> stream.to(user:, team:)
  |> reply.open

reply.text(r, "Looking at the failing test")
use finished <- promise.await(reply.finish(r, closing: ""))
```

`text` should be passed the entire message and task additions will replace the given `id` with the new value.

A task can list the pages it read as `sources`, which Slack shows as links under it. To end a reply with blocks, such as a line of context or feedback buttons, use `finish_with`:

```gleam
reply.task(r, stream.Task(..tests, sources: [
  block.UrlSource(url: "https://docs.slack.dev/ai/", text: "docs.slack.dev"),
]))

reply.finish_with(r, closing: "Changed 1 file", blocks: [
  block.context([block.context_mrkdwn("3 steps · 24s")], []),
  block.context_actions(
    [
      block.feedback_buttons(
        action_id: "feedback",
        positive: block.feedback_button("Good", "up"),
        negative: block.feedback_button("Bad", "down"),
      ),
    ],
    [],
  ),
])
```

A press of either button reaches `app.action("feedback", ..)` as a `FeedbackButtonsAction` with that button's value. If Slack refuses the blocks, the reply ends without them and `blocks_refused` says why.

Slack only allows streamed messages to stay open for ten minutes and they must contain under 12,000 characters and 50 tasks. When a message hits either of those limits, slackline will close it, keeping the session marked as working, and continue in a new message. Text can't be changed once it has streamed.

Each of those messages shows its own plan, so a long run stacks up several. To keep one, pass `one_plan` a title for a row that stands in for the earlier tasks:

```gleam
stream.new(client, channel: "C123")
|> stream.one_plan(fn(count) { int.to_string(count) <> " earlier steps" })
```

Once a later message shows tasks, the message before it is cut down to its text with `chat.update`, or deleted if it had none, and the new plan opens with that row. If Slack refuses the cut, the earlier plan stays.

If Slack will refuse to stream, for example because the reply has no recipient or the app doesn't have the proper scopes, the reply falls back to a plan card and plain messages. `finish` then will return the error in `problem`. 

---

The canonical repo for this is hosted on tangled over at [`https://tangled.org/dunkirk.sh/slackline`](https://tangled.org/dunkirk.sh/slackline)

## Development

Most of `src/` is generated from the Slack docs and annotated with schema specs in `spec/` which describe the types and methods generated by `codegen/`:

```sh
cd codegen
gleam run -m slackline_codegen/docs fetch     # download the docs and the json behind each method page
gleam run -m slackline_codegen/docs extract   # rebuild spec/methods.json
gleam run -m slackline_codegen/generate       # regenerate src/ from spec/
```

Then run `gleam test` and `gleam test --target javascript` from the root. `spec/README.md` contains the spec language and the modelling rules.

`live/` can run slackline with a slack app to test that the calls havent changed without docs updates: read and write calls, the Events API, interactivity and Socket Mode. See `live/README.md`.

<p align="center">
    <img src="https://raw.githubusercontent.com/taciturnaxolotl/carriage/main/.github/images/line-break.svg" />
</p>

<p align="center">
    <i><code>&copy; 2026-present <a href="https://dunkirk.sh">Kieran Klukas</a></code></i>
</p>

<p align="center">
    <a href="https://tangled.org/dunkirk.sh/slackline/blob/main/LICENSE.md"><img src="https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=MIT&logoColor=d9e0ee&colorA=363a4f&colorB=b7bdf8"/></a>
</p>
