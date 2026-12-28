type variant = [#default | #compact]
type recommenders = ActivityRowTypes.recommenders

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
      ?recommenders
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
