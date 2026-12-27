@tag("type")
type messageEmbedState =
  | @as("post") Post({uri: string, fromShareMenu?: bool, shareSource?: ComposerEmbedUi.shareSource})
  | @as("invite") Invite({code: string})

type embedControl = {embed: option<messageEmbedState>, setEmbed: option<string> => unit}
let useMessageEmbed: unit => embedControl
let useExtractEmbedFromFacets: (string, option<string> => unit) => unit
type props = {embed: option<messageEmbedState>, setEmbed: option<string> => unit}
let \"MessageInputEmbed": React.component<props>

let make: React.component<props>
