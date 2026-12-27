// SDK action methods with the actual raw URI/CID record input.
type reference = {uri: string, cid: string}
type reaction = {uri: string, cid: string, via: option<reference>}

@module("@bsky/sdk")
external like: RescriptAtproto.Client.method<reaction, RescriptAtproto.Client.writeRef> = "like"

@module("@bsky/sdk")
external repost: RescriptAtproto.Client.method<reaction, RescriptAtproto.Client.writeRef> = "repost"

@module("@bsky/sdk") external deleteLike: RescriptAtproto.Client.method<string, unit> = "deleteLike"

@module("@bsky/sdk")
external deleteRepost: RescriptAtproto.Client.method<string, unit> = "deleteRepost"

@module("@bsky/sdk") external deletePost: RescriptAtproto.Client.method<string, unit> = "deletePost"
