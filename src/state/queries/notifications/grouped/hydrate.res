module Types = GroupedNotificationTypes
module Lookup = GroupedNotificationHydration
module Notification = RescriptAtproto.Notification
module Lexicon = LexiconBindings

type postKind = {post: string, items: array<Lookup.actorItem>}
type viaKind = {post: string, viaRepost: string, items: array<Lookup.actorItem>}
type followItem = {actor: string, starterPack: Nullable.t<string>}
type followKind = {items: array<followItem>}
type subscribedRef = {actor: string, post: string, parent: Nullable.t<string>}
type subscribedKind = {items: array<subscribedRef>}
type generatorKind = {generator: string, items: array<Lookup.actorItem>}
type replyKind = {post: string, parent: string}
type maybeParentKind = {post: string, parent: Nullable.t<string>}
type actorKind = {actor: string}
type followBackKind = {actor: string, starterPack: Nullable.t<string>}
type joinedKind = {actor: string, starterPack: string}

type definitions = {
  likeGroup: Lexicon.schema<postKind>,
  repostGroup: Lexicon.schema<postKind>,
  likeViaRepostGroup: Lexicon.schema<viaKind>,
  repostViaRepostGroup: Lexicon.schema<viaKind>,
  multiPostLikeGroup: Lexicon.schema<Lookup.multiKind>,
  multiPostRepostGroup: Lexicon.schema<Lookup.multiKind>,
  multiPostLikeViaRepostGroup: Lexicon.schema<Lookup.multiKind>,
  multiPostRepostViaRepostGroup: Lexicon.schema<Lookup.multiKind>,
  followGroup: Lexicon.schema<followKind>,
  subscribedPostGroup: Lexicon.schema<subscribedKind>,
  generatorLikeGroup: Lexicon.schema<generatorKind>,
  replyNotification: Lexicon.schema<replyKind>,
  quoteNotification: Lexicon.schema<maybeParentKind>,
  mentionNotification: Lexicon.schema<maybeParentKind>,
  followBackNotification: Lexicon.schema<followBackKind>,
  verifiedNotification: Lexicon.schema<actorKind>,
  unverifiedNotification: Lexicon.schema<actorKind>,
  starterPackJoinedNotification: Lexicon.schema<joinedKind>,
  contactMatchNotification: Lexicon.schema<actorKind>,
}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external definitions: definitions = "getGroupedNotifications"

let defs = definitions

// The following projections preserve the raw lexicon fields and their read order.
@get external postUri: postKind => string = "post"
@get external actorItems: postKind => array<Lookup.actorItem> = "items"
@get external viaPost: viaKind => string = "post"
@get external viaItems: viaKind => array<Lookup.actorItem> = "items"
@get external viaRepost: viaKind => string = "viaRepost"
@get external followItems: followKind => array<followItem> = "items"
@get external followActorItems: followKind => array<Lookup.actorItem> = "items"
@get external followPack: followItem => Nullable.t<string> = "starterPack"
@get external subscribedItems: subscribedKind => array<subscribedRef> = "items"
@get external subscribedPostItems: subscribedKind => array<Lookup.postItem> = "items"
@get external subscribedActor: subscribedRef => string = "actor"
@get external subscribedPost: subscribedRef => string = "post"
@get external subscribedParent: subscribedRef => Nullable.t<string> = "parent"
@get external generatorUri: generatorKind => string = "generator"
@get external generatorActors: generatorKind => array<Lookup.actorItem> = "items"
@get external replyPost: replyKind => string = "post"
@get external replyParent: replyKind => string = "parent"
@get external maybePost: maybeParentKind => string = "post"
@get external maybeParent: maybeParentKind => Nullable.t<string> = "parent"
@get external actorDid: actorKind => string = "actor"
@get external followBackActor: followBackKind => string = "actor"
@get external followBackPack: followBackKind => Nullable.t<string> = "starterPack"
@get external joinedActor: joinedKind => string = "actor"
@get external joinedPack: joinedKind => string = "starterPack"

// Typed constructors keep the API-facing insertion order of the original
// object literal (base fields precede the discriminant and payload).
@obj
external groupPost: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#like | #repost],
  ~post: Types.post,
  ~actors: Types.nonEmptyArray<Types.profile>,
  ~actorDids: array<string>,
) => Types.notificationView = ""

@obj
external groupVia: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#likeViaRepost | #repostViaRepost],
  ~post: Types.post,
  ~viaRepost: string,
  ~actors: Types.nonEmptyArray<Types.profile>,
  ~actorDids: array<string>,
) => Types.notificationView = ""

@obj
external multiPost: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [
    | #multiPostLike
    | #multiPostRepost
    | #multiPostLikeViaRepost
    | #multiPostRepostViaRepost
  ],
  ~actor: Types.profile,
  ~posts: Types.nonEmptyArray<Types.post>,
  ~postUris: array<string>,
) => Types.notificationView = ""

