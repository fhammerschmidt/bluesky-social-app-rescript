open ThreadQueryModel

@module("#/env") external isWeb: bool = "IS_WEB"

type emptyUi = {}
type skeletonKind = [#anchor | #reply | #replyComposer]

// These constructors are the initial rows. The traversal fills in UI
// metadata on native objects after it determines branch boundaries.
@tag("type")
type row =
  | @as("threadPostNoUnauthenticated")
  Restricted({key: string, uri: string, depth: float, value: apiValue, ui: emptyUi})
  | @as("threadPostNotFound") NotFound({key: string, uri: string, depth: float, value: apiValue})
  | @as("threadPostBlocked") Blocked({key: string, uri: string, depth: float, value: apiValue})
  | @as("threadPost")
  Post({
      key: string,
      uri: string,
      depth: float,
      value: postValue,
      isBlurred: bool,
      moderation: ProfileModeration.decision,
      ui: emptyUi,
    })
  | @as("readMore")
  ReadMore({
      key: string,
      href: string,
      moreReplies: float,
      depth: float,
      skippedIndentIndices: Set.t<float>,
    })
  | @as("readMoreUp") ReadMoreUp({key: string, href: string})
  | @as("skeleton") Skeleton({key: string, item: skeletonKind})
  | @as("replyComposer") ReplyComposer({key: string})
  | @as("showOtherReplies") ShowOtherReplies({key: string, onPress: unit => unit})

@get external itemUri: apiItem => string = "uri"
@get external itemDepth: apiItem => float = "depth"
@get external itemValue: apiItem => apiValue = "value"

let threadPostNoUnauthenticated = item => {
  let uri = itemUri(item)
  let depth = itemDepth(item)
  let value = itemValue(item)
  Restricted({key: uri, uri, depth, value, ui: {}})
}

let threadPostNotFound = item => {
  let uri = itemUri(item)
  let depth = itemDepth(item)
  let value = itemValue(item)
  NotFound({key: uri, uri, depth, value})
}

let threadPostBlocked = item => {
  let uri = itemUri(item)
  let depth = itemDepth(item)
  let value = itemValue(item)
  Blocked({key: uri, uri, depth, value})
}

type postInput = {
  uri: string,
  depth: float,
  value: postValue,
  moderationOpts: ProfileModeration.options,
  threadgateHiddenReplies: Set.t<string>,
}

@get external inputUri: postInput => string = "uri"
@get external inputDepth: postInput => float = "depth"
@get external inputValue: postInput => postValue = "value"
@get external inputModeration: postInput => ProfileModeration.options = "moderationOpts"
@get external inputHidden: postInput => Set.t<string> = "threadgateHiddenReplies"

// The original native target lowers object spread to Object.assign; web
// retains own-property spread (including enumerable symbols and data
// descriptors). Do not reconstruct a closed record from the API payload.
external copiedPostValue: dict<unknown> => postValue = "%identity"
type postOverride = {post: RescriptAtproto.PostView.t}

let copyPostValue = (value: postValue) => {
  if isWeb {
    let copy = JsObject.omitOwnEnumerable(value, [])
    JsObject.defineProperty(
      copy,
      JsObject.String("post"),
      {
        value: JsValue.toUnknown(value.post),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->copiedPostValue
  } else {
    JsObject.copyWithOverrides(value, {post: value.post})
  }
}

let threadPost = input => {
  let uri = inputUri(input)
  let depth = inputDepth(input)
  let value = inputValue(input)
  let moderationOpts = inputModeration(input)
  let threadgateHiddenReplies = inputHidden(input)
  let moderation = PostModeration.moderatePost(value.post, moderationOpts)
  let modui = ProfileModeration.ui(moderation, "contentList")
  let blurred = ProfileModeration.blur(modui) || ProfileModeration.filter(modui)
  let firstBlur = ProfileModeration.blurs(modui)->JsArray.getNullable(0)
  let firstCause = JsValue.isTruthy(firstBlur)
    ? firstBlur
    : ProfileModeration.filters(modui)->JsArray.getNullable(0)
  let muted = switch firstCause {
  | Nullable.Value(cause) => ProfileModeration.causeType(cause) === "muted"
  | _ => false
  }
  let hiddenByThreadgate = threadgateHiddenReplies->Set.has(uri)
  let isOwnPost =
    Some(RescriptAtproto.PostView.authorDid(value.post)) === SdkModeration.userDid(moderationOpts)
  let isBlurred = (hiddenByThreadgate || blurred || muted) && !isOwnPost
  Post({key: uri, uri, depth, value: copyPostValue(value), isBlurred, moderation, ui: {}})
}

@module("#/lib/routes/links") @variadic
external makeProfileLink: (AvatarPreviewUi.profileLink, array<string>) => string = "makeProfileLink"

let postHref = (postData: postData) => {
  let uri = RescriptAtproto.AtUri.make(postData.uri)
  makeProfileLink(
    {did: RescriptAtproto.AtUri.host(uri), handle: postData.authorHandle},
    ["post", RescriptAtproto.AtUri.rkey(uri)],
  )
}

@get external metadataDepth: metadata => float = "depth"
@get external metadataReplies: metadata => float = "repliesUnhydrated"
@get external metadataSkipped: metadata => Set.t<float> = "skippedIndentIndices"
@get external metadataPostData: metadata => postData = "postData"

let readMore = metadata => {
  let depth = metadataDepth(metadata)
  let moreReplies = metadataReplies(metadata)
  let skippedIndentIndices = metadataSkipped(metadata)
  let postData = metadataPostData(metadata)
  let href = postHref(postData)
  ReadMore({key: "readMore:" ++ postData.uri, href, moreReplies, depth, skippedIndentIndices})
}

let readMoreUp = metadata => {
  let postData = metadataPostData(metadata)
  let href = postHref(postData)
  ReadMoreUp({key: "readMoreUp:" ++ postData.uri, href})
}

type skeletonInput = {key: string, item: skeletonKind}
@get external skeletonKey: skeletonInput => string = "key"
@get external skeletonItem: skeletonInput => skeletonKind = "item"

let skeleton = input => {
  let key = skeletonKey(input)
  let item = skeletonItem(input)
  Skeleton({key, item})
}

type placeholder = {@as("$type") tag: string, uri: string, depth: float, value: postValue}
type numbering = {opThreadPostIndex: float, opThreadPostCount: float}

let postViewToThreadPlaceholder = (post, postNumbering: Nullable.t<numbering>) => {
  let uri = RescriptAtproto.PostView.uri(post)
  let prefix = dict{
    "$type": JsValue.toUnknown("app.bsky.unspecced.defs#threadItemPost"),
    "post": JsValue.toUnknown(post),
    "opThread": JsValue.toUnknown(JsValue.isTruthy(postNumbering)),
  }
  let suffix = dict{
    "moreParents": JsValue.toUnknown(false),
    "moreReplies": JsValue.toUnknown(0.0),
    "hiddenByThreadgate": JsValue.toUnknown(false),
    "mutedByViewer": JsValue.toUnknown(false),
  }
  let value = if isWeb {
    switch postNumbering {
    | Nullable.Value(numbering) => JsObject.copyOwnEnumerableTo(prefix, numbering)
    | _ => ()
    }
    JsObject.copyOwnEnumerableTo(prefix, suffix)
    prefix
  } else {
    JsObject.assignTwo(prefix, postNumbering, suffix)
  }
  {
    tag: "app.bsky.unspecced.getPostThreadV2#threadItem",
    uri,
    depth: 0.0,
    value: copiedPostValue(value),
  }
}
