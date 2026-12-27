module PostView = RescriptAtproto.PostView
module Lexicon = LexiconBindings

type edit = {
  cid: RescriptAtproto.Identifiers.cidString,
  record: unknown,
  editedAt: string,
  embed: unknown,
}

// These are independent optimistic patch fields, not mutually exclusive
// states. Presence of an own/ inherited key and its raw value are significant.
type patch = {
  likeUri?: Nullable.t<string>,
  repostUri?: Nullable.t<string>,
  isDeleted?: bool,
  embed?: unknown,
  pinned?: bool,
  optimisticReplyCount?: Nullable.t<float>,
  bookmarked?: Nullable.t<bool>,
  edit?: Nullable.t<edit>,
}

// Own undefined clears the raw JS shadow field; the optional Nullable record
// representation would box it. These are required foreign ABI fields.
@obj external likePatch: (~likeUri: Nullable.t<string>) => patch = ""
@obj external repostPatch: (~repostUri: Nullable.t<string>) => patch = ""

// The unboxed variant needs a recognized object representation. Only this
// module can construct the private raw shadow view from a complete SDK post.
type shadowedPost = private {uri: string}
external shadowView: PostView.t => shadowedPost = "%identity"
external asPostView: shadowedPost => PostView.t = "%identity"

@unboxed
type shadowed = Tombstone(Symbol.t) | Post(shadowedPost)

let \"POST_TOMBSTONE" = Symbol.make("PostTombstone")
let emitter = EventEmitter3.make()
let shadows: WeakMap.t<PostView.t, patch> = WeakMap.make()

@get external deleted: patch => bool = "isDeleted"
@get external likeRaw: patch => Nullable.t<string> = "likeUri"
@get external repostRaw: patch => Nullable.t<string> = "repostUri"
@get external bookmarked: patch => Nullable.t<bool> = "bookmarked"
@get external pinned: patch => Nullable.t<bool> = "pinned"
@get external optimisticReplies: patch => Nullable.t<float> = "optimisticReplyCount"
@get external shadowEmbed: patch => unknown = "embed"
@get external shadowEdit: patch => Nullable.t<edit> = "edit"
@get external likeCount: PostView.t => Nullable.t<float> = "likeCount"
@get external bookmarkCount: PostView.t => Nullable.t<float> = "bookmarkCount"
@get external repostCount: PostView.t => Nullable.t<float> = "repostCount"
@get external replyCount: PostView.t => Nullable.t<float> = "replyCount"
@get external editedAt: PostView.t => Nullable.t<string> = "editedAt"
type viewer
@get external viewer: PostView.t => Nullable.t<viewer> = "viewer"
@get external viewerLike: viewer => Nullable.t<string> = "like"
@get external viewerRepost: viewer => Nullable.t<string> = "repost"
@get external viewerBookmarked: viewer => Nullable.t<bool> = "bookmarked"
@get external viewerPinned: viewer => Nullable.t<bool> = "pinned"

let fromViewer = (post, getter) =>
  switch viewer(post) {
  | Nullable.Value(viewer) => getter(viewer)
  | _ => Nullable.undefined
  }

@module("#/lexicons") @scope(("app", "bsky", "embed", "record"))
external recordView: Lexicon.schema<unknown> = "view"

@module("#/lexicons") @scope(("app", "bsky", "embed", "recordWithMedia"))
external recordWithMediaView: Lexicon.schema<unknown> = "view"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: Lexicon.schema<unknown> = "post"

let orZero = value =>
  switch value {
  | Nullable.Value(value) => value
  | _ => 0.0
  }

let orUndefined = value =>
  switch value {
  | Nullable.Value(value) => Nullable.make(value)
  | _ => Nullable.undefined
  }

let adjustCount = (count, wasSet, isSet) => {
  let count = if wasSet && !isSet {
    count - 1.0
  } else if !wasSet && isSet {
    count + 1.0
  } else {
    count
  }
  Math.max(0.0, count)
}

// The result is a shallow copy of the complete original typed SDK record plus
// only the same named fields as the original shadow merge. Preserve all open
// fields and symbols rather than reconstructing a closed representation.
external copiedPostView: dict<unknown> => shadowedPost = "%identity"

