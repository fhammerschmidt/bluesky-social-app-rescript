// Preserve complete SDK-owned profile and moderation decision objects.
type view
type options = ProfileLinkModeration.options
type decision
type ui
@get external did: view => string = "did"
@get external avatar: view => Nullable.t<string> = "avatar"
@module("@bsky/sdk/moderation") external moderate: (view, options) => decision = "moderateProfile"
@send external ui: (decision, string) => ui = "ui"
@get external handle: view => string = "handle"
@get external displayName: view => Nullable.t<string> = "displayName"
type associated = {labeler: Nullable.t<bool>}
@get external associated: view => Nullable.t<associated> = "associated"
