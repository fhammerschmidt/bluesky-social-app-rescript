module Types = ActivityRowTypes

let getActivityCardMetric = (row, content, position, activityGroupPosition) =>
  switch row {
  | Types.Warning(_) => None
  | Card({collection, grouping}) =>
    let moreCount =
      GroupLayout.getActivityGroupLayout(row)
      ->Option.flatMap(layout => layout.more)
      ->Option.map(more => Array.length(more.uris))
    AtmosphereContentMetric.getContentMetric(
      content,
      {
        position,
        activityCollection: (collection :> string),
        activityGrouping: grouping,
        ?activityGroupPosition,
        activityGroupMoreCount: ?moreCount,
      },
    )
  }

let getActivityImpressions = (row, position) =>
  switch row {
  | Types.Warning(_) => []
  | Card({content, moderation, ?groupItems}) =>
    let result = []
    let add = (content, moderation, groupPosition) => {
      if !ProfileModeration.blur(moderation) {
        getActivityCardMetric(row, content, position, groupPosition)->Option.forEach(metric =>
          Array.push(result, metric)->ignore
        )
      }
    }
    add(content, moderation, Option.isSome(groupItems) ? Some(0) : None)
    let compact =
      GroupLayout.getActivityGroupLayout(row)->Option.mapOr([], layout => layout.compact)
    for i in 0 to Array.length(compact) - 1 {
      let item = compact[i]->Option.getOrThrow
      add(item.content, item.moderation, Some(i + 1))
    }
    result
  }
