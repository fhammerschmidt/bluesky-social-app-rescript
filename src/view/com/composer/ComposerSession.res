module T = ComposerDraftTypes
module V = JsValue
module Draft = DraftTypes

type logger
@module("#/logger") external logger: logger = "logger"
type loading = {draftId: string}
type loaded = {draftId: string, loadedMediaCount: int, originalLocalRefCount: int}
@send external logLoading: (logger, string, loading) => unit = "debug"
@send external logLoaded: (logger, string, loaded) => unit = "debug"

type restoredVideo = DraftRestore.restoredVideo

type analytics = ComposerClose.analytics

type draftLoadMetric = {
  draftAgeMs: float,
  hasText: bool,
  hasImages: bool,
  hasVideo: bool,
  hasGif: bool,
  postCount: int,
}

@send
external draftLoadMetric: (analytics, @as("draft:load") _, draftLoadMetric) => unit = "metric"

let useLoadDraft = (composerDispatch, restoreVideo, ax, setLoadedDraftCreatedAt) =>
  React.useCallback3(async (summary: Draft.summary) => {
    logger->logLoading("loading draft for editing", {draftId: summary.id})
    let {loadedMedia} = await DraftLoadMedia.loadDraftMedia(summary.draft)
    let originalLocalRefs = DraftDisplay.extractLocalRefs(summary.draft)
    logger->logLoaded(
      "draft loaded",
      {
        draftId: summary.id,
        loadedMediaCount: loadedMedia->Map.size,
        originalLocalRefCount: originalLocalRefs->Set.size,
      },
    )
    let {posts, restoredVideos} = await DraftRestore.draftToComposerPosts(
      summary.draft,
      loadedMedia,
    )
    composerDispatch(
      T.RestoreFromDraft({
        draftId: summary.id,
        posts,
        threadgateAllow: summary.draft.threadgateAllow,
        postgateEmbeddingRules: summary.draft.postgateEmbeddingRules,
        loadedMedia,
        originalLocalRefs,
      }),
    )->ignore
    setLoadedDraftCreatedAt(Null.make(summary.createdAt))->ignore
    let draftPosts = summary.posts
    let draftAgeMs = Date.now() -. summary.createdAt->Date.fromString->Date.getTime
    ax->draftLoadMetric({
      draftAgeMs,
      hasText: draftPosts->Array.some(post => post.text->String.trim->String.length > 0),
      hasImages: draftPosts->Array.some(post =>
        switch post.images {
        | Some(images) if V.isTruthy(images) => images->Array.length > 0
        | _ => false
        }
      ),
      hasVideo: draftPosts->Array.some(post => V.isTruthy(post.video)),
      hasGif: draftPosts->Array.some(post => V.isTruthy(post.gif)),
      postCount: draftPosts->Array.length,
    })
    restoredVideos->Map.forEachWithKey((videoInfo, postIndex) =>
      restoreVideo((posts->Array.getUnsafe(postIndex)).id, videoInfo)->ignore
    )
  }, (composerDispatch, restoreVideo, ax))

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

@module("#/lib/once") external useCallOnce: (unit => unit) => unit => unit = "useCallOnce"

// Shell video input is the URI/width/height subset of the native picker asset.
external assetFromUri: ComposerDraftTypes.initialVideo => ExpoImagePicker.asset = "%identity"

let useInitVideo = (initVideoUri, activePostId, selectVideo) => {
  let onInitVideo = useNonReactiveCallback(() => {
    switch initVideoUri {
    | Nullable.Value(asset) if V.isTruthy(asset) =>
      selectVideo(activePostId, assetFromUri(asset))->ignore
    | _ => ()
    }
  })
  React.useEffect1(() => {
    onInitVideo()
    None
  }, [onInitVideo])
}

type logContext = [#Fab | #PostReply | #QuotePost | #ProfileFeed | #Deeplink | #Hashtag | #Other]
type openMetric = {logContext: logContext, isReply: bool, hasQuote: bool, hasDraft: bool}
@send external openMetric: (analytics, @as("composer:open") _, openMetric) => unit = "metric"

let useComposerOpen = (ax, logContext, replyTo, initQuote, initQuoteUri) =>
  useCallOnce(() => {
    ax->openMetric({
      logContext: switch logContext {
      | Nullable.Value(context) => context
      | _ => #Other
      },
      isReply: V.isTruthy(replyTo),
      hasQuote: V.isTruthy(initQuote) || V.isTruthy(initQuoteUri),
      hasDraft: false,
    })
  })()

let confirmSkipEmpty = (skipEmptyConfirmedRef: React.ref<bool>, onPressPublish) =>
  () => {
    skipEmptyConfirmedRef.current = true
    onPressPublish()->ignore
  }

let usePostPublish = onPressPublish => useNonReactiveCallback(_ => onPressPublish()->ignore)

let usePublishOnUpload = (
  posts: array<T.post>,
  onPressPublish,
  publishOnUpload,
  setPublishOnUpload,
) => React.useEffect3(() => {
    if publishOnUpload {
      let erroredVideos = ref(0)
      let uploadingVideos = ref(0)
      posts->Array.forEach(post => {
        if !ComposerLifecycle.isEmptyPost(post) {
          switch post.embed.media {
          | Nullable.Value(Video({video})) =>
            switch video {
            | ComposerVideoTypes.Error(_) => erroredVideos := erroredVideos.contents + 1
            | Done(_) => ()
            | _ => uploadingVideos := uploadingVideos.contents + 1
            }
          | _ => ()
          }
        }
      })
      if erroredVideos.contents > 0 {
        setPublishOnUpload(false)->ignore
      } else if uploadingVideos.contents == 0 {
        setPublishOnUpload(false)->ignore
        onPressPublish()->ignore
      }
    }
    None
  }, (posts, onPressPublish, publishOnUpload))