type appliedEdit = {cid: RescriptAtproto.Identifiers.cidString, record: unknown, editedAt: string}

type viewerOverrides = {
  like: Nullable.t<string>,
  repost: Nullable.t<string>,
  pinned: Nullable.t<bool>,
  bookmarked: Nullable.t<bool>,
}

type postOverrides = {
  embed: unknown,
  likeCount: float,
  repostCount: float,
  replyCount: float,
  bookmarkCount: float,
  viewer: dict<unknown>,
}

let mergeShadow = (post, shadow) => {
  if deleted(shadow) {
    Tombstone(\"POST_TOMBSTONE")
  } else {
    let likes = orZero(likeCount(post))
    let likes = if JsObject.hasProperty(shadow, "likeUri") {
      adjustCount(
        likes,
        JsValue.isTruthy(fromViewer(post, viewerLike)),
        JsValue.isTruthy(likeRaw(shadow)),
      )
    } else {
      likes
    }
    let bookmarks = orZero(bookmarkCount(post))
    let bookmarks = if JsObject.hasProperty(shadow, "bookmarked") {
      adjustCount(
        bookmarks,
        JsValue.isTruthy(fromViewer(post, viewerBookmarked)),
        JsValue.isTruthy(bookmarked(shadow)),
      )
    } else {
      bookmarks
    }
    let reposts = orZero(repostCount(post))
    let reposts = if JsObject.hasProperty(shadow, "repostUri") {
      adjustCount(
        reposts,
        JsValue.isTruthy(fromViewer(post, viewerRepost)),
        JsValue.isTruthy(repostRaw(shadow)),
      )
    } else {
      reposts
    }
    let replies = orZero(replyCount(post))
    let replies = if JsObject.hasProperty(shadow, "optimisticReplyCount") {
      switch optimisticReplies(shadow) {
      | Nullable.Value(value) => value
      | _ => replies
      }
    } else {
      replies
    }
    let embed = if (
      JsObject.hasProperty(shadow, "embed") &&
      ((Lexicon.isType(recordView, PostView.embed(post)) &&
      Lexicon.isType(recordView, shadowEmbed(shadow))) ||
        (Lexicon.isType(recordWithMediaView, PostView.embed(post)) &&
        Lexicon.isType(recordWithMediaView, shadowEmbed(shadow))))
    ) {
      shadowEmbed(shadow)
    } else {
      JsValue.toUnknown(Nullable.undefined)
    }
    // Once a refetch supplies the edited version, the server view wins.
    let edit = if JsValue.isTruthy(shadowEdit(shadow)) && !JsValue.isTruthy(editedAt(post)) {
      shadowEdit(shadow)
    } else {
      Nullable.undefined
    }
    // The existing app's production Babel pipeline uses native Object.assign
    // for these object spreads. Preserve its argument/getter order exactly.
    let editPatch = switch edit {
    | Nullable.Value(edit) if JsValue.isTruthy(edit) =>
      JsValue.toUnknown(
        ({cid: edit.cid, record: edit.record, editedAt: edit.editedAt}: appliedEdit),
      )
    | _ => JsValue.toUnknown(edit)
    }
    let embed = if JsValue.isTruthy(embed) {
      embed
    } else {
      let editedEmbed = switch edit {
      | Nullable.Value(edit) => edit.embed
      | _ => JsValue.toUnknown(Nullable.undefined)
      }
      JsValue.isTruthy(editedEmbed) ? editedEmbed : PostView.embed(post)
    }
    let currentViewer = viewer(post)
    let viewerSource = JsValue.isTruthy(currentViewer)
      ? JsValue.toUnknown(currentViewer)
      : JsValue.toUnknown(dict{})
    let copiedViewer = JsObject.assignTwo(
      dict{},
      viewerSource,
      (
        {
          like: orUndefined(
            JsObject.hasProperty(shadow, "likeUri")
              ? likeRaw(shadow)
              : fromViewer(post, viewerLike),
          ),
          repost: orUndefined(
            JsObject.hasProperty(shadow, "repostUri")
              ? repostRaw(shadow)
              : fromViewer(post, viewerRepost),
          ),
          pinned: JsObject.hasProperty(shadow, "pinned")
            ? pinned(shadow)
            : fromViewer(post, viewerPinned),
          bookmarked: JsObject.hasProperty(shadow, "bookmarked")
            ? bookmarked(shadow)
            : fromViewer(post, viewerBookmarked),
        }: viewerOverrides
      ),
    )
    let copied = JsObject.assignThree(
      dict{},
      post,
      editPatch,
      (
        {
          embed,
          likeCount: likes,
          repostCount: reposts,
          replyCount: replies,
          bookmarkCount: bookmarks,
          viewer: copiedViewer,
        }: postOverrides
      ),
    )
    Post(copiedPostView(copied))
  }
}

