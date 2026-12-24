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
@get @return(nullable) external displayName: view => option<string> = "displayName"
type associated = {labeler: Nullable.t<bool>}
@get @return(nullable) external associated: view => option<associated> = "associated"

type viewer = {following: Nullable.t<string>}
@get external viewer: view => Nullable.t<viewer> = "viewer"

type label = {@as("val") value: string, src: string}
@get external labels: view => Nullable.t<array<label>> = "labels"

type activitySubscription = {post: bool, reply: bool}

@get
external activitySubscription: viewer => Nullable.t<activitySubscription> = "activitySubscription"

@module("@bsky/sdk/moderation")
external moderateStatus: (view, options) => decision = "moderateStatus"
