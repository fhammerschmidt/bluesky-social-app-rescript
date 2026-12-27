// The server sort parameter is present only when the feature is enabled.
type sort = ProfileRelationCache.sort
type actorParams = {actor: string, limit: float, cursor: option<string>, sort?: sort}

let useSortParam = sort => {
  let features = PostUi.useAnalytics()->PostUi.features
  if PostUi.enabled(features, PostUi.followSortEnable(features)) {
    Some(sort->Option.getOr(#latest))
  } else {
    None
  }
}

let actor = (actor, limit, cursor, sort): actorParams =>
  switch sort {
  | Some(sort) => {actor, limit, cursor, sort}
  | None => {actor, limit, cursor}
  }
