module SavedFeed = RescriptAtproto.SavedFeed

// These are exclusive SDK rendering states; the original unknown-type
// fallback still validates against the graph-list collection.
type feedKind = Timeline | Valid | Invalid

let classify = feed =>
  if SavedFeed.kind(feed) == "timeline" {
    Timeline
  } else {
    let uri = try {Some(RescriptAtproto.AtUri.make(SavedFeed.value(feed)))} catch {
    | _ => None
    }
    switch uri {
    | None => Invalid
    | Some(uri) =>
      let collection = RescriptAtproto.AtUri.collection(uri)
      let expected =
        SavedFeed.kind(feed) == "feed" ? "app.bsky.feed.generator" : "app.bsky.graph.list"
      collection == expected ? Valid : Invalid
    }
  }

let isInvalidSavedFeed = feed =>
  switch classify(feed) {
  | Invalid => true
  | Timeline | Valid => false
  }

type setter = Bindings.ReactState.ArrayUpdate.update<SavedFeed.t> => unit

type draft = {
  currentFeeds: array<SavedFeed.t>,
  setCurrentFeeds: setter,
  invalidCount: int,
  removedInvalidCount: int,
}

let useSavedFeedsDraft = preferences => {
  let (currentFeeds, setCurrentFeeds) = Bindings.ReactState.ArrayUpdate.useLazyState(() =>
    FeedDefaultsUi.savedFeeds(preferences)
  )
  let (initialInvalidIds, _) = Bindings.ReactState.useLazyArrayState(() =>
    FeedDefaultsUi.savedFeeds(preferences)
    ->Array.filter(isInvalidSavedFeed)
    ->Array.map(SavedFeed.id)
  )
  let currentIds = currentFeeds->Array.map(SavedFeed.id)->Set.fromArray
  {
    currentFeeds,
    setCurrentFeeds,
    invalidCount: currentFeeds->Array.filter(isInvalidSavedFeed)->Array.length,
    removedInvalidCount: initialInvalidIds
    ->Array.filter(id => !Set.has(currentIds, id))
    ->Array.length,
  }
}
