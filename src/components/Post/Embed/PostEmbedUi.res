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

module ExternalEmbed = {
  type props = {link: link, onOpen?: unit => unit, style: Style.t}

  @module("#/components/Post/Embed/ExternalEmbed")
  external make: React.component<props> = "ExternalEmbed"
}

type quote = {@as("type") kind: [#post], view: Post.postRecord}

module QuoteEmbed = {
  type props = {embed: quote, linkDisabled?: bool}
  @module("#/components/Post/Embed") external make: React.component<props> = "QuoteEmbed"
}
