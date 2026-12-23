module View = StandardSiteEmbedView
module Url = Bindings.Url
module JsValue = Bindings.JsValue

type publisher = {host: string, name: string, @as("Icon") icon: TEMPLATE.icon}

let publishers: array<publisher> = [
  {host: "leaflet.pub", name: "Leaflet", icon: SvgIconCommunityLeaflet.\"Leaflet"},
  {host: "pckt.blog", name: "pckt", icon: SvgIconCommunityPckt.\"Pckt"},
  {host: "offprint.app", name: "Offprint", icon: SvgIconCommunityOffprint.\"Offprint"},
]

let hostFromUri = (uri: Nullable.t<string>) =>
  try {
    let source = switch uri {
    | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
    | _ => ""
    }
    Some(Url.make(source)->Url.host)
  } catch {
  | _ => None
  }

let getStandardSitePublisherHost = (view: View.t) => {
  let uri = switch view.source {
  | Nullable.Value(source) => source.uri
  | _ => Nullable.undefined
  }
  hostFromUri(uri)->Null.fromOption
}

let hostMatches = (host, target) => host == target || host->String.endsWith("." ++ target)

let matchHostByDomain = uri => {
  let? Some(host) = hostFromUri(uri)
  if !JsValue.isTruthy(host) {
    None
  } else {
    publishers->Array.find(publisher => hostMatches(host, publisher.host))
  }
}

// Match the publication host, falling back to the article URL when absent.
let matchStandardSiteHostByPublication = (view: View.t) => {
  let uri = switch view.source {
  | Nullable.Value(source) =>
    switch source.uri {
    | Nullable.Value(uri) if JsValue.isTruthy(uri) => uri
    | _ => view.uri
    }
  | _ => view.uri
  }
  matchHostByDomain(Nullable.make(uri))->Null.fromOption
}

let matchStandardSiteHostByUrl = uri => matchHostByDomain(uri)->Null.fromOption
