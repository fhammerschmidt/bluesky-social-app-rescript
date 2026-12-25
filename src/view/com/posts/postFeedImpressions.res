// The two feed forks have their own feedback and scroll callbacks. Share only
// their existing post impression bookkeeping and retain the original Set refs.
module PostView = RescriptAtproto.PostView

type feedback
@get external feedDescriptor: feedback => Nullable.t<string> = "feedDescriptor"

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

type layout = [#single | #carousel | #grid]

type photoImpression = {
  layout: layout,
  totalImages: float,
  postUri: string,
  postAuthorDid: string,
  feedDescriptor: string,
}

type postView = {
  uri: string,
  authorDid: string,
  isReply: bool,
  logContext: [#FeedItem],
  feedDescriptor: string,
  position: option<float>,
}

type standardSiteView = {url: string}
type liveView = {subject: string, feed: string}

@send
external photoMetric: (
  PostUi.analytics,
  [#"post:photoEmbed:impression"],
  photoImpression,
) => unknown = "metric"

@send external postViewMetric: (PostUi.analytics, [#"post:view"], postView) => unknown = "metric"

@send
external standardSiteMetric: (
  PostUi.analytics,
  [#"embed:standardSite:view"],
  standardSiteView,
) => unknown = "metric"

@send external liveMetric: (PostUi.analytics, [#"live:view:post"], liveView) => unknown = "metric"

// The original TS narrows the embed once, then reads the same SDK object
// through its named fields. These read-only projections preserve those reads.
type externalEnvelope = {@as("external") externalData: StandardSiteEmbedView.t}
@get external externalEmbed: PostView.t => externalEnvelope = "embed"
@get external galleryEmbed: PostView.t => LexiconBindings.galleryMedia = "embed"
@get external imagesEmbed: PostView.t => LexiconBindings.imagesMedia = "embed"

type actor = {did: string, status: Nullable.t<LiveStatusTypes.status>}
@get external actor: PostView.t => actor = "author"
@get external actorDid: actor => string = "did"
@get external rawStatus: actor => Nullable.t<LiveStatusTypes.status> = "status"
@get external status: actor => LiveStatusTypes.status = "status"
@get external expiresAt: LiveStatusTypes.status => option<string> = "expiresAt"
type reply
type record = {reply: Nullable.t<reply>}
@get external record: PostFeedRows.item => record = "record"
@get external length: array<'a> => float = "length"

let descriptor = context =>
  switch feedDescriptor(context.feedFeedback) {
  | Nullable.Value(value) if Bindings.JsValue.isTruthy(value) => value
  | _ => context.feed
  }

let onPostSeen = (context, post) => {
  if !Set.has(context.seenPerPostUrisRef.current, PostView.uri(post)) {
    context.seenPerPostUrisRef.current->Set.add(PostView.uri(post))
    if (
      LexiconBindings.isType(LexiconBindings.shareExternalView, PostView.embed(post)) &&
      StandardSiteEmbedUtils.isStandardSiteEmbed(externalEmbed(post).externalData)->Option.getOr(
        false,
      )
    ) {
      context.ax
      ->standardSiteMetric(#"embed:standardSite:view", {url: externalEmbed(post).externalData.uri})
      ->ignore
    }
    if (
      LexiconBindings.isType(LexiconBindings.imagesView, PostView.embed(post)) ||
      LexiconBindings.isType(LexiconBindings.galleryView, PostView.embed(post))
    ) {
      let totalImages = if (
        LexiconBindings.isType(LexiconBindings.galleryView, PostView.embed(post))
      ) {
        galleryEmbed(post).items
        ->Bindings.JsArray.filter(item =>
          LexiconBindings.isType(LexiconBindings.galleryViewImage, item)
        )
        ->length
      } else {
        imagesEmbed(post).images->length
      }
      let expanded = if LexiconBindings.isType(LexiconBindings.galleryView, PostView.embed(post)) {
        totalImages > 4.0
      } else {
        context.ax
        ->PostUi.features
        ->PostUi.enabled(context.ax->PostUi.features->PostUi.postGalleryEmbedEnable)
      }
      let layout = totalImages == 1.0 ? #single : expanded ? #carousel : #grid
      context.ax
      ->photoMetric(
        #"post:photoEmbed:impression",
        {
          layout,
          totalImages,
          postUri: PostView.uri(post),
          postAuthorDid: PostView.author(post).did,
          feedDescriptor: descriptor(context),
        },
      )
      ->ignore
    }
  }
}

let logPostView = (context, postItem, post, position) => {
  context.ax
  ->postViewMetric(
    #"post:view",
    {
      uri: PostView.uri(post),
      authorDid: PostView.author(post).did,
      isReply: Bindings.JsValue.isTruthy(record(postItem).reply),
      logContext: #FeedItem,
      feedDescriptor: descriptor(context),
      position,
    },
  )
  ->ignore
}

let track = (context, row: PostFeedRows.row) => {
  let getPostPosition = context.getPostPosition
  switch row {
  | PostFeedRows.SliceItem(_) =>
    let slice = PostFeedRows.sliceForRow(row)
    let indexInSlice = PostFeedRows.indexInSlice(row)
    let postItem = PostFeedRows.items(slice)->Bindings.JsArray.getAtNumber(indexInSlice)
    let post = PostFeedRows.post(postItem)
    onPostSeen(context, post)
    if (
      PostView.uri(post) == PostFeedRows.feedPostUri(slice) &&
        !Set.has(context.seenPostUrisRef.current, PostView.uri(post))
    ) {
      context.seenPostUrisRef.current->Set.add(PostView.uri(post))
      let position = getPostPosition(
        #sliceItem,
        PostFeedRows.itemKey(PostFeedRows.items(slice)->Bindings.JsArray.getAtNumber(0.0)),
      )
      logPostView(context, postItem, post, position)
    }
    let actor = actor(post)
    if (
      Bindings.JsValue.isTruthy(rawStatus(actor)) &&
      LiveNowState.isStatusValidForViewers(status(actor), context.liveNowConfig) &&
      LiveNowUtils.isStatusStillActive(expiresAt(status(actor)))
    ) {
      if !Set.has(context.seenActorWithStatusRef.current, actorDid(actor)) {
        context.seenActorWithStatusRef.current->Set.add(actorDid(actor))
        context.ax
        ->liveMetric(#"live:view:post", {subject: actorDid(actor), feed: context.feed})
        ->ignore
      }
    }
  | VideoGridRow(_) =>
    let i = ref(0.0)
    while i.contents < length(PostFeedRows.videoItems(row)) {
      let postItem = PostFeedRows.videoItems(row)->Bindings.JsArray.getAtNumber(i.contents)
      let post = PostFeedRows.post(postItem)
      if !Set.has(context.seenPostUrisRef.current, PostView.uri(post)) {
        context.seenPostUrisRef.current->Set.add(PostView.uri(post))
        let position = getPostPosition(#videoGridRow, PostFeedRows.rowKey(row))
        logPostView(context, postItem, post, position)
      }
      i := i.contents + 1.0
    }
  | _ => ()
  }
}
