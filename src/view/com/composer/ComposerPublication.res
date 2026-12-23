module T = ComposerDraftTypes
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module Video = ComposerVideoTypes

@get external asset: Video.state => Nullable.t<Bindings.ExpoImagePicker.asset> = "asset"
@get external status: Video.state => string = "status"
@get external telemetry: Video.state => Nullable.t<VideoTelemetry.telemetry> = "telemetry"

let hasPendingVideo = (posts: array<T.post>) =>
  posts->Array.some(post =>
    switch post.embed.media {
    | Nullable.Value(Video({video})) => V.isTruthy(asset(video)) && status(video) != "done"
    | _ => false
    }
  )

let publishedTopicValues = (posts: array<T.post>) =>
  posts->Array.flatMap(post =>
    switch post.topic {
    | Some(topic) if V.isTruthy(topic) => [topic.value]
    | _ => []
    }
  )

let reportPublishedVideos = (posts: array<T.post>) =>
  posts->Array.forEach(post =>
    switch post.embed.media {
    | Nullable.Value(Video({video})) =>
      switch telemetry(video) {
      | Nullable.Value(telemetry) => telemetry.published()
      | _ => ()
      }
    | _ => ()
    }
  )

type logger
@module("#/logger") external logger: logger = "logger"

@module("#/lib/api/index") @instanceOf("ReplyDeletedError")
type replyDeletedError = private JsError.t

type errorReason = Bindings.JsPromise.reason

// Keep widening-only class variants internal to this classifier.
module ErrorClasses = {
  // All cases come from a safe widening; this module never constructs them.
  @@warning("-37")

  @unboxed
  type deletedReason =
    | ReplyDeleted(replyDeletedError)
    | Error(JsError.t)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  @unboxed
  type embeddingReason =
    | EmbeddingDisabled(ComposerLinkValidation.embeddingDisabledError)
    | Error(JsError.t)
    | Object(dict<unknown>)
    | String(string)
    | Number(float)
    | Boolean(bool)
    | BigInt(bigint)
    | Symbol(Symbol.t)
    | Function(unit => unknown)
    | @as(null) Null
    | @as(undefined) Undefined

  let isReplyDeleted = (error: errorReason) =>
    switch (error :> deletedReason) {
    | ReplyDeleted(_) => true
    | Error(_)
    | Object(_)
    | String(_)
    | Number(_)
    | Boolean(_)
    | BigInt(_)
    | Symbol(_)
    | Function(_)
    | Null
    | Undefined => false
    }

  let isEmbeddingDisabled = (error: errorReason) =>
    switch (error :> embeddingReason) {
    | EmbeddingDisabled(_) => true
    | Error(_)
    | Object(_)
    | String(_)
    | Number(_)
    | Boolean(_)
    | BigInt(_)
    | Symbol(_)
    | Function(_)
    | Null
    | Undefined => false
    }
}

@unboxed
type logValue = Error(JsError.t) | Text(string)

type publishErrorLog = {message: string, hasImages: bool}
@send external logError: (logger, logValue, publishErrorLog) => unit = "error"
@module("#/lib/strings/errors") external cleanError: string => string = "cleanError"

let publishErrorMessage = (error, posts: array<T.post>, i18n) => {
  let logValue = switch error {
  | Bindings.JsPromise.Error(e) => Error(e)
  | _ => Text(Bindings.JsPromise.stringify(error))
  }
  logger->logError(
    logValue,
    {
      message: "Composer: create post failed",
      hasImages: posts->Array.some(post =>
        switch post.embed.media {
        | Nullable.Value(Images(_) | Gallery(_)) => true
        | _ => false
        }
      ),
    },
  )
  let err = switch error {
  | Bindings.JsPromise.Error(e) => cleanError(JsError.message(e))
  | _ => Bindings.JsPromise.stringify(error)
  }
  if ErrorClasses.isReplyDeleted(error) || err->String.includes("not locate record") {
    i18n->Lingui.translate(
      Lingui.msg({message: "We're sorry! The post you are replying to has been deleted."}),
    )
  } else if ErrorClasses.isEmbeddingDisabled(error) {
    i18n->Lingui.translate(Lingui.msg({message: "This post's author has disabled quote posts."}))
  } else {
    err
  }
}

