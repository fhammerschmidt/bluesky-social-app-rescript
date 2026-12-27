// Cache keys and walkers do not import hooks or initialize the session UI.
type sort = [#latest | #top]

type followsPage = {
  subject: ProfileModeration.view,
  follows: array<ProfileModeration.view>,
  cursor?: string,
}

type followersPage = {
  subject: ProfileModeration.view,
  followers: array<ProfileModeration.view>,
  cursor?: string,
}

type like = {actor: ProfileModeration.view, createdAt: string, indexedAt: string}
type likesPage = {uri: string, cid?: string, likes: array<like>, cursor?: string}

type repostsPage = {
  uri: string,
  cid?: string,
  repostedBy: array<ProfileModeration.view>,
  cursor?: string,
}

type subscriptionsPage = {subscriptions: array<ProfileModeration.view>, cursor?: string}

let followsRoot = "profile-follows"
let followersRoot = "profile-followers"
let knownFollowersRoot = "profile-known-followers"
let likesRoot = "liked-by"
let repostsRoot = "post-reposted-by"
let subscriptionsRoot = "activity-subscriptions"

let sortKey = (root, did, sort: option<sort>) => {
  let sort = sort->Option.getOr(#latest)
  [root, did, sort :> string]
}

let followsKey = (did, sort) => sortKey(followsRoot, did, sort)
let followersKey = (did, sort) => sortKey(followersRoot, did, sort)
let knownFollowersKey = did => [knownFollowersRoot, did]
let likesKey = uri => [likesRoot, uri]
let repostsKey = uri => [repostsRoot, uri]
let subscriptionsKey = [subscriptionsRoot]

let findFollows = (client, did) =>
  ProfileCacheTraversal.findPagedProfiles(client, followsRoot, did, (page: followsPage) =>
    page.follows
  )

let findFollowers = (client, did) =>
  ProfileCacheTraversal.findPagedProfiles(client, followersRoot, did, (page: followersPage) =>
    page.followers
  )

let findKnownFollowers = (client, did) =>
  ProfileCacheTraversal.findPagedProfiles(client, knownFollowersRoot, did, (page: followersPage) =>
    page.followers
  )

let findLikes = (client, did) =>
  ProfileCacheTraversal.findPagedProfilesBy(
    client,
    likesRoot,
    did,
    (page: likesPage) => page.likes,
    (like: like) => like.actor,
  )

let findReposts = (client, did) =>
  ProfileCacheTraversal.findPagedProfiles(client, repostsRoot, did, (page: repostsPage) =>
    page.repostedBy
  )

let findSubscriptions = (client, did) =>
  ProfileCacheTraversal.findPagedProfiles(client, subscriptionsRoot, did, (
    page: subscriptionsPage,
  ) => page.subscriptions)
