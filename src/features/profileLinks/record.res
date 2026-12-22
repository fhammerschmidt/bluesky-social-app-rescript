module Types = ProfileLinkTypes
module Providers = ProfileLinkProviders
module Moderation = Bindings.ProfileLinkModeration
module JsValue = Bindings.JsValue
module Blob = RescriptAtproto.BlobRef

let isShowable = (url, seen) =>
  switch Providers.normalizeProfileLinkUrl(url)->Null.toOption {
  | Some(normalized)
    if JsValue.isTruthy(normalized) &&
    !(seen->Set.has(normalized)) &&
    !Providers.isShortenerLink(normalized) &&
    !Providers.isInsecureLink(normalized) =>
    seen->Set.add(normalized)
    true
  | _ => false
  }

let filterModeratedLinkViews = (views, moderationOpts) =>
  views
  ->Nullable.toOption
  ->Option.map(views =>
    views->Array.filter(view => {
      let ui = Moderation.moderate(view, moderationOpts)->Moderation.ui("contentList")
      !ui.filter && !ui.blur
    })
  )

let truncateTitle = title => {
  let graphemes = title->Bindings.Grapheme.split->Array.fromIterable
  if graphemes->Array.length <= Types.maxTitleLength {
    title
  } else {
    graphemes->Array.slice(~start=0, ~end=Types.maxTitleLength)->Array.join("")->String.trim
  }
}

let displayTitle = title =>
  switch title {
  | Some(title) if JsValue.isTruthy(title) =>
    let title = title->String.trim->truncateTitle
    if title != "" {
      Some(title)
    } else {
      None
    }
  | _ => None
  }

let truthyOption = value =>
  switch value {
  | Some(value) if JsValue.isTruthy(value) => Some(value)
  | _ => None
  }

let linksFromProfileView = views => {
  let links: array<Types.profileLink> = []
  let seen = Set.make()
  for view of views->Nullable.toOption->Option.getOr([]) {
    if links->Array.length >= Types.maxProfileLinks {
      break
    }
    let url = view->Moderation.url->RescriptAtproto.Identifiers.uriToString
    if !isShowable(url, seen) {
      continue
    }
    let link: Types.profileLink = {
      url,
      uri: view->Moderation.uri->RescriptAtproto.AtUri.uriStringToString,
      cid: view->Moderation.cid->RescriptAtproto.Identifiers.cidToString,
    }
    switch view->Moderation.title->displayTitle {
    | Some(title) => link.title = Some(title)
    | None => ()
    }
    switch view->Moderation.icon->truthyOption {
    | Some(icon) => link.iconUrl = Some(icon->RescriptAtproto.Identifiers.uriToString)
    | None => ()
    }
    links->Array.push(link)
  }
  links
}

type recordRef = {uri: string, cid: string}
type linkValue = {url: string, title?: string, icon?: Blob.t}
type linkRecord = {uri: string, cid: string, value: linkValue}

let linksFromRecords = (refs, records: array<linkRecord>) => {
  let byUri = records->Array.map(record => (record.uri, record))->Map.fromArray
  let links: array<Types.profileLink> = []
  let seen = Set.make()
  for ref_ of refs->Nullable.toOption->Option.getOr([]) {
    if links->Array.length >= Types.maxProfileLinks {
      break
    }
    switch byUri->Map.get((ref_: recordRef).uri) {
    | Some(record) if isShowable(record.value.url, seen) =>
      let link: Types.profileLink = {url: record.value.url, uri: record.uri, cid: record.cid}
      switch record.value.title->displayTitle {
      | Some(title) => link.title = Some(title)
      | None => ()
      }
      switch record.value.icon->truthyOption {
      | Some(icon) => link.icon = Some(icon)
      | None => ()
      }
      links->Array.push(link)
    | _ => ()
    }
  }
  links
}

let iconCid = icon =>
  switch icon {
  | None => Nullable.undefined
  | Some(blob) if JsValue.isTruthy(blob) => Nullable.make(Blob.cidString(blob))
  | Some(_) => Nullable.null
  }

let sameProfileLinks = (a: array<Types.profileLink>, b: array<Types.profileLink>) =>
  a->Array.length == b->Array.length &&
    a->Array.everyWithIndex((link, i) => {
      let other = b->Array.getUnsafe(i)
      link.url == other.url &&
      link.title === other.title &&
      link.uri === other.uri &&
      iconCid(link.icon) === iconCid(other.icon)
    })
