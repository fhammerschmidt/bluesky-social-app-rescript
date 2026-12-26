module Types = GroupedNotificationTypes

type context = {
  viewerDid: Nullable.t<string>,
  profiles: Map.t<string, Types.profile>,
  posts: Map.t<string, Types.parentPost>,
  generators: Map.t<string, Types.generator>,
  starterPacks: Map.t<string, Types.starterPack>,
}

type postItem = {post: string}
type actorItem = {actor: string}
type multiKind = {actor: string, items: array<postItem>}

type multiPost = {
  actor: Types.profile,
  posts: Types.nonEmptyArray<Types.post>,
  postUris: array<string>,
}

let createContext: (Nullable.t<array<unknown>>, Nullable.t<string>) => context
let resolveActor: (string, context) => Nullable.t<Types.profile>
let resolvePost: (string, context) => Nullable.t<Types.post>
let resolveParent: (string, context) => Types.parentPost
let resolvePostUris: (array<postItem>, context) => array<string>
let resolveMultiPost: (multiKind, context) => option<multiPost>
let resolveActorGroup: (array<actorItem>, context) => option<Types.actorGroup>
