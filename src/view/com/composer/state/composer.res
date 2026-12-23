module T = ComposerDraftTypes
module RichText = Bindings.RichText
module V = Bindings.JsValue
module Video = ComposerVideoState
module Abort = Bindings.Abort
module LinkSuggestion = ComposerTextInputUtil

type state = T.state
type action = T.action
type postAction = T.postAction
type post = T.post
type embed = T.embed
type thread = T.thread
type initialOptions = T.initialOptions

// The reducer preserves open JSX/SDK state records, including properties not
// known to these interfaces. Keep native object spread and only use these
// representation-preserving views at the narrowly typed update boundaries.
external openState: state => dict<unknown> = "%identity"
external closeState: dict<unknown> => state = "%identity"
external openThread: thread => dict<unknown> = "%identity"
external closeThread: dict<unknown> => thread = "%identity"

let replaceThreadPosts = (thread, posts) =>
  closeThread(dict{...openThread(thread), "posts": V.toUnknown(posts)})

external openPost: post => dict<unknown> = "%identity"
external closePost: dict<unknown> => post = "%identity"
external openEmbed: embed => dict<unknown> = "%identity"
external closeEmbed: dict<unknown> => embed = "%identity"
external openMedia: T.media => dict<unknown> = "%identity"
external closeMedia: dict<unknown> => T.media = "%identity"
external openPoll: PollState.pollDraft => dict<unknown> = "%identity"
external closePoll: dict<unknown> => PollState.pollDraft = "%identity"

@get external imageSource: T.image => T.imageSource = "source"
@get @return(nullable) external poll: post => option<PollState.pollDraft> = "poll"

@module("#/state/gallery")
external createInitialImages: array<T.initialImage> => array<T.image> = "createInitialImages"

type postgateInput = {post: string, embeddingRules: option<T.rules>}

@module("#/state/queries/postgate/util")
external createPostgateRecord: postgateInput => T.postgate = "createPostgateRecord"

type threadgateRecord = {
  @as("$type") kind: string,
  post: string,
  createdAt: string,
  allow: option<T.rules>,
}

@module("#/state/queries/threadgate")
external threadgateRecordToAllowUISetting: threadgateRecord => array<T.allowSetting> =
  "threadgateRecordToAllowUISetting"

type logger
type galleryWarning = {prevCount: int, incomingCount: int, dropped: int}
@module("#/logger") external logger: logger = "logger"
@send external warn: (logger, string, galleryWarning) => unit = "warn"

let \"LEGACY_IMAGES_EMBED_MAX" = 4
let \"MAX_GALLERY_IMAGES" = 10
let legacyImagesEmbedMax = \"LEGACY_IMAGES_EMBED_MAX"
let maxGalleryImages = \"MAX_GALLERY_IMAGES"

let imagesToMediaVariant = images =>
  if images->Array.length <= legacyImagesEmbedMax {
    T.Images({images: images->Array.slice(~start=0, ~end=legacyImagesEmbedMax)})
  } else {
    T.Gallery({images: images->Array.slice(~start=0, ~end=maxGalleryImages)})
  }

let isRecordEmbedUri = uri =>
  UrlHelpers.isBskyPostUrl(uri) ||
  UrlHelpers.isBskyCustomFeedUrl(uri) ||
  UrlHelpers.isBskyListUrl(uri) ||
  UrlHelpers.isBskyStartUrl(uri) ||
  UrlHelpers.isBskyStarterPackUrl(uri) ||
  UrlHelpers.isShortLink(uri)

let hasRecordEmbed = (embed: embed) =>
  if V.isTruthy(embed.quote) {
    true
  } else if V.isTruthy(embed.link) {
    switch embed.link {
    | Nullable.Value(link) => isRecordEmbedUri(link.uri)
    | _ => false
    }
  } else {
    false
  }

