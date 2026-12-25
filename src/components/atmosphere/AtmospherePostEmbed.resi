type externalEmbed = {data: unknown, @as("external") external_: PublicationUtils.externalLink}
let getAtmospherePostEmbedContent: externalEmbed => option<AtmosphereContent.postContent>

type props = {
  content: AtmosphereContent.postContent,
  @as("external") external_: Bindings.PostModeration.externalView,
  moderation?: Bindings.ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: Bindings.NativeStyle.t,
}

let \"AtmospherePostEmbed": React.component<props>
let make: React.component<props>
