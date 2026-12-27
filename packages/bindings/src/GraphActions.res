type params = {list: string}

@module("@bsky/sdk")
external muteActorList: RescriptAtproto.Client.method<params, unknown> = "muteActorList"

@module("@bsky/sdk")
external unmuteActorList: RescriptAtproto.Client.method<params, unknown> = "unmuteActorList"

@module("@bsky/sdk")
external blockActorList: RescriptAtproto.Client.method<params, unknown> = "blockActorList"

@module("@bsky/sdk")
external unblockActorList: RescriptAtproto.Client.method<params, unknown> = "unblockActorList"

type followParams = {did: string}

@module("@bsky/sdk")
external follow: RescriptAtproto.Client.method<followParams, RescriptAtproto.Client.writeRef> =
  "follow"

@module("@bsky/sdk")
external deleteFollow: RescriptAtproto.Client.method<string, unit> = "deleteFollow"

type actorMute = {actor: string, onlyReposts?: bool}

@module("@bsky/sdk")
external muteActor: RescriptAtproto.Client.method<actorMute, unit> = "muteActor"

type actorParams = {actor: string}

@module("@bsky/sdk")
external unmuteActor: RescriptAtproto.Client.method<actorParams, unit> = "unmuteActor"
