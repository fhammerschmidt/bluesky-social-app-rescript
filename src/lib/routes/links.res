type profileInfo = {did: string, handle: string}

let profileLink = (info: profileInfo, segments) => {
  let fallback = info.did
  let handle = if JsValue.isTruthy(info.handle) && !Handles.isInvalidHandle(info.handle) {
    info.handle
  } else {
    fallback
  }
  Array.concat(["/profile", handle], segments)->Array.join("/")
}

let listLink = (did, rkey, segments) =>
  Array.concat(["/profile", did, "lists", rkey], segments)->Array.join("/")

// Compatibility with the existing JS/TS variadic exports only. The pinned
// compiler emits ordinary functions here; do not inline the lexical arguments
// read into another function. New typed code can use array segments internally.
type nativeArgs
@val external currentArguments: nativeArgs = "arguments"

@val @scope(("Array", "prototype", "slice"))
external trailingArguments: (nativeArgs, int) => array<string> = "call"

@inline(never)
let makeProfileLink = (info: profileInfo) =>
  profileLink(info, trailingArguments(currentArguments, 1))

@inline(never)
let makeListLink = (did: string, rkey: string) =>
  listLink(did, rkey, trailingArguments(currentArguments, 2))

type feedCacheKey = [#discover | #explore]

let makeCustomFeedLink = (did, rkey, segment, feedCacheKey: option<feedCacheKey>) => {
  let parts = ["/profile", did, "feed", rkey]
  let path = switch segment {
  | Some(segment) if JsValue.isTruthy(segment) => Array.concat(parts, [segment])->Array.join("/")
  | _ => parts->Array.join("/")
  }
  switch feedCacheKey {
  | Some(key) if JsValue.isTruthy(key) =>
    path ++ "?feedCacheKey=" ++ Url.encodeURIComponent(key :> string)
  | _ => path
  }
}

let makeTagLink = did => `/search?q=${Url.encodeURIComponent(did)}`
let makeTopicLink = value => `/topic?value=${Url.encodeURIComponent(value)}`

type searchProps = {query: string, from?: string}

let makeSearchLink = ({query, ?from}: searchProps) => {
  let query = switch from {
  | Some(from) if JsValue.isTruthy(from) => query ++ " from:" ++ from
  | _ => query
  }
  `/search?q=${Url.encodeURIComponent(query)}`
}

type starterPack = {uri: string, creator: {handle: string}}
@unboxed type starterPackOrName = Name(string) | View(starterPack)

let makeStarterPackLink = (starterPackOrName, rkey) =>
  switch starterPackOrName {
  | Name(name) => `https://bsky.app/start/${name}/${rkey->Option.getOr("undefined")}`
  | View(starterPack) =>
    let uriRkey = RescriptAtproto.AtUri.make(starterPack.uri)->RescriptAtproto.AtUri.rkey
    `https://bsky.app/start/${starterPack.creator.handle}/${uriRkey}`
  }
