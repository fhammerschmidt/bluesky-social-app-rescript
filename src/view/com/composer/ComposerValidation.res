module T = ComposerDraftTypes
module V = Bindings.JsValue
module RichText = Bindings.RichText
module Lingui = Bindings.Lingui
module Video = ComposerVideoState

module DraftLimits = {
  @module("#/lib/constants") external draftMaxGraphemeLength: float = "MAX_DRAFT_GRAPHEME_LENGTH"
}

let \"MAX_DRAFT_GRAPHEME_LENGTH" = DraftLimits.draftMaxGraphemeLength
@module("#/lib/constants") external maxGraphemeLength: float = "MAX_GRAPHEME_LENGTH"

let allPostsWithinLimit = posts =>
  posts->Array.every(post =>
    post.T.richtext->RichText.graphemeLength->Int.toFloat <= \"MAX_DRAFT_GRAPHEME_LENGTH"
  )

let hasPoll = posts => posts->Array.some(post => V.isTruthy(post.T.poll))

let useValidateDraftTextOrError = (posts, setError) => {
  let l = Lingui.useLingui().translate
  React.useCallback3(() => {
    let tooLong =
      posts->Array.some(post =>
        post.T.richtext->RichText.graphemeLength->Int.toFloat > \"MAX_DRAFT_GRAPHEME_LENGTH"
      )
    if tooLong {
      setError(
        l(
          Lingui.msg({
            message: Lingui.macroTemplate`One or more posts are too long to save as a draft. ${Lingui.Text(
              Lingui.pluralText(
                \"MAX_DRAFT_GRAPHEME_LENGTH",
                {
                  one: "The maximum number of characters is # character.",
                  other: "The maximum number of characters is # characters.",
                },
              ),
            )}`,
          }),
        ),
      )
      false
    } else {
      true
    }
  }, (posts, l, setError))
}

let isComposerEmpty = posts => {
  if posts->Array.length > 1 {
    false
  } else {
    let post = posts->Array.getUnsafe(0)
    post.T.richtext->RichText.text->String.trim->String.length == 0 &&
    !V.isTruthy(post.embed.media) &&
    !V.isTruthy(post.embed.quote) &&
    !V.isTruthy(post.embed.link) &&
    switch post.poll {
    | Some(poll) if V.isTruthy(poll) => !PollState.hasPollContent(poll)
    | _ => true
    }
  }
}

@get external imageAlt: T.image => Nullable.t<string> = "alt"
@get external gifAlt: T.media => Nullable.t<string> = "alt"
// The media discriminator guards the exact original access to a video state.
@get external requiredVideo: T.media => Video.state = "video"
@get external requiredLink: T.embed => T.link = "link"

let findMissingAlt = (thread: T.thread) => {
  let result = ref(None)
  let index = ref(0)
  while index.contents < thread.posts->Array.length {
    let post = thread.posts->Array.getUnsafe(index.contents)
    switch post.embed.media {
    | Nullable.Value(media) if V.isTruthy(media) =>
      let kind = T.mediaKind(media)
      if (
        (kind == "images" || kind == "gallery") &&
          T.mediaImages(media)->Array.some(img => !V.isTruthy(imageAlt(img)))
      ) {
        result.contents = Some(#images)
        break
      }
      if kind == "gif" && !V.isTruthy(gifAlt(media)) {
        result.contents = Some(#gif)
        break
      }
      if (
        kind == "video" &&
        media->requiredVideo->Video.status != "error" &&
        !V.isTruthy(media->requiredVideo->Video.altText)
      ) {
        result.contents = Some(#video)
        break
      }
    | _ => ()
    }
    index.contents = index.contents + 1
  }
  result.contents
}

let useMissingAltError = (thread, requireAltTextEnabled) => {
  let l = Lingui.useLingui().translate
  React.useMemo3(() =>
    if requireAltTextEnabled {
      switch findMissingAlt(thread) {
      | Some(#images) => Some(l(Lingui.msg({message: "One or more images is missing alt text."})))
      | Some(#gif) => Some(l(Lingui.msg({message: "One or more GIFs is missing alt text."})))
      | Some(#video) => Some(l(Lingui.msg({message: "One or more videos is missing alt text."})))
      | None => None
      }
    } else {
      None
    }
  , (thread, requireAltTextEnabled, l))
}

let linkUris = posts =>
  posts
  ->Array.filter(post => V.isTruthy(post.T.embed.link))
  ->Array.map(post => (post.T.embed->requiredLink).uri)

let hasVideoError = (post: T.post) =>
  switch post.embed.media {
  | Nullable.Value(media) if T.mediaKind(media) == "video" =>
    media->requiredVideo->Video.status == "error"
  | _ => false
  }

type publication = {
  missingAltError: option<string>,
  hasUnavailableChatInvite: bool,
  hasPollEnded: bool,
}

let canPost = (
  thread: T.thread,
  {missingAltError, hasUnavailableChatInvite, hasPollEnded}: publication,
) =>
  !V.isTruthy(missingAltError) &&
  !hasUnavailableChatInvite &&
  !hasPollEnded &&
  thread.posts->Array.some(post => !ComposerLifecycle.isEmptyPost(post)) &&
  thread.posts->Array.every(post =>
    ComposerLifecycle.isEmptyPost(post) ||
    (post.shortenedGraphemeLength->Int.toFloat <= maxGraphemeLength &&
    switch post.poll {
    | Some(poll) if V.isTruthy(poll) => PollState.isPollValid(poll)
    | _ => true
    } &&
    !hasVideoError(post))
  )

type filtered = {
  @as("type") kind: [#none | #"trailing-only" | #"non-trailing"],
  filteredThread: T.thread,
}

let getFilteredThread = (thread: T.thread): filtered => {
  let nonEmptyPosts = thread.posts->Array.filter(post => !ComposerLifecycle.isEmptyPost(post))
  if nonEmptyPosts->Array.length == thread.posts->Array.length {
    {kind: #none, filteredThread: thread}
  } else {
    let lastNonEmptyIndex = ref(-1)
    for i in thread.posts->Array.length - 1 downto 0 {
      if !ComposerLifecycle.isEmptyPost(thread.posts->Array.getUnsafe(i)) {
        lastNonEmptyIndex.contents = i
        break
      }
    }
    let hasNonTrailingEmpty =
      thread.posts->Array.someWithIndex((post, i) =>
        i < lastNonEmptyIndex.contents && ComposerLifecycle.isEmptyPost(post)
      )
    {
      kind: hasNonTrailingEmpty ? #"non-trailing" : #"trailing-only",
      filteredThread: Composer.replaceThreadPosts(thread, nonEmptyPosts),
    }
  }
}

type videoError = {postId: string, video: Video.state}

let firstErroredVideo = posts => {
  let result = ref(None)
  let index = ref(0)
  while index.contents < posts->Array.length {
    let post = posts->Array.getUnsafe(index.contents)
    switch post.T.embed.media {
    | Nullable.Value(media)
      if T.mediaKind(media) == "video" && media->requiredVideo->Video.status == "error" =>
      result.contents = Some({postId: post.id, video: requiredVideo(media)})
      break
    | _ => ()
    }
    index.contents = index.contents + 1
  }
  result.contents
}
