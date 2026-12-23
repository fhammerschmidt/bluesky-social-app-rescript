module Profile = Bindings.ProfileModeration
type strongRef = {uri: string}
let isStandardSitePublicationUri: strongRef => bool

type associated = {
  associatedRefs: Nullable.t<array<strongRef>>,
  associatedProfiles: Nullable.t<array<Profile.view>>,
}

let getPublicationAuthor: associated => option<Profile.view>
type articleView
type externalLink = {thumb: Nullable.t<string>, uri: string}
let withPostLinkThumb: (articleView, externalLink) => articleView

type theme = {
  accent: Nullable.t<string>,
  accentForeground: Nullable.t<string>,
  background: Nullable.t<string>,
  foreground: Nullable.t<string>,
}

type publication = {title: string, logo: Nullable.t<string>, theme: Nullable.t<theme>}
type accentTheme = {accent: string, accentForeground: string}
type cardTheme = {background: string, foreground: string, accent: string, accentForeground: string}
let getPublicationTheme: publication => option<accentTheme>
let getPublicationCardTheme: publication => option<cardTheme>
