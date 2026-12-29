type context = {
  appviewClient: RescriptAtproto.Client.t,
  chatClient: RescriptAtproto.Client.t,
  pdsClient: RescriptAtproto.Client.t,
  queryClient: ReactQuery.client,
  onStateChange: option<string => unit>,
}

let resolveRT: (RescriptAtproto.Client.t, SdkRichText.t) => promise<SdkRichText.t>

let resolveEmbed: (
  context,
  ComposerDraftTypes.post,
) => promise<option<RescriptAtproto.PostWire.embed>>