@module("#/state/preferences/languages")
external fromPostLanguages: array<string> => string = "fromPostLanguages"

type postCreateMetric = {
  imageCount: int,
  isReply: bool,
  isPartOfThread: bool,
  hasLink: bool,
  hasQuote: bool,
  langs: string,
  logContext: [#Composer],
}

type threadCreateMetric = {postCount: int, isReply: bool}
type inviteMetric = {convoId: string, method: [#post]}

@send
external postCreateMetric: (
  ComposerClose.analytics,
  @as("post:create") _,
  postCreateMetric,
) => unit = "metric"

@send
external threadCreateMetric: (
  ComposerClose.analytics,
  @as("thread:create") _,
  threadCreateMetric,
) => unit = "metric"

@send
external inviteMetric: (
  ComposerClose.analytics,
  @as("groupchat:inviteLink:shared") _,
  inviteMetric,
) => unit = "metric"

let reportPublishMetrics = (
  ax,
  postUri,
  posts: array<T.post>,
  replyTo,
  currentLanguages,
  queries,
) => {
  if V.isTruthy(postUri) {
    posts->Array.forEachWithIndex((post, index) =>
      ax->postCreateMetric({
        imageCount: switch post.embed.media {
        | Nullable.Value(media)
          if T.mediaKind(media) == "images" || T.mediaKind(media) == "gallery" =>
          T.mediaImages(media)->Array.length
        | _ => 0
        },
        isReply: index > 0 || V.isTruthy(replyTo),
        isPartOfThread: posts->Array.length > 1,
        hasLink: V.isTruthy(post.embed.link),
        hasQuote: V.isTruthy(post.embed.quote),
        langs: fromPostLanguages(currentLanguages),
        logContext: #Composer,
      })
    )
  }
  if posts->Array.length > 1 {
    ax->threadCreateMetric({postCount: posts->Array.length, isReply: V.isTruthy(replyTo)})
  }
  if V.isTruthy(postUri) {
    queries->ComposerLinkValidation.forEachShareableInvite(convoId => {
      ax->inviteMetric({convoId, method: #post})
    })
  }
}

type draftPostMetric = {draftAgeMs: float, wasEdited: bool}

@send
external draftPostMetric: (ComposerClose.analytics, @as("draft:post") _, draftPostMetric) => unit =
  "metric"

type cleanupLog = {draftId: string, mediaFileCount: int}
@send external logCleanup: (logger, string, cleanupLog) => unit = "debug"
type cleanup = {draftId: string, originalLocalRefs: Set.t<string>}
type languagePrefs

@send
external savePostLanguageToHistory: (languagePrefs, string) => unit = "savePostLanguageToHistory"

@module("#/state/events") external emitPostCreated: unit => unit = "emitPostCreated"

let finishPublishing = (
  ax,
  postUri,
  replyTo,
  state: T.state,
  loadedDraftCreatedAt,
  cleanupPublishedDraft,
  languagePrefs,
  currentLanguages,
) => {
  if V.isTruthy(postUri) && !V.isTruthy(replyTo) {
    emitPostCreated()
  }
  switch (state.draftId, state.originalLocalRefs) {
  | (Some(draftId), Some(originalLocalRefs))
    if V.isTruthy(draftId) && V.isTruthy(originalLocalRefs) =>
    switch loadedDraftCreatedAt {
    | Nullable.Value(createdAt) if V.isTruthy(createdAt) =>
      let draftAgeMs = Date.now() -. createdAt->Date.fromString->Date.getTime
      ax->draftPostMetric({draftAgeMs, wasEdited: state.isDirty})
    | _ => ()
    }
    logger->logCleanup(
      "post published, cleaning up draft",
      {
        draftId,
        mediaFileCount: originalLocalRefs->Set.size,
      },
    )
    cleanupPublishedDraft({draftId, originalLocalRefs})->ignore
  | _ => ()
  }
  languagePrefs->savePostLanguageToHistory(fromPostLanguages(currentLanguages))
}
