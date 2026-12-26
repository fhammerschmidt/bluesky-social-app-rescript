module Types = GroupedNotificationTypes
module PostView = RescriptAtproto.PostView
module Profile = ProfileModeration

@module("#/env") external isWeb: bool = "IS_WEB"

@get external rawParent: Types.notificationView => Nullable.t<Types.parentPost> = "parent"
@get external itemParent: Types.subscribedItem => Nullable.t<Types.parentPost> = "parent"
@get external parentType: Types.parentPost => string = "type"
@get external parentPost: Types.parentPost => Types.post = "post"

let onlyParentPost = getParent => {
  let parent = getParent()
  switch parent {
  | Nullable.Value(parent) if parentType(parent) === "post" => [
      parentPost(Nullable.getUnsafe(getParent())),
    ]
  | _ => []
  }
}

let postThenParent = (post, getParent) =>
  NativeControl.flatMapGenerator(
    () => [() => [post], () => onlyParentPost(getParent)]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )

// Read each parent only after the direct post has been consumed. The original
// generator's array delegation also forwards next/return arguments.
let postsInNotification = notification =>
  NativeControl.flatMapDelegateGenerator(
    () => [notification]->Array.asIterable,
    notification =>
      switch notification {
      | Types.Like({post})
      | Repost({post})
      | LikeViaRepost({post})
      | RepostViaRepost({post}) =>
        [post]->Array.asIterable
      | Reply({post})
      | Quote({post})
      | Mention({post}) =>
        postThenParent(post, () => rawParent(notification))
      | MultiPostLike({posts})
      | MultiPostRepost({posts})
      | MultiPostLikeViaRepost({posts})
      | MultiPostRepostViaRepost({posts}) =>
        Types.asArray(posts)->Array.asIterable
      | SubscribedPost({items}) =>
        NativeControl.flatMapGenerator(
          () => Types.asArray(items)->Array.asIterable,
          item => postThenParent(item.post, () => itemParent(item)),
        )
      | _ => []->Array.asIterable
      },
  )

@get external rawActor: Types.notificationView => Types.profile = "actor"
@get external rawActors: Types.notificationView => Types.nonEmptyArray<Types.profile> = "actors"

@get
external rawItems: Types.notificationView => Types.nonEmptyArray<Types.subscribedItem> = "items"

// Unknown server tags have no actors; do not make a closed variant's optimized
// default branch interpret an unrecognized object as a grouped notification.
let actorsInNotification = notification =>
  NativeControl.flatMapDelegateGenerator(
    () => [notification]->Array.asIterable,
    notification =>
      switch (Types.kind(notification) :> string) {
      | "like" | "repost" | "likeViaRepost" | "repostViaRepost" | "follow" | "generatorLike" =>
        Types.asArray(rawActors(notification))->Array.asIterable
      | "multiPostLike"
      | "multiPostRepost"
      | "multiPostLikeViaRepost"
      | "multiPostRepostViaRepost"
      | "followBack"
      | "verified"
      | "unverified"
      | "starterPackJoined"
      | "contactMatch" =>
        [rawActor(notification)]->Array.asIterable
      | "subscribedPost" =>
        NativeControl.flatMapGenerator(
          () => Types.asArray(rawItems(notification))->Array.asIterable,
          item => [item.actor]->Array.asIterable,
        )
      | _ => []->Array.asIterable
      },
  )

let queryData = entry =>
  if isWeb {
    JsArray.readIterablePairSecond(entry)
  } else {
    let pair = JsArray.babelPair(entry)
    JsObject.getOwnValue(pair, JsObject.String("0"))->ignore
    JsArray.pairSecond(pair)
  }

@get external rawPages: ReactQuery.infiniteData<'page> => Nullable.t<array<'page>> = "pages"

let pagesForEntry = entry =>
  switch queryData(entry) {
  | Nullable.Value(data) =>
    switch rawPages(data) {
    | Nullable.Value(pages) => pages
    | _ => []
    }
  | _ => []
  }

@get external notifications: Types.hydratedPage => array<Types.notificationView> = "notifications"
@get external rawProfiles: GroupActors.groupActorsPage => array<Types.profile> = "profiles"

let cachedNotifications = queryClient =>
  NativeControl.flatMapDelegateGenerator(
    () =>
      NativeControl.flatMapGenerator(
        () => {
          let entries: array<(
            ReactQuery.queryKey,
            Nullable.t<ReactQuery.infiniteData<Types.hydratedPage>>,
          )> = ReactQuery.getQueriesData(
            queryClient,
            {queryKey: [GroupedNotificationQueries.groupedNotificationsQueryKeyRoot]},
          )
          entries->Array.asIterable
        },
        entry => pagesForEntry(entry)->Array.asIterable,
      ),
    page => notifications(page)->Array.asIterable,
  )

