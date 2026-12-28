module Types = ActivityRowTypes
type feedback = AtmosphereFeedback.feedback

type result = {
  forItem: Types.recommendedItem => option<feedback>,
  onItemSeen: (Types.recommendedItem, option<int>) => unit,
}

let useRecommendationFeedback = (
  data: option<ActivityQueryContext.selectedRecommendations>,
): result => {
  let {hasSession} = SessionAccount.useSession()
  let isActive = AtmosphereMetricsContext.useAtmosphereIsActive()
  let feedUri = data->Option.map(data => data.feedUri)
  let feedDid = data->Option.map(data => data.feedDid)
  let enabled =
    hasSession &&
    data->Option.mapOr(false, data =>
      JsValue.isTruthy(data.recIdStr) &&
      JsValue.isTruthy(data.feedUri) &&
      JsValue.isTruthy(data.feedDid)
    )
  let {enabled, sendInteraction} = FeedFeedback.useFeedFeedbackCore({
    feedUri: Nullable.fromOption(feedUri),
    feedDid: Nullable.fromOption(feedDid),
    enabled,
    viewContext: #feed,
  })
  let seen = React.useRef(Set.make())
  let pending = React.useRef(Map.make())
  let mounted = React.useRef(false)
  React.useEffect0(() => {
    mounted.current = true
    Some(() => mounted.current = false)
  })
  let forItem = (item: Types.recommendedItem) => {
    let? Some(uri) = AtmosphereFeedback.getAtmosphereFeedbackUri(item.content)
    if !enabled || !JsValue.isTruthy(item.reqId) {
      None
    } else {
      Some(
        (event, payload) => {
          let interaction: FeedFeedbackQueue.interaction = {
            item: Nullable.make(uri),
            event: Nullable.make(event),
            reqId: Nullable.make(item.reqId),
            feedContext: Nullable.fromOption(item.feedContext),
          }
          switch payload {
          | Some(payload) => sendInteraction({...interaction, payload: JsValue.toUnknown(payload)})
          | None => sendInteraction(interaction)
          }
        },
      )
    }
  }
  let current = (item, position) =>
    data->Option.mapOr(false, data => data.items[position] === Some(item))
  let onItemSeen = FeedRootUi.useNonReactiveCallback((item: Types.recommendedItem, position) =>
    switch position {
    | Some(position)
      if mounted.current && current(item, position) && !ProfileModeration.blur(item.moderation) =>
      switch (forItem(item), AtmosphereFeedback.getAtmosphereFeedbackUri(item.content)) {
      | (Some(send), Some(uri)) =>
        let key = item.reqId ++ ":" ++ RescriptAtproto.Identifiers.uriToString(uri)
        if !Set.has(seen.current, key) {
          if !isActive {
            Map.set(pending.current, item, position)->ignore
          } else {
            Set.add(seen.current, key)->ignore
            send("app.bsky.feed.defs#interactionSeen", None)
          }
        }
      | _ => ()
      }
    | _ => ()
    }
  )
  React.useEffect4(() => {
    // Pending impressions from replaced data are discarded. Keep the actual
    // recommended item identity, not merely its URI or request ID.
    for pair of Map.asIterable(pending.current) {
      let (item, position) = pair
      if !current(item, position) {
        Map.delete(pending.current, item)->ignore
      } else if isActive && enabled {
        onItemSeen(item, Some(position))
        Map.delete(pending.current, item)->ignore
      }
    }
    None
  }, (isActive, enabled, data, onItemSeen))
  {forItem, onItemSeen}
}
