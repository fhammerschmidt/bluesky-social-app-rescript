module Post = RescriptAtproto.PostView

type source = [
  | #FeedItem
  | #PostThreadItem
  | #Post
  | #ImmersiveVideo
  | #SearchResults
  | #Bookmarks
  | #Notifications
  | #Hashtag
  | #Topic
  | #PostQuotes
]

let usePostViewTracking = (logContext, quoteSort): AppList.itemSeen<Post.t> => {
  let analytics = Analytics.useAnalytics()
  let seen = React.useRef(Set.make())
  React.useCallback3((post, _) => {
    let uri = Post.uri(post)
    if !(seen.current->Set.has(uri)) {
      seen.current->Set.add(uri)->ignore
      let event: PostMetricPayloads.view = {
        uri,
        authorDid: Post.authorDid(post),
        isReply: Post.record(post)->RescriptAtproto.PostRecord.rawReply->JsValue.isTruthy,
        logContext,
      }
      Analytics.metricEvent(
        analytics :> Analytics.baseContext,
        MetricEvent.postView,
        switch quoteSort {
        | Some(quoteSort) => {...event, quoteSort}
        | None => event
        },
        None,
      )
    }
  }, (analytics, logContext, quoteSort))
}
