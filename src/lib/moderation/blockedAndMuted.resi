type list = {uri: string}

@unboxed
type muteValue = Muted(bool) | ByList(list)

let isBlockedOrBlocking: ProfileModeration.view => bool
let isMuted: ProfileModeration.view => Nullable.t<muteValue>
