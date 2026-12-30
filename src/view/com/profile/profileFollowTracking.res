module Profile = ProfileModeration

type kind = Followers | Following
type pageTracking = {did: option<string>, mutable page: int}

let paginationMetric = kind =>
  switch kind {
  | Followers => MetricEvent.profileFollowersPaginate
  | Following => MetricEvent.profileFollowingPaginate
  }

let viewMetric = kind =>
  switch kind {
  | Followers => MetricEvent.profileFollowersView
  | Following => MetricEvent.profileFollowingView
  }

let usePagination = (kind, ax, pageLength, resolvedDid, itemCount, sort, sortEnabled) => {
  let tracking = React.useRef({did: None, page: 0})
  React.useEffect6(() => {
    let count = pageLength->Option.getOr(0)
    if tracking.current.did !== resolvedDid {
      tracking.current = {did: resolvedDid, page: count}
    } else {
      switch resolvedDid {
      | Some(did) if JsValue.isTruthy(did) && count >= 3 && count > tracking.current.page =>
        ax->PostUi.metricEvent(
          paginationMetric(kind),
          {
            contextProfileDid: did,
            itemCount: Int.toFloat(itemCount),
            page: Int.toFloat(count),
            sort: ?(sortEnabled ? Some(sort) : None),
          },
        )
      | _ => ()
      }
      tracking.current.page = count
    }
    None
  }, (ax, pageLength, resolvedDid, itemCount, sort, sortEnabled))
}

let useView = (kind, ax, resolvedDid, isMe, sort, sortEnabled) => React.useEffect5(() => {
    switch resolvedDid {
    | Some(did) if JsValue.isTruthy(did) =>
      ax->PostUi.metricEvent(
        viewMetric(kind),
        {contextProfileDid: did, isOwnProfile: isMe, sort: ?(sortEnabled ? Some(sort) : None)},
      )
    | _ => ()
    }
    None
  }, (ax, resolvedDid, isMe, sort, sortEnabled))

let useSeen = (ax, items, resolvedDid, sort, sortEnabled) => {
  let seen = React.useRef(Set.make())
  React.useEffect1(() => {
    seen.current->Set.clear
    None
  }, [resolvedDid])
  React.useCallback5(item => {
    let did = item->Profile.did
    if !(seen.current->Set.has(did)) {
      seen.current->Set.add(did)
      let position = items->Array.findIndex(profile => profile->Profile.did === did) + 1
      if position != 0 {
        let props = dict{
          "profileDid": JsValue.toUnknown(did),
          "position": JsValue.toUnknown(position),
        }
        // Original spread omits the context property only when undefined.
        resolvedDid->Option.forEach(did =>
          props->Dict.set("contextProfileDid", JsValue.toUnknown(did))
        )
        props->Dict.set("sort", JsValue.toUnknown(sortEnabled ? Some(sort) : None))
        ax->PostUi.metric("profileCard:seen", props)
      }
    }
  }, (ax, items, resolvedDid, sort, sortEnabled))
}
