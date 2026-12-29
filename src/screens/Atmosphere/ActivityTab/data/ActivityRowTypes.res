type collection = [
  | #"site.standard.document"
  | #"site.standard.graph.recommend"
  | #"site.standard.graph.subscription"
  | #"social.grain.gallery"
  | #"place.stream.livestream"
]

type grouping = [#single | #actorGroup | #subjectGroup]
type reason = [#"unsupported-entry" | #"unexpected-content" | #"missing-actor"]

type recommenders = {actors: array<ProfileModeration.view>, actorCount: int}
type related = {...recommenders, collection: [#"site.standard.graph.recommend"]}

type groupItem = {uri: string, content: AtmosphereContent.content, moderation: ProfileModeration.ui}

type cardFields = {
  key: string,
  collection: collection,
  actor: ProfileModeration.view,
  actors: array<ProfileModeration.view>,
  otherActorCount: int,
  activityCount: int,
  grouping: grouping,
  subjectUris?: array<string>,
  groupItems?: array<groupItem>,
  indexedAt: string,
  content: AtmosphereContent.content,
  related: array<related>,
  moderation: ProfileModeration.ui,
}

@tag("kind")
type row =
  | @as("card") Card({...cardFields})
  | @as("warning") Warning({key: string, reason: reason})

let key = row =>
  switch row {
  | Card({key}) | Warning({key}) => key
  }

type recommendedItem = {
  reqId: string,
  feedContext?: string,
  content: AtmosphereContent.content,
  moderation: ProfileModeration.ui,
}

type interstitial = {key: string, @as("type") kind: [#featuredApps | #recommendedPublications]}

@tag("kind")
type feedRow =
  | @as("activity") Activity({key: string, row: row})
  | @as("recommended")
  Recommended({key: string, item: recommendedItem, recommendationPosition: int, eyebrow: bool})
  | @as("recommendedHeader") RecommendedHeader({key: string, caughtUp: bool})
  | @as("interstitial") Interstitial({key: string, interstitial: interstitial})

let contentUri = content =>
  switch content {
  | AtmosphereContent.Article({view}) => ActivityContentFields.articleUri(view)
  | Publication({view}) => ActivityContentFields.publicationUri(view)
  | Gallery({view}) => ActivityContentFields.galleryUri(view)
  | Livestream({view}) => ActivityContentFields.livestreamUri(view)
  }
