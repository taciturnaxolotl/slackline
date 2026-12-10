//// Slackbot: its skills and skill sets, and the feedback and traces an
//// org's admins can read.
module slackline/api/slackbot

/// An app (MCP server) a skill needs.
record SkillMcpServer {
  /// Kind of server: `app`, `salesforce` or a built-in service type.
  service_type: String?
  /// ID of the app providing the server. Present for app servers.
  app_id: String?
  /// ID of the MCP server. Present for app servers.
  server_id: String?
  /// Present for Salesforce servers.
  permission_namespace: String?
  /// Name of the app.
  display_name: String?
  /// Whether the server is available to the caller.
  is_available: Bool?
}

/// A Slackbot skill.
record Skill {
  /// A canvas file ID, or a `builtin:` reference for built-in skills.
  id: String
  /// Kind of skill, such as `canvas`.
  type: String?
  /// Human-readable label.
  display_name: String?
  # `null` for canvas skills in the docs examples.
  /// Name of the skill.
  name: String?
  /// When Slackbot should use the skill.
  description: String?
  /// One of the skill categories, such as `productivity`.
  category: String?
  /// Example prompt. `{skill}` becomes the skill mention.
  example_prompt: String?
  /// Markdown body of the skill. Only returned by `slackbot.skills.info`.
  instructions: String?
  /// Who can see the skill, such as `invite_only` or `anyone_can_view`.
  visibility: String?
  /// Whether the skill is one of the organization's official skills.
  is_official: Bool?
  /// The caller's effective access to the skill canvas: `read`, `comment`, `write` or `owner`.
  access: String?
  /// Apps the skill needs.
  mcp_servers: List(SkillMcpServer)?
  /// How many times the skill was used.
  usage_count: Int?
  /// How many libraries the skill is in.
  library_count: Int?
  /// User who created the skill.
  creator_id: String?
  date_created: Int?
  date_updated: Int?
  /// Permalink to the skill's canvas.
  permalink: String?
}

method slackbot.skills.create {
  args {
    # The docs do not describe the shape of an item.
    /// Apps the skill needs.
    mcp_servers: List(Value)? json
    category: SkillCategory
  }
  response {
    /// The created skill.
    skill: Skill
    /// The agent app the token belongs to, when the skill was also turned
    /// on for that agent.
    enabled_for_app_id: String?
  }
}

method slackbot.skills.delete {
  response Nil
}

method slackbot.skills.info {
  response {
    /// The skill, including its instructions.
    skill: Skill
  }
}

method slackbot.skills.library.add {
  response Nil
}

method slackbot.skills.library.remove {
  response Nil
}

method slackbot.skills.list {
  args {
    filter: SkillFilter
  }
  response {
    /// Skills, without instructions.
    skills: List(Skill)?
    response_metadata: ResponseMetadata?
    /// The `app_id` passed, when `skills` holds only that agent's skills.
    app_id: String?
  }
}

method slackbot.skills.update {
  args {
    # The docs do not describe the shape of an item.
    /// Apps the skill needs. Replaces the whole list. Send an empty list to clear it.
    mcp_servers: List(Value)? json
    category: SkillCategory
  }
  response {
    /// The updated skill.
    skill: Skill
  }
}

/// Which skills to list.
enum SkillFilter {
  library
  owned
  catalog
}

/// A set of Slackbot skills.
record SkillSet {
  /// The file ID of the folder that holds the set.
  id: String
  /// Human-readable label. Not unique.
  display_name: String?
  /// What the skill set is for.
  description: String?
  /// The caller's effective access: `read`, `write` or `owner`.
  access: String?
  /// Whether the set is in the caller's library.
  is_in_library: Bool?
  /// How many skills the set holds, including ones the caller can't see.
  skill_count: Int?
  /// User who created the set.
  creator_id: String?
  date_created: Int?
  date_updated: Int?
  /// Link to the skill set.
  permalink: String?
}

/// A skill in a skill set.
record SkillSetItem {
  skill_id: String
  /// The skill, without instructions. Absent when the caller can't see it
  /// or it was deleted.
  skill: Skill?
}

/// A response holding one skill set.
record SkillSetResponse {
  skill_set: SkillSet
}

method slackbot.skillSets.create {
  response SkillSetResponse
}

method slackbot.skillSets.delete {
  response Nil
}

method slackbot.skillSets.info {
  response {
    skill_set: SkillSet
    /// The skills in the set, in display order.
    items: List(SkillSetItem)?
  }
}

method slackbot.skillSets.items.add {
  response Nil
}

method slackbot.skillSets.items.remove {
  response Nil
}

method slackbot.skillSets.library.add {
  response Nil
}

method slackbot.skillSets.library.remove {
  response Nil
}

method slackbot.skillSets.list {
  args {
    filter: SkillSetFilter
  }
  response {
    /// Skill sets, without their skills.
    skill_sets: List(SkillSet)?
    response_metadata: ResponseMetadata?
  }
}

method slackbot.skillSets.update {
  response SkillSetResponse
}

/// Which skill sets to list.
enum SkillSetFilter {
  /// In the caller's library.
  library as LibrarySets
  /// Created by the caller.
  owned as OwnedSets
  /// The caller can edit.
  editable as EditableSets
  /// The caller can view.
  accessible as AccessibleSets
}

/// One turn of the conversation a piece of feedback is about.
record FeedbackMessage {
  /// `user` or `assistant`.
  role: String?
  text: String?
}

/// Feedback a person gave Slackbot.
record Feedback {
  /// `positive`, `negative`, or `no_rating` on older feedback.
  rating: String?
  /// When the feedback was given, in Unix seconds.
  date_created: Int?
  /// Workspace the person gave feedback from.
  team_id: String?
  user_id: String?
  /// What the person wrote, if anything.
  user_comments: String?
  /// ID of the request that produced the rated turn.
  unique_id: String?
  /// The Slackbot conversation, as `conversation_id` on its traces.
  conversation_id: String?
  /// Whether `messages` has the conversation: `shared`, `not_shared` (the
  /// person did not agree to share it) or `unavailable`.
  messages_status: String?
  /// The conversation up to the rated turn, oldest first.
  messages: List(FeedbackMessage)?
  /// The reasons the person picked, such as `inaccurate_information`.
  feedback_selections: List(String)?
}

method slackbot.feedback.list {
  response {
    /// Feedback, newest first.
    feedback: List(Feedback)?
    response_metadata: ResponseMetadata?
  }
}

method slackbot.traces.list {
  response {
    /// The traces as OTLP JSON, oldest first.
    traces_data: Value?
    response_metadata: ResponseMetadata?
  }
}
