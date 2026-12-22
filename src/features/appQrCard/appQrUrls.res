/**
 * URL helpers for the logged-out "get the app" QR card. The URL shapes and
 * ref value are shared with AppQrStoreRedirect in bskyweb/cmd/bskyweb/server.go.
 */
let appQrRef = "web_qr"

@tag("type")
type appQrContext =
  | @as("post") Post({name: string, rkey: string})
  | @as("profile") Profile({name: string})

type params = {name: Nullable.t<string>, rkey: Nullable.t<string>}

let getAppQrContext = (routeName, params: Nullable.t<params>) =>
  switch params {
  | Value(params) =>
    let name = params.name
    let rkey = params.rkey
    switch name {
    | Value(name) if name->Type.typeof == #string && name != "" =>
      if routeName == "PostThread" {
        switch rkey {
        | Value(rkey) if rkey->Type.typeof == #string && rkey != "" => Null.make(Post({name, rkey}))
        | _ => Null.null
        }
      } else if routeName == "Profile" {
        Null.make(Profile({name: name}))
      } else {
        Null.null
      }
    | _ => Null.null
    }
  | _ => Null.null
  }

let getAppQrUrl = context => {
  // Handles, DIDs and rkeys are already URL-safe path segments.
  let path = switch context {
  | Post({name, rkey}) => `/profile/${name}/post/${rkey}`
  | Profile({name}) => `/profile/${name}`
  }
  `https://bsky.app${path}?ref=${appQrRef}`
}

type openType = [#post | #profile]

let getPathType = pathname =>
  if /^\/profile\/[^/]+\/post\/[^/]+\/?$/->RegExp.test(pathname) {
    #post
  } else {
    #profile
  }

let getAppQrOpenType = url => {
  switch try Some(UrlBindings.make(url)) catch {
  | _ => None
  } {
  | Some(parsed) =>
    if parsed->UrlBindings.searchParams->UrlBindings.get("ref") == Null.make(appQrRef) {
      Null.make(parsed->UrlBindings.pathname->getPathType)
    } else {
      Null.null
    }
  | None => Null.null
  }
}

let getAppQrInstallType = referrer => {
  let params = UrlBindings.params(referrer)
  if params->UrlBindings.get("utm_source") != Null.make(appQrRef) {
    Null.null
  } else {
    let path = switch params->UrlBindings.get("utm_content") {
    | Value(path) => path
    | Null => ""
    }
    Null.make(getPathType(path))
  }
}
