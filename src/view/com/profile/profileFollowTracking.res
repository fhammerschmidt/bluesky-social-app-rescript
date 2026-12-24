module Profile = Bindings.ProfileModeration

type kind = Followers | Following
type pageTracking = {did: option<string>, mutable page: int}

let paginationMetric = kind =>
  switch kind {
  | Followers => "profile:followers:paginate"
  | Following => "profile:following:paginate"
  }

let viewMetric = kind =>
  switch kind {
  | Followers => "profile:followers:view"
  | Following => "profile:following:view"
  }

let usePagination = (kind, ax, pageLength, resolvedDid, itemCount, sort, sortEnabled) => {
  let tracking = React.useRef({did: None, page: 0})
  React.useEffect6(() => {
    let count = pageLength->Option.getOr(0)
    if tracking.current.did !== resolvedDid {
      tracking.current = {did: resolvedDid, page: count}
    } else {
      switch resolvedDid {
      | Some(did)
        if Bindings.JsValue.isTruthy(did) && count >= 3 && count > tracking.current.page =>
        ax->PostUi.metric(
          paginationMetric(kind),
          dict{
            "contextProfileDid": Bindings.JsValue.toUnknown(did),
            "itemCount": Bindings.JsValue.toUnknown(itemCount),
            "page": Bindings.JsValue.toUnknown(count),
            "sort": Bindings.JsValue.toUnknown(sortEnabled ? Some(sort) : None),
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
    | Some(did) if Bindings.JsValue.isTruthy(did) =>
      ax->PostUi.metric(
        viewMetric(kind),
        dict{
          "contextProfileDid": Bindings.JsValue.toUnknown(did),
          "isOwnProfile": Bindings.JsValue.toUnknown(isMe),
          "sort": Bindings.JsValue.toUnknown(sortEnabled ? Some(sort) : None),
        },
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
          "profileDid": Bindings.JsValue.toUnknown(did),
          "position": Bindings.JsValue.toUnknown(position),
        }
        // Original spread omits the context property only when undefined.
        resolvedDid->Option.forEach(did =>
          props->Dict.set("contextProfileDid", Bindings.JsValue.toUnknown(did))
        )
        props->Dict.set("sort", Bindings.JsValue.toUnknown(sortEnabled ? Some(sort) : None))
        ax->PostUi.metric("profileCard:seen", props)
      }
    }
  }, (ax, items, resolvedDid, sort, sortEnabled))
}
