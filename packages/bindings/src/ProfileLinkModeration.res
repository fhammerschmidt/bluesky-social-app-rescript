// Preserve the complete SDK-owned view (including labels) and decision.
type view
type options = SdkModerationTypes.options
type decision
type ui = {filter: bool, blur: bool}
@get external uri: view => RescriptAtproto.AtUri.uriString = "uri"
@get external cid: view => RescriptAtproto.Identifiers.cidString = "cid"
@get external url: view => RescriptAtproto.Identifiers.uriString = "url"
@get external icon: view => option<RescriptAtproto.Identifiers.uriString> = "icon"
@get external title: view => option<string> = "title"

@module("@bsky/sdk/moderation")
external moderate: (view, options) => decision = "moderateProfileLink"

@send external ui: (decision, string) => ui = "ui"
