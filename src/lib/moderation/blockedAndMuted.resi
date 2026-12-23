type list = {uri: string}

@unboxed
type muteValue = Muted(bool) | ByList(list)

let isBlockedOrBlocking: Bindings.ProfileModeration.view => bool
let isMuted: Bindings.ProfileModeration.view => Nullable.t<muteValue>
