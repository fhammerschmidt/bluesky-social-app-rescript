type props = {isLiked: bool, big?: bool, hasBeenToggled: bool}

@obj
external rawProps: (~isLiked: bool, ~big: Nullable.t<bool>, ~hasBeenToggled: bool) => props = ""

let \"AnimatedLikeIcon": React.component<props>
let make: React.component<props>
