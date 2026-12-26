module Types = GroupedNotificationTypes
module Profile = ProfileModeration
module Post = RescriptAtproto.PostView
module Lexicon = LexiconBindings

type context = {
  viewerDid: Nullable.t<string>,
  profiles: Map.t<string, Types.profile>,
  posts: Map.t<string, Types.parentPost>,
  generators: Map.t<string, Types.generator>,
  starterPacks: Map.t<string, Types.starterPack>,
}

// The response may include several kinds of raw related views; keep the
// SDK predicates in their original order and never copy the resolved view.
let createContext = (relatedViews, viewerDid) => {
  let ctx: context = {
    viewerDid,
    profiles: Map.make(),
    posts: Map.make(),
    generators: Map.make(),
    starterPacks: Map.make(),
  }
  let views = switch relatedViews {
  | Nullable.Value(views) => views
  | _ => []
  }
  for view of Array.asIterable(views) {
    switch Lexicon.asType(Lexicon.profileViewBasic, view) {
    | Nullable.Value(profile) => ctx.profiles->Map.set(Profile.did(profile), profile)->ignore
    | _ =>
      switch Lexicon.asType(Lexicon.postView, view) {
      | Nullable.Value(post) => ctx.posts->Map.set(Post.uri(post), Types.Post({post: post}))->ignore
      | _ =>
        switch Lexicon.asType(Lexicon.blockedPost, view) {
        | Nullable.Value(post) =>
          ctx.posts->Map.set(Post.unavailableUri(post), Types.Blocked({}))->ignore
        | _ =>
          switch Lexicon.asType(Lexicon.notFoundPost, view) {
          | Nullable.Value(post) =>
            ctx.posts->Map.set(Post.unavailableUri(post), Types.NotFound({}))->ignore
          | _ =>
            switch Lexicon.asType(Lexicon.generatorView, view) {
            | Nullable.Value(generator) =>
              ctx.generators->Map.set(RescriptAtproto.FeedView.uri(generator), generator)->ignore
            | _ =>
              switch Lexicon.asType(Lexicon.starterPackViewBasic, view) {
              | Nullable.Value(pack) =>
                ctx.starterPacks->Map.set(RescriptAtproto.StarterPackView.uri(pack), pack)->ignore
              | _ => ()
              }
            }
          }
        }
      }
    }
  }
  ctx
}

// Exclude the viewer before looking up any profile.
let resolveActor = (did, ctx: context) =>
  if Nullable.make(did) === ctx.viewerDid {
    Nullable.undefined
  } else {
    JsMap.getRaw(ctx.profiles, did)
  }

let resolvePost = (uri, ctx: context) =>
  switch JsMap.getRaw(ctx.posts, uri) {
  | Nullable.Value(Types.Post({post})) => Nullable.make(post)
  | _ => Nullable.undefined
  }

let resolveParent = (uri, ctx: context) =>
  switch JsMap.getRaw(ctx.posts, uri) {
  | Nullable.Value(entry) => entry
  | _ => Types.NotFound({})
  }

type postItem = {post: string}
type actorItem = {actor: string}
type multiKind = {actor: string, items: array<postItem>}

type multiPost = {
  actor: Types.profile,
  posts: Types.nonEmptyArray<Types.post>,
  postUris: array<string>,
}

@get external itemPost: postItem => string = "post"
@get external itemActor: actorItem => string = "actor"
@get external multiActor: multiKind => string = "actor"
@get external multiItems: multiKind => array<postItem> = "items"
@get external parentType: Types.parentPost => string = "type"

// Keep unknown post URIs for the activity list, but omit known unavailable posts.
let resolvePostUris = (items, ctx: context) =>
  JsArray.flatMap(items, item => {
    let entry = JsMap.getRaw(ctx.posts, itemPost(item))
    if !JsValue.isTruthy(entry) || parentType(Nullable.getUnsafe(entry)) === "post" {
      [itemPost(item)]
    } else {
      []
    }
  })

let resolveMultiPost = (kind, ctx: context) => {
  let actor = resolveActor(multiActor(kind), ctx)
  let posts = Types.toNonEmpty(
    JsArray.flatMap(multiItems(kind), item => {
      let post = resolvePost(itemPost(item), ctx)
      JsValue.isTruthy(post) ? [Nullable.getUnsafe(post)] : []
    }),
  )
  if !JsValue.isTruthy(actor) {
    None
  } else {
    let? Some(posts) = posts
    Some({
      actor: Nullable.getUnsafe(actor),
      posts,
      postUris: resolvePostUris(multiItems(kind), ctx),
    })
  }
}

let resolveActors = (items, ctx: context) => {
  let seen = Set.make()
  let actors = []
  for item of Array.asIterable(items) {
    let did = itemActor(item)
    if seen->Set.has(did) {
      continue
    }
    seen->Set.add(did)->ignore
    let actor = resolveActor(did, ctx)
    if JsValue.isTruthy(actor) {
      actors->Array.push(Nullable.getUnsafe(actor))->ignore
    }
  }
  Types.toNonEmpty(actors)
}

// Include every DID in the original order, even when its view is missing.
let uniqueActorDids = (items, ctx: context) => {
  let dids = Set.make()
  for item of Array.asIterable(items) {
    let did = itemActor(item)
    if Nullable.make(did) !== ctx.viewerDid {
      dids->Set.add(did)->ignore
    }
  }
  dids->Set.toArray
}

let resolveActorGroup = (items, ctx: context) => {
  let? Some(actors) = resolveActors(items, ctx)
  Some({Types.actors, actorDids: uniqueActorDids(items, ctx)})
}
