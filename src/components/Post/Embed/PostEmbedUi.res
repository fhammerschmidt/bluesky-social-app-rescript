module Style = Bindings.NativeStyle

module ContentHider = {
  type props = {
    modui: option<Bindings.ProfileModeration.ui>,
    childContainerStyle: Style.t,
    children: React.element,
  }

  @module("#/components/moderation/ContentHider")
  external make: React.component<props> = "ContentHider"
}

type link = {uri: string, title: string, description: string, thumb?: string}

type quote = {@as("type") kind: [#post], view: Post.postRecord}

module QuoteEmbed = {
  type props = {embed: quote, linkDisabled?: bool}
  @module("#/components/Post/Embed/PostEmbed") external make: React.component<props> = "QuoteEmbed"
}
