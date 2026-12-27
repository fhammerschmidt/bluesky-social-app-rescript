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
let followsKey: (string, option<sort>) => array<string>
let followersKey: (string, option<sort>) => array<string>
let knownFollowersKey: string => array<string>
let likesKey: string => array<string>
let repostsKey: string => array<string>
let subscriptionsKey: array<string>
let findFollows: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findFollowers: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findKnownFollowers: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findLikes: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findReposts: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
let findSubscriptions: (ReactQuery.client, string) => Iterable.t<ProfileModeration.view>
