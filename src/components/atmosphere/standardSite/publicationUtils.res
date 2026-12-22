module AtUri = RescriptAtproto.AtUri
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type strongRef = {uri: string}

@module("#/lexicons") @scope(("site", "standard", "publication"))
external publicationType: string = "$type"

let isStandardSitePublicationUri = (ref: strongRef) =>
  AtUri.make(ref.uri)->AtUri.collection === publicationType

type associated = {
  associatedRefs: Nullable.t<array<strongRef>>,
  associatedProfiles: Nullable.t<array<Profile.view>>,
}

let getPublicationAuthor = (view: associated) => {
  let? Some(refs) = view.associatedRefs->Nullable.toOption
  let? Some(ref) = refs->Array.find(isStandardSitePublicationUri)
  let authorDid = AtUri.make(ref.uri)->AtUri.host
  if JsValue.isTruthy(authorDid) {
    let? Some(profiles) = view.associatedProfiles->Nullable.toOption
    profiles->Array.find(p => p->Profile.did === authorDid)
  } else {
    None
  }
}

// Leaflet, Offprint and pckt quote links render the quoted passage in og:image.
// Match the path alone because these services support custom domains.
let quoteLinkPaths = [/\/l-quote\//, /\/q\/[^/]+\/?$/, /\/\d+\/\d+\/?$/]

let prefersPostLinkThumb = url =>
  try {
    let pathname = Bindings.Url.make(url)->Bindings.Url.pathname
    quoteLinkPaths->Array.some(pattern => pattern->RegExp.test(pathname))
  } catch {
  | _ => false
  }

type articleView
@get external image: articleView => Nullable.t<string> = "image"
type externalLink = {thumb: Nullable.t<string>, uri: string}
// External lexicon records are open. Copy native enumerable fields rather
// than reconstructing a closed record, and return the same reference on no-op.
external openArticle: articleView => dict<unknown> = "%identity"
external closeArticle: dict<unknown> => articleView = "%identity"

let withPostLinkThumb = (view, link: externalLink) => {
  let thumb = link.thumb
  let uri = link.uri
  if !JsValue.isTruthy(thumb) || thumb === image(view) || !prefersPostLinkThumb(uri) {
    view
  } else {
    closeArticle(dict{...openArticle(view), "image": JsValue.toUnknown(thumb)})
  }
}

type theme = {
  accent: Nullable.t<string>,
  accentForeground: Nullable.t<string>,
  background: Nullable.t<string>,
  foreground: Nullable.t<string>,
}

type publication = {title: string, logo: Nullable.t<string>, theme: Nullable.t<theme>}
type accentTheme = {accent: string, accentForeground: string}
type cardTheme = {background: string, foreground: string, accent: string, accentForeground: string}

let themeColor = (view: publication, select) =>
  switch view.theme {
  | Nullable.Value(theme) => select(theme)->Nullable.getOr("")
  | _ => ""
  }

let getPublicationTheme = view => {
  // Parse both colors before unwrapping, preserving the original eager calls.
  let accent = view->themeColor(theme => theme.accent)->ColorGeneration.hexToRgbOption
  let foreground = view->themeColor(theme => theme.accentForeground)->ColorGeneration.hexToRgbOption
  let? Some(a) = accent
  let? Some(f) = foreground
  Some(
    (
      {
        accent: ColorGeneration.rgbToHex(a.r, a.g, a.b),
        accentForeground: ColorGeneration.rgbToHex(f.r, f.g, f.b),
      }: accentTheme
    ),
  )
}

let opaqueHex = color =>
  ColorGeneration.hexToRgbOption(color)->Option.map(rgb =>
    ColorGeneration.rgbToHex(rgb.r, rgb.g, rgb.b)
  )

let getPublicationCardTheme = view => {
  let background = view->themeColor(t => t.background)->opaqueHex
  let foreground = view->themeColor(t => t.foreground)->opaqueHex
  let accent = view->themeColor(t => t.accent)->opaqueHex
  let accentForeground = view->themeColor(t => t.accentForeground)->opaqueHex
  let? Some(background) = background
  let? Some(foreground) = foreground
  let? Some(accent) = accent
  let? Some(accentForeground) = accentForeground
  if (
    !JsValue.isTruthy(background) ||
    !JsValue.isTruthy(foreground) ||
    !JsValue.isTruthy(accent) ||
    !JsValue.isTruthy(accentForeground)
  ) {
    None
  } else if (
    ColorGeneration.contrastRatioOption(background, foreground)->Option.getOr(0.0) < 4.5 ||
      ColorGeneration.contrastRatioOption(accent, accentForeground)->Option.getOr(0.0) < 4.5
  ) {
    None
  } else {
    Some({background, foreground, accent, accentForeground})
  }
}