@module("#/state/queries/util")
external didOrHandleUriMatches: (RescriptAtproto.AtUri.t, PostView.t) => bool =
  "didOrHandleUriMatches"

@module("#/state/queries/util")
external getEmbeddedPost: unknown => Nullable.t<LexiconBindings.quotedRecord> = "getEmbeddedPost"

@module("#/state/queries/util")
external quotedMatches: (RescriptAtproto.AtUri.t, LexiconBindings.quotedRecord) => bool =
  "didOrHandleUriMatches"

@module("#/state/queries/util")
external embedViewRecordToPostView: LexiconBindings.quotedRecord => PostView.t =
  "embedViewRecordToPostView"

let matchingPosts = (post, atUri) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => didOrHandleUriMatches(atUri, post) ? [post] : [],
        () =>
          switch getEmbeddedPost(PostView.embed(post)) {
          | Nullable.Value(quote) if JsValue.isTruthy(quote) && quotedMatches(atUri, quote) => [
              embedViewRecordToPostView(quote),
            ]
          | _ => []
          },
      ]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )

let findAllPostsInQueryData = (queryClient, uri) =>
  NativeControl.generate(() => {
    let atUri = RescriptAtproto.AtUri.make(uri)
    NativeControl.flatMapGenerator(
      () => cachedNotifications(queryClient),
      notification =>
        NativeControl.flatMapGenerator(
          () => postsInNotification(notification),
          post => matchingPosts(post, atUri),
        ),
    )
  })

let matchingActors = (actors, did) =>
  NativeControl.flatMapGenerator(
    () => actors,
    actor => (Profile.did(actor) === did ? [actor] : [])->Array.asIterable,
  )

let profilesInPost = (post, did) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => PostView.authorDid(post) === did ? [PostModeration.author(post)] : [],
        () =>
          switch getEmbeddedPost(PostView.embed(post)) {
          | Nullable.Value(quote) if Profile.did(LexiconBindings.quotedAuthor(quote)) === did => [
              LexiconBindings.quotedAuthor(quote),
            ]
          | _ => []
          },
      ]->Array.asIterable,
    factory => factory()->Array.asIterable,
  )

let profilesInNotification = (notification, did) =>
  NativeControl.flatMapGenerator(
    () =>
      [
        () => matchingActors(actorsInNotification(notification), did),
        () =>
          NativeControl.flatMapGenerator(
            () => postsInNotification(notification),
            post => profilesInPost(post, did),
          ),
      ]->Array.asIterable,
    factory => factory(),
  )

let groupActorProfiles = (queryClient, did) =>
  NativeControl.flatMapGenerator(
    () => {
      let entries: array<(
        ReactQuery.queryKey,
        Nullable.t<ReactQuery.infiniteData<GroupActors.groupActorsPage>>,
      )> = ReactQuery.getQueriesData(
        queryClient,
        {queryKey: [GroupedNotificationQueries.groupActorsQueryKeyRoot]},
      )
      entries->Array.asIterable
    },
    entry =>
      NativeControl.flatMapGenerator(
        () => pagesForEntry(entry)->Array.asIterable,
        page => matchingActors(rawProfiles(page)->Array.asIterable, did),
      ),
  )

let findAllProfilesInQueryData = (queryClient, did) =>
  NativeControl.generate(() =>
    NativeControl.flatMapGenerator(
      () =>
        [
          () =>
            NativeControl.flatMapGenerator(
              () => cachedNotifications(queryClient),
              notification => profilesInNotification(notification, did),
            ),
          () => groupActorProfiles(queryClient, did),
        ]->Array.asIterable,
      factory => factory(),
    )
  )

let createGroupedNotificationsQueryKey = GroupedNotificationQueries.createGroupedNotificationsQueryKey
let createGroupActorsQueryKey = GroupedNotificationQueries.createGroupActorsQueryKey
let refreshGroupedNotifications = GroupedNotificationQueries.refreshGroupedNotifications
let getGroupedNotificationsTop = GroupedNotificationQueries.getGroupedNotificationsTop
let peekGroupedNotifications = GroupedNotificationQueries.peekGroupedNotifications
let useGroupedNotificationsQuery = GroupedNotificationHooks.useGroupedNotificationsQuery
let useGroupActorsQuery = GroupedNotificationHooks.useGroupActorsQuery
