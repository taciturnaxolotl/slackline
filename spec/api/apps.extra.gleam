/// A provider with nothing optional set, to fill in with a record update.
pub fn auth_provider(
  value value: String,
  name name: String,
  is_connected is_connected: Bool,
) -> AuthProvider {
  AuthProvider(
    value:,
    name: block.plain_text(name),
    is_connected:,
    description: None,
    icon_url: None,
    auth_url: None,
    disconnect_url: None,
    connected_identity: None,
    connected_context: None,
    accessory: None,
  )
}

/// `provider` as a block, to show the same connection in a modal or Home
/// tab of your own.
pub fn auth_provider_block(provider: AuthProvider) -> block.Block {
  block.AuthProvider(block.AuthProviderBlock(
    value: provider.value,
    name: provider.name,
    is_connected: provider.is_connected,
    description: provider.description,
    icon_url: provider.icon_url,
    auth_url: provider.auth_url,
    disconnect_url: provider.disconnect_url,
    connected_identity: provider.connected_identity,
    connected_context: provider.connected_context,
    accessory: provider.accessory,
    fallback: None,
    block_id: None,
  ))
}
