type variant = [#default | #compact]
type recommenders = {actors: array<ProfileModeration.view>, actorCount: int}

module Document = {
  type props = {
    variant: variant,
    view: AtmosphereContent.articleView,
    recommenders: option<recommenders>,
    enableAuthorBylineFallback: bool,
    onPressCallback: unit => unit,
    onShareCallback: unit => unit,
  }

  @module("#/components/atmosphere/standardSite/Document")
  external make: React.component<props> = "Document"
}

module PublicationCard = {
  type props = {
    variant: variant,
    view: AtmosphereContent.publicationView,
    onPressCallback: unit => unit,
    onShareCallback: unit => unit,
  }

  @module("#/components/atmosphere/standardSite/PublicationCard")
  external make: React.component<props> = "PublicationCard"
}

module PhotoCard = {
  type props = {
    variant: variant,
    view: AtmosphereContent.galleryView,
    onPressCallback: unit => unit,
  }

  @module("#/components/atmosphere/PhotoCard")
  external make: React.component<props> = "PhotoCard"
}

@react.component
let make = (~content, ~variant=#default, ~recommenders=?, ~enableAuthorBylineFallback=false) => {
  let logPress = AtmosphereMetricsContext.useLogContentPress()
  let sendFeedback = AtmosphereFeedback.useAtmosphereFeedback()
  let onPress = () => {
    logPress()
    sendFeedback->Option.forEach(send =>
      AtmosphereFeedback.sendEvent(send, None, "app.bsky.feed.defs#clickthroughItem")->ignore
    )
  }
  let onShare = () =>
    sendFeedback->Option.forEach(send =>
      AtmosphereFeedback.sendEvent(send, None, "app.bsky.feed.defs#interactionShare")
    )
  switch content {
  | AtmosphereContent.Article({view}) =>
    <Document
      variant
      view
      recommenders
      enableAuthorBylineFallback
      onPressCallback=onPress
      onShareCallback=onShare
    />
  | Publication({view}) =>
    <PublicationCard variant view onPressCallback=onPress onShareCallback=onShare />
  | Gallery({view}) => <PhotoCard variant view onPressCallback=onPress />
  | Livestream(_) => React.null
  }
}

let \"ActivityContentCard" = make
