type feedback = FeedFeedback.state
type rowKind = [#sliceItem | #videoGridRow]

type context = {
  feedFeedback: feedback,
  feed: string,
  liveNowConfig: LiveNowState.config,
  getPostPosition: (rowKind, string) => option<float>,
  ax: PostUi.analytics,
  seenActorWithStatusRef: React.ref<Set.t<string>>,
  seenPostUrisRef: React.ref<Set.t<string>>,
  seenPerPostUrisRef: React.ref<Set.t<string>>,
}

let track: (context, PostFeedRows.row) => unit