let getShortenedLength = rt => RichTextManip.shortenLinks(rt)->RichText.graphemeLength
let makeLink = uri => {T.kind: #link, uri}

let blankEmbed = (): embed => {
  quote: Nullable.undefined,
  media: Nullable.undefined,
  link: Nullable.undefined,
}

let makeThreadgate = allow =>
  threadgateRecordToAllowUISetting({
    kind: "app.bsky.feed.threadgate",
    post: "",
    createdAt: RescriptAtproto.Syntax.toDatetimeString(Date.make()),
    allow,
  })

let createComposerState = (opts: initialOptions) => {
  let media = switch opts.initImageUris {
  | Nullable.Value(images) if images->Array.length > 0 =>
    Nullable.make(imagesToMediaVariant(createInitialImages(images)))
  | _ => Nullable.undefined
  }
  let quote = ref(Nullable.undefined)
  switch opts.initQuoteUri {
  | Nullable.Value(uri) if V.isTruthy(uri) =>
    switch UrlHelpers.postUriToRelativePath(uri, Nullable.undefined) {
    | Some(path) if path != "" =>
      quote.contents = Nullable.make(makeLink(UrlHelpers.toBskyAppUrl(path)))
    | _ => ()
    }
  | _ => ()
  }
  let initialText = switch opts.initText {
  | Nullable.Value(text) if V.isTruthy(text) => text
  | _ =>
    switch opts.initMention {
    | Nullable.Value(mention) if V.isTruthy(mention) =>
      MentionManip.insertMentionAt("@" ++ mention, mention->String.length + 1, mention)
    | _ => ""
    }
  }
  let initRichText = RichText.makeText({text: initialText})
  let link = ref(Nullable.undefined)

  // Compose intents suggest at most one external link and one quote using
  // the existing URL policy, SDK facet detector and suggestion helper.
  if V.isTruthy(opts.initText) {
    initRichText->RichText.detectFacetsWithoutResolution
    let detectedExtUris = Map.make()
    let detectedPostUris = Map.make()
    initRichText
    ->RichText.facets
    ->Option.forEach(facets =>
      facets->Array.forEach(facet =>
        facet.features->Array.forEach(
          feature => {
            switch LexiconBindings.asType(LexiconBindings.link, feature) {
            | Nullable.Value(feature) =>
              let uri = feature.uri->RescriptAtproto.Identifiers.uriToString
              let map = UrlHelpers.isBskyPostUrl(uri) ? detectedPostUris : detectedExtUris
              map->Map.set(uri, {LinkSuggestion.facet, rt: initRichText})
            | _ => ()
            }
          },
        )
      )
    )
    let pastSuggestedUris = Set.make()
    let suggestedExtUri = LinkSuggestion.suggestLinkCardUri(
      true,
      detectedExtUris,
      Map.make(),
      pastSuggestedUris,
    )
    suggestedExtUri->Option.forEach(uri => link.contents = Nullable.make(makeLink(uri)))
    let suggestedPostUri = LinkSuggestion.suggestLinkCardUri(
      true,
      detectedPostUris,
      Map.make(),
      pastSuggestedUris,
    )
    suggestedPostUri->Option.forEach(uri => {
      if !V.isTruthy(quote.contents) {
        quote.contents = Nullable.make(makeLink(uri))
      }
    })
  } else if V.isTruthy(opts.initMention) {
    initRichText->RichText.detectFacetsWithoutResolution
  }

  // This initial post explicitly owns topic: undefined, unlike an added post.
  // Keep the original presence/ordering rather than an optional record omission.
  let initialPost = closePost(
    dict{
      "id": V.toUnknown(Bindings.Nanoid.nonSecure()),
      "richtext": V.toUnknown(initRichText),
      "topic": V.toUnknown(opts.initTopic),
      "shortenedGraphemeLength": V.toUnknown(getShortenedLength(initRichText)),
      "labels": V.toUnknown([]),
      "embed": V.toUnknown({T.quote: quote.contents, media, link: link.contents}),
    },
  )
  let settings = opts.initInteractionSettings
  {
    T.activePostIndex: 0,
    mutableNeedsFocusActive: false,
    isDirty: false,
    thread: {
      posts: [initialPost],
      postgate: createPostgateRecord({
        post: "",
        embeddingRules: Some(
          switch settings {
          | Nullable.Value(settings) =>
            settings.postgateEmbeddingRules->Nullable.toOption->Option.getOr([])
          | _ => []
          },
        ),
      }),
      threadgate: makeThreadgate(
        switch settings {
        | Nullable.Value(settings) => settings.threadgateAllowRules
        | _ => None
        },
      ),
    },
  }
}

let withMedia = (state: post, media) =>
  closePost(
    dict{
      ...openPost(state),
      "embed": V.toUnknown(
        closeEmbed(dict{...openEmbed(state.embed), "media": V.toUnknown(media)}),
      ),
    },
  )

let withLabelsAndMedia = (state: post, labels, media) =>
  closePost(
    dict{
      ...openPost(state),
      "labels": V.toUnknown(labels),
      "embed": V.toUnknown(
        closeEmbed(dict{...openEmbed(state.embed), "media": V.toUnknown(media)}),
      ),
    },
  )

let postReducer = (state: post, action: postAction): post => {
  switch action {
  | T.EmbedAddUri({uri}) if V.isTruthy(state.poll) && isRecordEmbedUri(uri) => state
  | _ =>
    switch action {
    | UpdateRichtext({richtext}) =>
      closePost(
        dict{
          ...openPost(state),
          "richtext": V.toUnknown(richtext),
          "shortenedGraphemeLength": V.toUnknown(getShortenedLength(richtext)),
        },
      )
    | UpdateTopic({topic}) => closePost(dict{...openPost(state), "topic": V.toUnknown(topic)})
    | UpdateLabels({labels}) => closePost(dict{...openPost(state), "labels": V.toUnknown(labels)})
    | EmbedAddImages({images}) =>
      if images->Array.length == 0 {
        state
      } else {
        let prevMedia = state.embed.media
        let prevCount = switch prevMedia {
        | Nullable.Value(T.Images({images}) | Gallery({images})) => images->Array.length
        | _ => 0
        }
        let incomingCount = prevCount + images->Array.length
        if incomingCount > maxGalleryImages {
          logger->warn(
            "composer: image add exceeds MAX_GALLERY_IMAGES",
            {
              prevCount,
              incomingCount,
              dropped: incomingCount - maxGalleryImages,
            },
          )
        }
        let nextMedia = switch prevMedia {
        | Nullable.Value(T.Images({images: prevImages}) | Gallery({images: prevImages})) =>
          let combined = prevImages->Array.asIterable->Array.fromIterable
          combined->Array.pushMany(images)
          Nullable.make(imagesToMediaVariant(combined))
        | Value(_) => prevMedia
        | _ => Nullable.make(imagesToMediaVariant(images))
        }
        withMedia(state, nextMedia)
      }
    | EmbedUpdateImage({image}) =>
      switch state.embed.media {
      | Nullable.Value(media) =>
        switch media {
        | T.Images({images}) | Gallery({images}) =>
          let nextMedia = closeMedia(
            dict{
              ...openMedia(media),
              "images": V.toUnknown(
                images->Array.map(current =>
                  if (current->imageSource).id == (image->imageSource).id {
                    image
                  } else {
                    current
                  }
                ),
              ),
            },
          )
          withMedia(state, Nullable.make(nextMedia))
        | _ => state
        }
      | _ => state
      }
    | EmbedRemoveImage({image}) =>
      switch state.embed.media {
      | Nullable.Value(T.Images({images}) | Gallery({images})) =>
        let nextLabels = ref(state.labels)
        let remainingImages =
          images->Array.filter(current => (current->imageSource).id != (image->imageSource).id)
        let nextMedia = if remainingImages->Array.length == 0 {
          if !V.isTruthy(state.embed.link) {
            nextLabels.contents = []
          }
          Nullable.undefined
        } else {
          Nullable.make(imagesToMediaVariant(remainingImages))
        }
        withLabelsAndMedia(state, nextLabels.contents, nextMedia)
      | _ => state
      }
    | EmbedAddVideo({asset, abortController, telemetry}) =>
      let prevMedia = state.embed.media
      let nextMedia = if V.isTruthy(prevMedia) {
        prevMedia
      } else {
        Nullable.make(T.Video({video: Video.createVideoState(asset, abortController, telemetry)}))
      }
      withMedia(state, nextMedia)
    | EmbedUpdateVideo({videoAction}) =>
      let prevMedia = state.embed.media
      let nextMedia = switch prevMedia {
      | Nullable.Value(media) =>
        switch media {
        | T.Video({video}) =>
          Nullable.make(
            closeMedia(
              dict{
                ...openMedia(media),
                "video": V.toUnknown(Video.videoReducer(video, videoAction)),
              },
            ),
          )
        | _ => prevMedia
        }
      | _ => prevMedia
      }
      withMedia(state, nextMedia)
    | EmbedRemoveVideo(_) =>
      let prevMedia = state.embed.media
      let nextMedia = switch prevMedia {
      | Nullable.Value(T.Video({video})) =>
        video->Video.abortController->Abort.abort
        Nullable.undefined
      | _ => prevMedia
      }
      let nextLabels = V.isTruthy(state.embed.link) ? state.labels : []
      withLabelsAndMedia(state, nextLabels, nextMedia)
    | EmbedAddUri({uri}) =>
      let prevQuote = state.embed.quote
      let prevLink = state.embed.link
      let nextQuote = ref(prevQuote)
      let nextLink = ref(prevLink)
      if UrlHelpers.isBskyPostUrl(uri) {
        if !V.isTruthy(prevQuote) {
          nextQuote.contents = Nullable.make(makeLink(uri))
        }
      } else if !V.isTruthy(prevLink) {
        nextLink.contents = Nullable.make(makeLink(uri))
      }
      closePost(
        dict{
          ...openPost(state),
          "embed": V.toUnknown(
            closeEmbed(
              dict{
                ...openEmbed(state.embed),
                "quote": V.toUnknown(nextQuote.contents),
                "link": V.toUnknown(nextLink.contents),
              },
            ),
          ),
        },
      )
    | EmbedRemoveLink(_) =>
      let nextLabels = V.isTruthy(state.embed.media) ? state.labels : []
      closePost(
        dict{
          ...openPost(state),
          "labels": V.toUnknown(nextLabels),
          "embed": V.toUnknown(
            closeEmbed(dict{...openEmbed(state.embed), "link": V.toUnknown(Nullable.undefined)}),
          ),
        },
      )
    | EmbedRemoveQuote(_) =>
      closePost(
        dict{
          ...openPost(state),
          "embed": V.toUnknown(
            closeEmbed(dict{...openEmbed(state.embed), "quote": V.toUnknown(Nullable.undefined)}),
          ),
        },
      )
    | EmbedAddGif({gif}) =>
      let prevMedia = state.embed.media
      let nextMedia = V.isTruthy(prevMedia) ? prevMedia : Nullable.make(T.Gif({gif, alt: ""}))
      withMedia(state, nextMedia)
    | EmbedUpdateGif({alt}) =>
      let prevMedia = state.embed.media
      let nextMedia = switch prevMedia {
      | Nullable.Value(media) =>
        switch media {
        | T.Gif(_) => Nullable.make(closeMedia(dict{...openMedia(media), "alt": V.toUnknown(alt)}))
        | _ => prevMedia
        }
      | _ => prevMedia
      }
      withMedia(state, nextMedia)
    | EmbedRemoveGif(_) =>
      let prevMedia = state.embed.media
      let nextMedia = switch prevMedia {
      | Nullable.Value(T.Gif(_)) => Nullable.undefined
      | _ => prevMedia
      }
      withMedia(state, nextMedia)
    | PollAdd(_) =>
      if state->poll->Option.isSome || hasRecordEmbed(state.embed) {
        state
      } else {
        closePost(dict{...openPost(state), "poll": V.toUnknown(PollState.createPollDraft())})
      }
    | PollRemove(_) => closePost(dict{...openPost(state), "poll": V.toUnknown(Nullable.undefined)})
    | PollAddOption(_) =>
      switch state->poll {
      | Some(poll) =>
        closePost(dict{...openPost(state), "poll": V.toUnknown(PollState.addPollOption(poll))})
      | None => state
      }
    | PollRemoveOption({optionId}) =>
      switch state->poll {
      | Some(poll) =>
        closePost(
          dict{...openPost(state), "poll": V.toUnknown(PollState.removePollOption(poll, optionId))},
        )
      | None => state
      }
    | PollReorderOptions({optionIds}) =>
      switch state->poll {
      | Some(poll) =>
        closePost(
          dict{
            ...openPost(state),
            "poll": V.toUnknown(PollState.reorderPollOptions(poll, optionIds)),
          },
        )
      | None => state
      }
    | PollSetEnd({end}) =>
      switch state->poll {
      | Some(poll) =>
        closePost(
          dict{
            ...openPost(state),
            "poll": V.toUnknown(closePoll(dict{...openPoll(poll), "end": V.toUnknown(end)})),
          },
        )
      | None => state
      }
    | PollSetTheme({theme}) =>
      switch state->poll {
      | Some(poll) =>
        closePost(
          dict{
            ...openPost(state),
            "poll": V.toUnknown(closePoll(dict{...openPoll(poll), "theme": V.toUnknown(theme)})),
          },
        )
      | None => state
      }
    | PollUpdateOption({optionId, text}) =>
      switch state->poll {
      | Some(poll) =>
        closePost(
          dict{
            ...openPost(state),
            "poll": V.toUnknown(PollState.updatePollOption(poll, optionId, text)),
          },
        )
      | None => state
      }
    }
  }
}

let withPosts = (state: state, posts) =>
  closeState(
    dict{
      ...openState(state),
      "isDirty": V.toUnknown(true),
      "thread": V.toUnknown(
        closeThread(dict{...openThread(state.thread), "posts": V.toUnknown(posts)}),
      ),
    },
  )

let withFocusedPosts = (state: state, activePostIndex, posts) =>
  closeState(
    dict{
      ...openState(state),
      "isDirty": V.toUnknown(true),
      "activePostIndex": V.toUnknown(activePostIndex),
      "mutableNeedsFocusActive": V.toUnknown(true),
      "thread": V.toUnknown(
        closeThread(dict{...openThread(state.thread), "posts": V.toUnknown(posts)}),
      ),
    },
  )

let composerReducer = (state: state, action: action): state =>
  switch action {
  | T.UpdatePostgate({postgate}) =>
    closeState(
      dict{
        ...openState(state),
        "isDirty": V.toUnknown(true),
        "thread": V.toUnknown(
          closeThread(dict{...openThread(state.thread), "postgate": V.toUnknown(postgate)}),
        ),
      },
    )
  | UpdateThreadgate({threadgate}) =>
    closeState(
      dict{
        ...openState(state),
        "isDirty": V.toUnknown(true),
        "thread": V.toUnknown(
          closeThread(dict{...openThread(state.thread), "threadgate": V.toUnknown(threadgate)}),
        ),
      },
    )
  | UpdatePost({postId, postAction}) =>
    let previousPosts = state.thread.posts
    let postIndex = state.thread.posts->Array.findIndex(post => post.id == postId)
    let nextPosts = if postIndex != -1 {
      let next = state.thread.posts->Array.copy
      next->Array.setUnsafe(
        postIndex,
        postReducer(state.thread.posts->Array.getUnsafe(postIndex), postAction),
      )
      next
    } else {
      previousPosts
    }
    withPosts(state, nextPosts)
  | AddPost(_) =>
    let activePostIndex = state.activePostIndex
    let nextPosts = state.thread.posts->Array.asIterable->Array.fromIterable
    nextPosts->Array.splice(
      ~start=activePostIndex + 1,
      ~remove=0,
      ~insert=[
        {
          T.id: Bindings.Nanoid.nonSecure(),
          richtext: RichText.makeText({text: ""}),
          shortenedGraphemeLength: 0,
          labels: [],
          embed: blankEmbed(),
        },
      ],
    )
    withFocusedPosts(state, activePostIndex + 1, nextPosts)
  | RemovePost({postId}) =>
    if state.thread.posts->Array.length < 2 {
      state
    } else {
      let nextActivePostIndex = ref(state.activePostIndex)
      let indexToRemove = state.thread.posts->Array.findIndex(post => post.id == postId)
      let nextPosts = [...state.thread.posts]
      if indexToRemove != -1 {
        let postToRemove = state.thread.posts->Array.getUnsafe(indexToRemove)
        switch postToRemove.embed.media {
        | Nullable.Value(T.Video({video})) => video->Video.abortController->Abort.abort
        | _ => ()
        }
        nextPosts->Array.splice(~start=indexToRemove, ~remove=1, ~insert=[])
        nextActivePostIndex.contents = max(0, indexToRemove - 1)
      }
      withFocusedPosts(state, nextActivePostIndex.contents, nextPosts)
    }
  | FocusPost({postId}) =>
    let nextActivePostIndex = state.thread.posts->Array.findIndex(post => post.id == postId)
    if nextActivePostIndex == -1 {
      state
    } else {
      closeState(dict{...openState(state), "activePostIndex": V.toUnknown(nextActivePostIndex)})
    }
  | RestoreFromDraft({
      draftId,
      posts,
      threadgateAllow,
      postgateEmbeddingRules,
      loadedMedia,
      originalLocalRefs,
    }) => {
      T.activePostIndex: 0,
      mutableNeedsFocusActive: true,
      draftId,
      isDirty: false,
      loadedMediaMap: loadedMedia,
      originalLocalRefs,
      thread: {
        posts,
        postgate: createPostgateRecord({post: "", embeddingRules: postgateEmbeddingRules}),
        threadgate: makeThreadgate(threadgateAllow),
      },
    }
  | Clear({initInteractionSettings}) =>
    createComposerState({
      T.initText: Nullable.undefined,
      initMention: Nullable.undefined,
      initImageUris: Nullable.make([]),
      initQuoteUri: Nullable.undefined,
      initInteractionSettings,
    })
  | MarkSaved({draftId}) =>
    closeState(
      dict{
        ...openState(state),
        "isDirty": V.toUnknown(false),
        "draftId": V.toUnknown(draftId),
      },
    )
  }
