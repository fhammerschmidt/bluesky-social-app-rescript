module T = ComposerDraftTypes
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
module Lex = LexiconBindings

@module("#/lib/api/resolve") @instanceOf("EmbeddingDisabledError")
type embeddingDisabledError = private JsError.t

@unboxed
type quoteError =
  | EmbeddingDisabled(embeddingDisabledError)
  | OtherObject(dict<unknown>)
  | OtherString(string)
  | OtherNumber(float)
  | OtherBoolean(bool)
  | OtherBigInt(bigint)
  | OtherSymbol(Symbol.t)
  | OtherFunction(unit => unknown)

type resolved
@get external type_: resolved => string = "type"
@get external kind: resolved => option<string> = "kind"
@get external rawView: resolved => unknown = "view"

type viewer = {
  blocking: Nullable.t<string>,
  blockedBy: Nullable.t<bool>,
  blockingByList: Nullable.t<unknown>,
}

type author = {viewer: Nullable.t<viewer>}
type postView = {author: author}
@get external postView: resolved => postView = "view"

type problemKind = [#error | #warning]
type problem = {message: string, @as("type") kind: problemKind}
type toastOptions = {@as("type") kind: problemKind}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

let useQuoteValidation = (
  uncheckedQuoteUri,
  uncheckedQuote,
  uncheckedQuoteError,
  thread: T.thread,
  composerDispatch,
) => {
  let l = Lingui.useLingui().translate
  React.useEffect5(() => {
    switch uncheckedQuoteUri {
    | Some(uri) if V.isTruthy(uri) =>
      let problem = switch uncheckedQuoteError {
      | Nullable.Value(error) if V.isTruthy(error) =>
        Some(
          switch error {
          | EmbeddingDisabled(_) => {
              message: l(Lingui.msg({message: "This post's author has disabled quote posts."})),
              kind: #warning,
            }
          | _ => {
              message: l(Lingui.msg({message: "Couldn’t load the post to quote"})),
              kind: #error,
            }
          },
        )
      | _ =>
        switch uncheckedQuote {
        | Nullable.Value(quote) if type_(quote) == "record" && kind(quote) == Some("post") =>
          switch postView(quote).author.viewer {
          | Nullable.Value(viewer)
            if V.isTruthy(viewer.blocking) ||
            V.isTruthy(viewer.blockedBy) ||
            V.isTruthy(viewer.blockingByList) =>
            Some({
              message: l(Lingui.msg({message: "Cannot interact with a blocked user"})),
              kind: #warning,
            })
          | _ => None
          }
        | _ => None
        }
      }
      switch problem {
      | Some(problem) =>
        switch thread.posts->Array.find(post =>
          switch post.T.embed.quote {
          | Nullable.Value(quote) => quote.uri == uri
          | _ => false
          }
        ) {
        | Some(post) =>
          composerDispatch(
            T.UpdatePost({postId: post.id, postAction: EmbedRemoveQuote({})}),
          )->ignore
          showToast(problem.message, {kind: problem.kind})
        | None => ()
        }
      | None => ()
      }
    | _ => ()
    }
    None
  }, (uncheckedQuoteUri, uncheckedQuote, uncheckedQuoteError, thread, l))
}

type queryResult = {data: Nullable.t<resolved>}

let hasUnavailableChatInvite = queries =>
  queries->Array.some(query =>
    switch query.data {
    | Nullable.Value(data) if type_(data) == "chat-invite" =>
      !Lex.isType(DmLexicon.joinLinkPreview, rawView(data))
    | _ => false
    }
  )

type method
@module("#/lexicons") @scope(("app", "bsky", "draft")) external createDraft: method = "createDraft"

@module("#/lib/xrpc-error")
external matchError: (unknown, method) => option<[#DraftLimitReached]> = "matchXrpcError"

let useDraftSaveError = () => {
  let l = Lingui.useLingui().translate
  React.useCallback1(error =>
    if matchError(error, createDraft) == Some(#DraftLimitReached) {
      l(Lingui.msg({message: "You've reached the maximum number of drafts"}))
    } else {
      l(Lingui.msg({message: "Failed to save draft"}))
    }
  , [l])
}

type draftSaveMetric = {
  isNewDraft: bool,
  hasText: bool,
  hasImages: bool,
  hasVideo: bool,
  hasGif: bool,
  hasQuote: bool,
  hasLink: bool,
  postCount: int,
  textLength: int,
}

@send
external draftSaveMetric: (ComposerClose.analytics, @as("draft:save") _, draftSaveMetric) => unit =
  "metric"

let reportDraftSaved = (ax, posts: array<T.post>, isNewDraft) => {
  ax->draftSaveMetric({
    isNewDraft,
    hasText: posts->Array.some(post =>
      post.T.richtext->Bindings.RichText.text->String.trim->String.length > 0
    ),
    hasImages: posts->Array.some(post =>
      switch post.embed.media {
      | Nullable.Value(Images(_) | Gallery(_)) => true
      | _ => false
      }
    ),
    hasVideo: posts->Array.some(post =>
      switch post.embed.media {
      | Nullable.Value(Video(_)) => true
      | _ => false
      }
    ),
    hasGif: posts->Array.some(post =>
      switch post.embed.media {
      | Nullable.Value(Gif(_)) => true
      | _ => false
      }
    ),
    hasQuote: posts->Array.some(post => V.isTruthy(post.embed.quote)),
    hasLink: posts->Array.some(post => V.isTruthy(post.embed.link)),
    postCount: posts->Array.length,
    textLength: (posts->Array.getUnsafe(0)).richtext->Bindings.RichText.text->String.length,
  })
}

let validatePublishPolls = (posts: array<T.post>, composerDispatch, setPollQuestionErrorKey) =>
  if (
    posts->Array.some(post =>
      switch post.poll {
      | Some(poll) if V.isTruthy(poll) => PollState.hasPollEndPassed(poll.end, None)
      | _ => false
      }
    )
  ) {
    false
  } else {
    switch posts->Array.find(post =>
      switch post.poll {
      | Some(poll) if V.isTruthy(poll) =>
        !PollState.hasVisibleText(post.richtext->Bindings.RichText.text)
      | _ => false
      }
    ) {
    | Some(post) =>
      composerDispatch(T.FocusPost({postId: post.id}))->ignore
      Bindings.NativeApi.Keyboard.dismiss()
      setPollQuestionErrorKey(key => key +. 1.)
      false
    | None => true
    }
  }

let forEachShareableInvite = (queries, callback) =>
  queries->Array.forEach(query =>
    switch query.data {
    | Nullable.Value(data) if type_(data) == "chat-invite" =>
      switch Lex.asType(ChatInviteUi.previewSchema, rawView(data)) {
      | Nullable.Value(preview) => callback(preview.ChatInviteUi.convoId)->ignore
      | _ => ()
      }
    | _ => ()
    }
  )
