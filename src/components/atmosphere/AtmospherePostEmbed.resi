type externalEmbed = Post.externalView
let getAtmospherePostEmbedContent: externalEmbed => option<AtmosphereContent.postContent>

type props = {
  content: AtmosphereContent.postContent,
  @as("external") external_: PostModeration.externalView,
  moderation?: ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: NativeStyle.t,
}

let \"AtmospherePostEmbed": React.component<props>
let make: React.component<props>
