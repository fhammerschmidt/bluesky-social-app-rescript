type profile = {did: string}

@unboxed
type author = Did(string) | Profile(profile)

type props = {parentAuthor: option<author>, isParentBlocked?: bool, isParentNotFound?: bool}
let \"PostRepliedTo": React.component<props>
let make: React.component<props>
