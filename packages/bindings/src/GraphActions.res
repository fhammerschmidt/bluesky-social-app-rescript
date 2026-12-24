type params = {list: string}

@module("@bsky/sdk")
external muteActorList: RescriptAtproto.Client.method<params, unknown> = "muteActorList"

@module("@bsky/sdk")
external unmuteActorList: RescriptAtproto.Client.method<params, unknown> = "unmuteActorList"

@module("@bsky/sdk")
external blockActorList: RescriptAtproto.Client.method<params, unknown> = "blockActorList"

@module("@bsky/sdk")
external unblockActorList: RescriptAtproto.Client.method<params, unknown> = "unblockActorList"