let dangerousGetPostShadow = post => shadows->JsMap.weakGetRaw(post)

let getShadowedPost = post =>
  switch dangerousGetPostShadow(post) {
  | Nullable.Value(shadow) if JsValue.isTruthy(shadow) => mergeShadow(post, shadow)
  | _ => Post(shadowView(post))
  }

let usePostShadow = post => {
  let uri = PostView.uri(post)
  // Reads after subscribing also cover writes while the Activity is hidden.
  let shadow = React.useSyncExternalStore(
    ~subscribe=onChange => {
      emitter->EventEmitter3.addListener(uri, onChange)->ignore
      () => emitter->EventEmitter3.removeListener(uri, onChange)->ignore
    },
    ~getSnapshot=() => dangerousGetPostShadow(post),
  )
  React.useMemo2(() =>
    switch shadow {
    | Nullable.Value(shadow) if JsValue.isTruthy(shadow) => mergeShadow(post, shadow)
    | _ => Post(shadowView(post))
    }
  , (post, shadow))
}

// The original generic contract retains its input record subtype after the
// SDK post discriminator, and evaluates the post.record getter at each step.
@get external validatedRecord: shadowedPost => 'record = "record"

let getShadowedPostRecord = (post, record: 'record): 'record =>
  if (
    PostView.record(asPostView(post)) === JsValue.toUnknown(record) ||
      !Lexicon.isType(postSchema, PostView.record(asPostView(post)))
  ) {
    record
  } else {
    validatedRecord(post)
  }

@module("#/lib/batchedUpdates") external batchedUpdates: (unit => unit) => unit = "batchedUpdates"

@module("#/state/queries/LegacyPostFeedCache")
external feedPosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

@module("#/state/queries/notifications/grouped")
external notificationPosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

@module("#/state/queries/usePostThread/queryCache")
external threadPosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

@module("#/state/queries/search-posts-v2")
external searchPosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

@module("#/state/queries/QuoteQueryCache")
external quotePosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

@module("#/state/queries/explore-feed-previews")
external previewPosts: (ReactQuery.client, string) => Iterable.t<PostView.t> =
  "findAllPostsInQueryData"

external mergedPatch: dict<unknown> => patch = "%identity"

let updatePostShadow = (queryClient, uri, value) => {
  // Keep the original lazy per-cache order and write each raw cached post
  // before requesting the next iterator result; do not deduplicate by URI.
  let update = post => {
    shadows
    ->WeakMap.set(
      post,
      mergedPatch(JsObject.assignTwo(dict{}, dangerousGetPostShadow(post), value)),
    )
    ->ignore
  }
  for post of feedPosts(queryClient, uri) {
    update(post)
  }
  for post of notificationPosts(queryClient, uri) {
    update(post)
  }
  for post of threadPosts(queryClient, uri) {
    update(post)
  }
  for post of searchPosts(queryClient, uri) {
    update(post)
  }
  for post of quotePosts(queryClient, uri) {
    update(post)
  }
  for post of previewPosts(queryClient, uri) {
    update(post)
  }
  for post of (
    UseBookmarksQuery.findAllPostsInQueryData(queryClient, uri) :> Iterable.t<PostView.t>
  ) {
    update(post)
  }
  batchedUpdates(() => emitter->EventEmitter3.emitEmpty(uri)->ignore)
}
