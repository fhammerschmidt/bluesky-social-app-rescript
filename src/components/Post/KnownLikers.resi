type actors = {actors: Nullable.t<array<Bindings.ProfileModeration.view>>}
type viewer = {knownLikers: Nullable.t<actors>}
type post = {uri: string, author: Bindings.ProfileModeration.view, viewer: Nullable.t<viewer>}
type props = {post: post, feature: string, outerStyle: Bindings.NativeStyle.t}
let \"KnownLikers": React.component<props>
let make: React.component<props>