@obj
external followGroup: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#follow],
  ~actors: Types.nonEmptyArray<Types.profile>,
  ~actorDids: array<string>,
  ~starterPack: Types.starterPack=?,
  unit,
) => Types.notificationView = ""

@obj
external subscribedGroup: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#subscribedPost],
  ~items: Types.nonEmptyArray<Types.subscribedItem>,
  ~postUris: array<string>,
) => Types.notificationView = ""

@obj
external generatorGroup: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#generatorLike],
  ~generator: Types.generator,
  ~actors: Types.nonEmptyArray<Types.profile>,
  ~actorDids: array<string>,
) => Types.notificationView = ""

@obj
external replyView: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#reply],
  ~post: Types.post,
  ~parent: Types.parentPost,
) => Types.notificationView = ""

@obj
external maybeParentView: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#quote | #mention],
  ~post: Types.post,
  ~parent: Types.parentPost=?,
  unit,
) => Types.notificationView = ""

@obj
external followBackView: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#followBack],
  ~actor: Types.profile,
  ~starterPack: Types.starterPack=?,
  unit,
) => Types.notificationView = ""

@obj
external singleActorView: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#verified | #unverified | #contactMatch],
  ~actor: Types.profile,
) => Types.notificationView = ""

@obj
external joinedView: (
  ~id: string,
  ~isRead: bool,
  ~indexedAt: string,
  ~count: float,
  ~\"type": [#starterPackJoined],
  ~actor: Types.profile,
  ~starterPack: Types.starterPack,
) => Types.notificationView = ""

let hydratePostGroup = (kind, base: Types.base, ctx, tag) => {
  let post = Lookup.resolvePost(postUri(kind), ctx)
  let group = Lookup.resolveActorGroup(actorItems(kind), ctx)
  if !JsValue.isTruthy(post) {
    None
  } else {
    let? Some(group) = group
    Some(
      groupPost(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=tag,
        ~post=Nullable.getUnsafe(post),
        ~actors=group.actors,
        ~actorDids=group.actorDids,
      ),
    )
  }
}

let hydrateViaGroup = (kind, base: Types.base, ctx, tag) => {
  let post = Lookup.resolvePost(viaPost(kind), ctx)
  let group = Lookup.resolveActorGroup(viaItems(kind), ctx)
  if !JsValue.isTruthy(post) {
    None
  } else {
    let? Some(group) = group
    Some(
      groupVia(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=tag,
        ~post=Nullable.getUnsafe(post),
        ~viaRepost=viaRepost(kind),
        ~actors=group.actors,
        ~actorDids=group.actorDids,
      ),
    )
  }
}

let hydrateMulti = (kind, base: Types.base, ctx, tag) => {
  let? Some(multi) = Lookup.resolveMultiPost(kind, ctx)
  Some(
    multiPost(
      ~id=base.id,
      ~isRead=base.isRead,
      ~indexedAt=base.indexedAt,
      ~count=base.count,
      ~\"type"=tag,
      ~actor=multi.actor,
      ~posts=multi.posts,
      ~postUris=multi.postUris,
    ),
  )
}

let hydrateFollow = (kind, base: Types.base, ctx: Lookup.context) => {
  let? Some(group) = Lookup.resolveActorGroup(followActorItems(kind), ctx)
  let packUri = switch JsArray.getNullable(followItems(kind), 0) {
  | Nullable.Value(first) => followPack(first)
  | _ => Nullable.undefined
  }
  let starterPack = if (
    JsValue.isTruthy(packUri) &&
    JsArray.every(followItems(kind), item => followPack(item) === packUri)
  ) {
    JsMap.getRaw(ctx.starterPacks, Nullable.getUnsafe(packUri))
  } else {
    Nullable.undefined
  }
  Some(
    followGroup(
      ~id=base.id,
      ~isRead=base.isRead,
      ~indexedAt=base.indexedAt,
      ~count=base.count,
      ~\"type"=#follow,
      ~actors=group.actors,
      ~actorDids=group.actorDids,
      ~starterPack=?{JsValue.isTruthy(starterPack) ? Some(Nullable.getUnsafe(starterPack)) : None},
      (),
    ),
  )
}

let hydrateSubscribed = (kind, base: Types.base, ctx) => {
  let? Some(items) = Types.toNonEmpty(
    JsArray.flatMap(subscribedItems(kind), item => {
      let actor = Lookup.resolveActor(subscribedActor(item), ctx)
      let post = Lookup.resolvePost(subscribedPost(item), ctx)
      if !JsValue.isTruthy(actor) || !JsValue.isTruthy(post) {
        []
      } else {
        let actor = Nullable.getUnsafe(actor)
        let post = Nullable.getUnsafe(post)
        [
          if JsValue.isTruthy(subscribedParent(item)) {
            {
              Types.actor,
              post,
              parent: Lookup.resolveParent(Nullable.getUnsafe(subscribedParent(item)), ctx),
            }
          } else {
            {Types.actor, post}
          },
        ]
      }
    }),
  )
  Some(
    subscribedGroup(
      ~id=base.id,
      ~isRead=base.isRead,
      ~indexedAt=base.indexedAt,
      ~count=base.count,
      ~\"type"=#subscribedPost,
      ~items,
      ~postUris=Lookup.resolvePostUris(subscribedPostItems(kind), ctx),
    ),
  )
}

let hydrateGenerator = (kind, base: Types.base, ctx: Lookup.context) => {
  let generator = JsMap.getRaw(ctx.generators, generatorUri(kind))
  let group = Lookup.resolveActorGroup(generatorActors(kind), ctx)
  if !JsValue.isTruthy(generator) {
    None
  } else {
    let? Some(group) = group
    Some(
      generatorGroup(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=#generatorLike,
        ~generator=Nullable.getUnsafe(generator),
        ~actors=group.actors,
        ~actorDids=group.actorDids,
      ),
    )
  }
}

let hydrateReply = (kind, base: Types.base, ctx) => {
  let post = Lookup.resolvePost(replyPost(kind), ctx)
  if !JsValue.isTruthy(post) {
    None
  } else {
    Some(
      replyView(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=#reply,
        ~post=Nullable.getUnsafe(post),
        ~parent=Lookup.resolveParent(replyParent(kind), ctx),
      ),
    )
  }
}

let hydrateMaybeParent = (kind, base: Types.base, ctx, tag) => {
  let post = Lookup.resolvePost(maybePost(kind), ctx)
  if !JsValue.isTruthy(post) {
    None
  } else {
    let parent = JsValue.isTruthy(maybeParent(kind))
      ? Some(Lookup.resolveParent(Nullable.getUnsafe(maybeParent(kind)), ctx))
      : None
    Some(
      maybeParentView(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=tag,
        ~post=Nullable.getUnsafe(post),
        ~parent?,
        (),
      ),
    )
  }
}

let hydrateFollowBack = (kind, base: Types.base, ctx: Lookup.context) => {
  let actor = Lookup.resolveActor(followBackActor(kind), ctx)
  if !JsValue.isTruthy(actor) {
    None
  } else {
    let starterPack = JsValue.isTruthy(followBackPack(kind))
      ? JsMap.getRaw(ctx.starterPacks, Nullable.getUnsafe(followBackPack(kind)))
      : Nullable.undefined
    Some(
      followBackView(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=#followBack,
        ~actor=Nullable.getUnsafe(actor),
        ~starterPack=?{
          JsValue.isTruthy(starterPack) ? Some(Nullable.getUnsafe(starterPack)) : None
        },
        (),
      ),
    )
  }
}

let hydrateSingleActor = (kind, base: Types.base, ctx, tag) => {
  let actor = Lookup.resolveActor(actorDid(kind), ctx)
  if !JsValue.isTruthy(actor) {
    None
  } else {
    Some(
      singleActorView(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=tag,
        ~actor=Nullable.getUnsafe(actor),
      ),
    )
  }
}

let hydrateJoined = (kind, base: Types.base, ctx: Lookup.context) => {
  let actor = Lookup.resolveActor(joinedActor(kind), ctx)
  let starterPack = JsMap.getRaw(ctx.starterPacks, joinedPack(kind))
  if !JsValue.isTruthy(actor) || !JsValue.isTruthy(starterPack) {
    None
  } else {
    Some(
      joinedView(
        ~id=base.id,
        ~isRead=base.isRead,
        ~indexedAt=base.indexedAt,
        ~count=base.count,
        ~\"type"=#starterPackJoined,
        ~actor=Nullable.getUnsafe(actor),
        ~starterPack=Nullable.getUnsafe(starterPack),
      ),
    )
  }
}

// Preserve the ordered SDK guards: a kind that doesn't resolve is dropped,
// and no later schema is queried after a match.
let hydrateActorKind = (kind, base, ctx) =>
  switch Lexicon.asType(defs.followBackNotification, kind) {
  | Nullable.Value(kind) => hydrateFollowBack(kind, base, ctx)
  | _ =>
    switch Lexicon.asType(defs.verifiedNotification, kind) {
    | Nullable.Value(kind) => hydrateSingleActor(kind, base, ctx, #verified)
    | _ =>
      switch Lexicon.asType(defs.unverifiedNotification, kind) {
      | Nullable.Value(kind) => hydrateSingleActor(kind, base, ctx, #unverified)
      | _ =>
        switch Lexicon.asType(defs.starterPackJoinedNotification, kind) {
        | Nullable.Value(kind) => hydrateJoined(kind, base, ctx)
        | _ =>
          switch Lexicon.asType(defs.contactMatchNotification, kind) {
          | Nullable.Value(kind) => hydrateSingleActor(kind, base, ctx, #contactMatch)
          | _ => None
          }
        }
      }
    }
  }

let hydrateConversationKind = (kind, base, ctx) =>
  switch Lexicon.asType(defs.replyNotification, kind) {
  | Nullable.Value(kind) => hydrateReply(kind, base, ctx)
  | _ =>
    switch Lexicon.asType(defs.quoteNotification, kind) {
    | Nullable.Value(kind) => hydrateMaybeParent(kind, base, ctx, #quote)
    | _ =>
      switch Lexicon.asType(defs.mentionNotification, kind) {
      | Nullable.Value(kind) => hydrateMaybeParent(kind, base, ctx, #mention)
      | _ => hydrateActorKind(kind, base, ctx)
      }
    }
  }

let hydrateFollowAndSubscribedKind = (kind, base, ctx) =>
  switch Lexicon.asType(defs.followGroup, kind) {
  | Nullable.Value(kind) => hydrateFollow(kind, base, ctx)
  | _ =>
    switch Lexicon.asType(defs.subscribedPostGroup, kind) {
    | Nullable.Value(kind) => hydrateSubscribed(kind, base, ctx)
    | _ =>
      switch Lexicon.asType(defs.generatorLikeGroup, kind) {
      | Nullable.Value(kind) => hydrateGenerator(kind, base, ctx)
      | _ => hydrateConversationKind(kind, base, ctx)
      }
    }
  }

let hydrateMultiKind = (kind, base, ctx) =>
  switch Lexicon.asType(defs.multiPostLikeGroup, kind) {
  | Nullable.Value(kind) => hydrateMulti(kind, base, ctx, #multiPostLike)
  | _ =>
    switch Lexicon.asType(defs.multiPostRepostGroup, kind) {
    | Nullable.Value(kind) => hydrateMulti(kind, base, ctx, #multiPostRepost)
    | _ =>
      switch Lexicon.asType(defs.multiPostLikeViaRepostGroup, kind) {
      | Nullable.Value(kind) => hydrateMulti(kind, base, ctx, #multiPostLikeViaRepost)
      | _ =>
        switch Lexicon.asType(defs.multiPostRepostViaRepostGroup, kind) {
        | Nullable.Value(kind) => hydrateMulti(kind, base, ctx, #multiPostRepostViaRepost)
        | _ => hydrateFollowAndSubscribedKind(kind, base, ctx)
        }
      }
    }
  }

let hydrateGroup = (group, ctx) => {
  let kind = Notification.kind(group)
  let base: Types.base = {
    id: Notification.id(group),
    isRead: Notification.isRead(group),
    indexedAt: Notification.indexedAt(group),
    count: Notification.count(group),
  }
  switch Lexicon.asType(defs.likeGroup, kind) {
  | Nullable.Value(kind) => hydratePostGroup(kind, base, ctx, #like)
  | _ =>
    switch Lexicon.asType(defs.repostGroup, kind) {
    | Nullable.Value(kind) => hydratePostGroup(kind, base, ctx, #repost)
    | _ =>
      switch Lexicon.asType(defs.likeViaRepostGroup, kind) {
      | Nullable.Value(kind) => hydrateViaGroup(kind, base, ctx, #likeViaRepost)
      | _ =>
        switch Lexicon.asType(defs.repostViaRepostGroup, kind) {
        | Nullable.Value(kind) => hydrateViaGroup(kind, base, ctx, #repostViaRepost)
        | _ => hydrateMultiKind(kind, base, ctx)
        }
      }
    }
  }
}

type options = {viewerDid?: string}
@get external viewerDid: options => Nullable.t<string> = "viewerDid"

@obj
external page: (
  ~cursor: Nullable.t<string>,
  ~seenAt: Nullable.t<string>,
  ~notifications: array<Types.notificationView>,
  ~newestAt: option<float>,
) => Types.hydratedPage = ""

let getNewestAt = GroupedNotificationDates.getNewestAt

let hydratePage = (res, options) => {
  let viewerDid = viewerDid(options)
  let ctx = Lookup.createContext(Notification.relatedViews(res), viewerDid)
  let notifications = []
  for group of Array.asIterable(Notification.groups(res)) {
    switch hydrateGroup(group, ctx) {
    | Some(view) => notifications->Array.push(view)->ignore
    | None => ()
    }
  }
  page(
    ~cursor=Notification.cursor(res),
    ~seenAt=Notification.seenAt(res),
    ~notifications,
    ~newestAt=getNewestAt(Notification.groups(res)),
  )
}
