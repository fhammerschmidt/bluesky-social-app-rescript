module Types = GroupedNotificationTypes
module Profile = ProfileModeration
module Post = RescriptAtproto.PostView
module PostRecord = RescriptAtproto.PostRecord

type notificationModerationArgs = {
  moderationOpts: option<Profile.options>,
  hiddenReplyUris: Set.t<string>,
}

@get
external moderationOpts: notificationModerationArgs => option<Profile.options> = "moderationOpts"

@get external hiddenReplyUris: notificationModerationArgs => Set.t<string> = "hiddenReplyUris"
@module("#/env") external isNative: bool = "IS_NATIVE"
@get external actorLabels: Profile.view => Nullable.t<array<UseLabelInfo.label>> = "labels"

let isFollowing = actor =>
  switch Profile.viewer(actor) {
  | Nullable.Value(viewer) => JsValue.isTruthy(Profile.following(viewer))
  | _ => false
  }

let isActorHidden = (actor, opts) => {
  let offense = switch actorLabels(actor) {
  | Nullable.Value(labels) => JsArray.some(labels, Moderation.labelIsHideableOffense)
  | _ => false
  }
  if offense {
    true
  } else if !JsValue.isTruthy(opts) || isFollowing(actor) {
    false
  } else {
    Profile.moderate(actor, Option.getUnsafe(opts))->Profile.ui("contentList")->Profile.filter
  }
}

let isSubscribedPostHidden = (post, opts) =>
  if !JsValue.isTruthy(opts) || isFollowing(PostModeration.author(post)) {
    false
  } else {
    PostModeration.moderatePost(post, Option.getUnsafe(opts))
    ->Profile.ui("contentList")
    ->Profile.filter
  }

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: LexiconBindings.schema<PostRecord.t<SdkRichText.facet>> = "post"

@get external checkedRecord: Post.t => PostRecord.t<SdkRichText.facet> = "record"

let hasMutedWordInPost = (post, opts) =>
  if !JsValue.isTruthy(opts) || !LexiconBindings.isType(postSchema, Post.record(post)) {
    false
  } else {
    MutedWords.hasMutedWordInPost({
      mutedWords: MutedWords.mutedWords(MutedWords.preferences(Option.getUnsafe(opts))),
      text: PostRecord.text(checkedRecord(post)),
      facets: PostRecord.facets(checkedRecord(post)),
      outlineTags: PostRecord.tags(checkedRecord(post)),
      languages: PostRecord.langs(checkedRecord(post)),
      actor: PostModeration.author(post),
    })
  }

// These projections are used only inside their corresponding tag branches.
// Read the fields where the original JS evaluates them, including repeated reads.
@get external actors: Types.notificationView => Types.nonEmptyArray<Types.profile> = "actors"
@get external actorDids: Types.notificationView => array<string> = "actorDids"
@get external actor: Types.notificationView => Types.profile = "actor"
@get external items: Types.notificationView => Types.nonEmptyArray<Types.subscribedItem> = "items"
@get external postUris: Types.notificationView => array<string> = "postUris"
@get external post: Types.notificationView => Types.post = "post"
@get external itemActor: Types.subscribedItem => Types.profile = "actor"
@get external itemPost: Types.subscribedItem => Types.post = "post"

// Web object spread creates data properties before evaluating overrides;
// native Babel's Object.assign evaluates overrides before copying the source.
external copiedNotification: dict<unknown> => Types.notificationView = "%identity"

let defineData = (target, key, value) =>
  JsObject.defineProperty(
    target,
    JsObject.String(key),
    {value: JsValue.toUnknown(value), enumerable: true, configurable: true, writable: true},
  )->ignore

let copyActors = (notification, actors, hiddenDids) => {
  let filteredDids = () =>
    JsArray.filter(actorDids(notification), did => !(hiddenDids->Set.has(did)))
  if isNative {
    JsObject.copyWithOverrides(notification, {"actors": actors, "actorDids": filteredDids()})
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, notification)
    defineData(target, "actors", actors)
    defineData(target, "actorDids", filteredDids())
    copiedNotification(target)
  }
}

let copyItems = (notification, items, hiddenUris) => {
  let filteredUris = () =>
    JsArray.filter(postUris(notification), uri => !(hiddenUris->Set.has(uri)))
  if isNative {
    JsObject.copyWithOverrides(notification, {"items": items, "postUris": filteredUris()})
  } else {
    let target = dict{}
    JsObject.copyOwnEnumerableTo(target, notification)
    defineData(target, "items", items)
    defineData(target, "postUris", filteredUris())
    copiedNotification(target)
  }
}

let moderateNotification = (notification, args) => {
  let opts = moderationOpts(args)
  let hiddenReplies = hiddenReplyUris(args)
  // The raw SDK tag may be unfamiliar; preserve the original fallthrough.
  switch (Types.kind(notification) :> string) {
  | "like" | "repost" | "likeViaRepost" | "repostViaRepost" | "generatorLike" | "follow" =>
    let hiddenDids = Set.fromArray(
      JsArray.map(
        JsArray.filter(Types.asArray(actors(notification)), actor => isActorHidden(actor, opts)),
        Profile.did,
      ),
    )
    if hiddenDids->Set.size === 0 {
      Some(notification)
    } else {
      let? Some(actors) = Types.toNonEmpty(
        JsArray.filter(Types.asArray(actors(notification)), actor =>
          !(hiddenDids->Set.has(Profile.did(actor)))
        ),
      )
      Some(copyActors(notification, actors, hiddenDids))
    }
  | "multiPostLike"
  | "multiPostRepost"
  | "multiPostLikeViaRepost"
  | "multiPostRepostViaRepost"
  | "followBack"
  | "verified"
  | "unverified"
  | "starterPackJoined"
  | "contactMatch" =>
    isActorHidden(actor(notification), opts) ? None : Some(notification)
  | "subscribedPost" =>
    let hiddenUris = Set.fromArray(
      JsArray.map(
        JsArray.filter(Types.asArray(items(notification)), item =>
          isActorHidden(itemActor(item), opts) ||
          hasMutedWordInPost(itemPost(item), opts) ||
          isSubscribedPostHidden(itemPost(item), opts)
        ),
        item => Post.uri(itemPost(item)),
      ),
    )
    if hiddenUris->Set.size === 0 {
      Some(notification)
    } else {
      let? Some(items) = Types.toNonEmpty(
        JsArray.filter(Types.asArray(items(notification)), item =>
          !(hiddenUris->Set.has(Post.uri(itemPost(item))))
        ),
      )
      Some(copyItems(notification, items, hiddenUris))
    }
  | "reply" | "quote" | "mention" =>
    if (
      (Types.kind(notification) :> string) === "reply" &&
        hiddenReplies->Set.has(Post.uri(post(notification)))
    ) {
      None
    } else if (
      JsValue.isTruthy(opts) &&
      PostModeration.moderatePost(post(notification), Option.getUnsafe(opts))
      ->Profile.ui("contentList")
      ->Profile.filter
    ) {
      None
    } else {
      Some(notification)
    }
  | _ => None
  }
}
